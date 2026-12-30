"""Run 1.4 settings through the same frame and event paths as the client."""
import unittest

import test_input_monitor as sim


class ProfileTests(unittest.TestCase):
    def setUp(self):
        harness = sim.InputMonitorTests()
        harness.setUp()
        self.lua = harness.lua
        self.lua.execute("""
            player, spec = "Player-11-00000001", 1
            function UnitGUID(unit) assert(unit=="player"); return player end
            C_SpecializationInfo = {
                GetSpecialization=function() return spec end,
                GetSpecializationInfo=function(i) return 100+i end,
            }
            function boot(saved)
                InputMonitorDB = saved
                fire("ADDON_LOADED","InputMonitor")
                db = InputMonitorDB
                L = addonNamespace.L
            end
            function setting(k) return assert(nativeOptions["InputMonitor_"..k], k) end
            function set(k,v) setting(k):SetValue(v) end
            function get(k) return setting(k):GetValue() end
            cmd = SlashCmdList.INPUTMONITOR
            function tap(key)
                press("OnKeyDown",key)
                press("OnKeyUp",key)
            end
            function create(label,name)
                nativeOptions[L.profiles..label]()
                local box=InputMonitorEditor.box
                box:SetText(name)
                box.scripts.OnEnterPressed()
            end
        """)

    def test_existing_settings_copy_and_switch_without_reload(self):
        self.lua.execute("""
            boot({keyboardView="wasd",captionLabels={Q="Zauber"},historyMode=true,
                keyboardFilter="exclude",keyboardFilterKeys="W",mouseScale=80})
            cmd("profiles")
            assert(SettingsPanel.page==setting("profileCurrent").category.page)
            assert(get("profileCurrent")=="Default")
            cmd("pos mouse 700 300")
            tap("Q")
            checkCaptions(1)
            create(L.copyProfile,"Schurke")
            assert(get("profileCurrent")=="Schurke" and db.captionLabels.Q=="Zauber")
            checkCaptions(0)
            db.captionLabels.Q="Tritt"
            set("keyboardView","standard")
            set("mouseScale",125)
            cmd("pos mouse 230 180")
            set("profileCurrent","Default")
            assert(db.captionLabels.Q=="Zauber" and not deviceCell("G"))
            assert(InputMonitorMouseOverlay.point[4]==700 and InputMonitorMouseOverlay.width==117*.8)
            tap("W")
            checkCaptions(0)
            tap("Q")
            assert(rendered("Q · Zauber"))
            set("profileCurrent","Schurke")
            assert(InputMonitorMouseOverlay.point[4]==230 and deviceCell("G"))
            assert(InputMonitorMouseOverlay.width==117*1.25)
            tap("Q")
            assert(rendered("Q · Tritt"))
            create(L.newProfile, "Frisch")
            assert(not db.historyMode and db.mouseScale==100 and not next(db.captionLabels))
            assert(#setting("profileCurrent").options()==3)
            cmd("reset")
            set("profileCurrent","Default")
            assert(db.captionLabels.Q=="Zauber" and db.historyMode)
        """)

    def test_character_spec_fallback_and_deferred_combat_change(self):
        self.lua.execute("""
            boot({transparency=18})
            create(L.newProfile,"Raid")
            set("transparency",80)
            set("profileCurrent","Default")
            set("profileCharacter","Raid")
            assert(db.transparency==80)
            set("profileSpec","Default")
            assert(db.transparency==18)
            spec=2
            combat=true
            fire("PLAYER_SPECIALIZATION_CHANGED","player")
            assert(db.transparency==18)
            combat=false
            fire("PLAYER_REGEN_ENABLED")
            assert(db.transparency==80)
            player="Player-11-00000002"
            fire("PLAYER_ENTERING_WORLD")
            assert(db.transparency==18)
            player="Player-11-00000001"
            fire("PLAYER_ENTERING_WORLD")
            assert(db.transparency==80)
            spec=1
            fire("PLAYER_SPECIALIZATION_CHANGED","player")
            assert(db.transparency==18)
            set("profileSpec","*")
            assert(db.transparency==80)
            set("profileCharacter","*")
            assert(db.transparency==18)
        """)

    def test_templates_and_invalid_names_do_not_replace_settings(self):
        self.lua.execute("""
            boot({keyboardScale=130})
            for _,key in ipairs({"streaming","gaming","debugging","pvp","raid"}) do
                create(L[key],key)
                assert(get("profileCurrent")==key)
                if key=="pvp" or key=="raid" then assert(InputMonitorOverlay.width < 350) end
                if key=="debugging" then assert(db.historyMode and db.historyTime) end
            end
            for _,name in ipairs({"  ", "Default", "raid","|Tfoo|t","*"}) do
                create(L.newProfile,name)
                assert(InputMonitorEditor:IsVisible() and get("profileCurrent")=="raid")
            end
            set("profileCurrent","Default")
            assert(db.keyboardScale==130 and #setting("profileCurrent").options()==6)
        """)

    def test_hidden_and_missing_character_apis(self):
        self.lua.execute("""
            UnitGUID=nil; C_SpecializationInfo=nil
            boot({hidden=true})
            create(L.newProfile,"Test")
            assert(InputMonitorOverlay:IsVisible())
            set("profileCurrent","Default")
            assert(not InputMonitorOverlay:IsVisible())
            set("profileCurrent","Test")
            assert(InputMonitorOverlay:IsVisible())
            assert(#setting("profileSpec").options()==1)
            assert(#setting("profileCharacter").options()==1)
        """)

    def test_activity_sleep_wakes_on_first_press_and_waits_for_release(self):
        self.lua.execute("""
            boot({keyboardVisibility="active",mouseVisibility="last",controllerVisibility="connected",
                activityDelay=2,idleSeconds=4,historyMode=true})
            local pad=InputMonitorControllerOverlay
            assert(not deviceCell("G") and not pad:IsVisible())
            tick(5)
            assert(not InputMonitorScrollLayer:IsVisible())
            press("OnKeyDown","G")
            assert(deviceCell("G",true) and InputMonitorScrollLayer:IsVisible())
            tick(6)
            assert(deviceCell("G",true))
            press("OnKeyUp","G")
            assert(rendered("G"))
            tick(2.1)
            assert(not deviceCell("G") and rendered("G"))
            tick(2.1)
            CameraZoomIn(1)
            assert(InputMonitorMouseOverlay:IsVisible() and rendered("Mausrad hoch"))
            assert(not rendered("G"))
            padState={name="Xbox",buttons={true},buttonCount=1}
            tick(.03)
            assert(pad:IsVisible() and not InputMonitorMouseOverlay:IsVisible())
            padState=nil
            tick(.03)
            assert(not pad:IsVisible())
        """)

    def test_visibility_rules_combine_and_do_not_replay_blocked_text(self):
        self.lua.execute("""
            function IsInInstance() return inside or false, zone end
            function UnitIsAFK() return afk end
            boot({combatRule="only",instanceRule="only",battlegroundRule="hide",
                chatRule="hide",afkRule="hide",historyMode=true})
            local text=InputMonitorScrollLayer
            assert(not text:IsVisible())
            combat=true; inside=true; zone="pvp"
            tick(.1)
            assert(not text:IsVisible())
            tap("A")
            zone="raid"
            tap("B")
            assert(text:IsVisible() and rendered("B") and not rendered("A"))
            afk=true
            tick(.1)
            assert(not text:IsVisible())
            afk=false;chatFocused=true
            tick(.1)
            assert(not text:IsVisible())
            chatFocused=false
            tick(.1)
            assert(text:IsVisible() and not rendered("B"))
            combat=false
            tick(.1)
            assert(not text:IsVisible())
            set("combatRule","any")
            assert(text:IsVisible())
            inside=false;zone="none"
            tick(.1)
            assert(not text:IsVisible())
            cmd("place keyboard")
            assert(deviceCell("W"))
            cmd("lock")
            assert(not deviceCell("W"))
            cmd("reset")
            assert(text:IsVisible() and deviceCell("W"))
        """)

    def test_last_device_ignores_releases_and_manual_hide_has_priority(self):
        self.lua.execute("""
            boot({keyboardVisibility="last",mouseVisibility="last",controllerVisibility="last"})
            press("OnKeyDown","Q")
            assert(deviceCell("Q",true))
            fire("GLOBAL_MOUSE_DOWN","LeftButton")
            press("OnKeyUp","Q")
            tick(.05)
            assert(not deviceCell("Q") and InputMonitorMouseOverlay:IsVisible())
            fire("GLOBAL_MOUSE_UP","LeftButton")
            cmd("hide")
            tap("X")
            assert(not InputMonitorOverlay:IsVisible())
            cmd("show")
            tap("T")
            assert(deviceCell("T",true) and rendered("T"))
        """)

    def test_existing_profile_store_handles_login_and_classic_group_changes(self):
        self.lua.execute("""
            player=nil
            C_SpecializationInfo = {GetActiveSpecGroup=function() return spec end}
            boot({keyboardView="wasd",profileStore={active="Raid",account="Default",
                saved={Default={keyboardScale=80}, ["PvP"]={controllerEveryFrame=true}},
                characters={["Player-7-00000001"]="Raid"}, specs={["Player-7-00000001/group/2"]="PvP"}}})
            assert(get("profileCurrent")=="Default" and db.keyboardScale==80)
            player="Player-7-00000001"
            fire("PLAYER_LOGIN")
            assert(get("profileCurrent")=="Raid" and db.keyboardView=="wasd" and not deviceCell("G"))
            spec=2
            fire("ACTIVE_TALENT_GROUP_CHANGED")
            assert(get("profileCurrent")=="PvP" and db.controllerEveryFrame)
            spec=1
            fire("PLAYER_TALENT_UPDATE")
            assert(get("profileCurrent")=="Raid")
            assert(not db.profileStore.saved.Default.profileStore)
        """)

    def test_all_languages_use_profile_and_visibility_pages(self):
        for locale in ("enUS", "deDE", "esES", "esMX", "frFR", "itIT"):
            with self.subTest(locale=locale):
                harness = sim.InputMonitorTests()
                harness.load_addon(locale)
                harness.lua.execute("""
                    fire("ADDON_LOADED","InputMonitor")
                    local ns=addonNamespace
                    SlashCmdList.INPUTMONITOR("visibility")
                    assert(SettingsPanel.page.Header.Title.text==ns.L.visibility)
                    assert(#nativeOptions.InputMonitor_keyboardVisibility.options()==3)
                    assert(#nativeOptions.InputMonitor_controllerVisibility.options()==4)
                    SlashCmdList.INPUTMONITOR("profiles")
                    assert(SettingsPanel.page.Header.Title.text==ns.L.profiles)
                    nativeOptions[ns.L.profiles..ns.L.streaming]()
                    local box=InputMonitorEditor.box
                    box:SetText("Test")
                    box.scripts.OnEnterPressed()
                    assert(InputMonitorDB.keyboardView=="75" and InputMonitorDB.mergeRepeats)
                    nativeOptions["InputMonitor"..ns.L.diagnostics]()
                    assert(InputMonitorDiagnostics:IsVisible())
                    tick(.2)
                    fire("PLAYER_REGEN_DISABLED")
                    assert(not InputMonitorDiagnostics:IsVisible())
                """)

    def test_connection_rule_handles_inactive_controller_and_missing_api(self):
        self.lua.execute("""
            C_GamePad.GetAllDeviceIDs=function() return {2} end
            boot({controllerVisibility="connected"})
            tick(.1)
            assert(InputMonitorControllerOverlay:IsVisible())
            C_GamePad=nil
            tick(.3)
            assert(not InputMonitorControllerOverlay:IsVisible())
        """)

    def test_profile_switch_discards_holds_history_preview_and_diagnostics(self):
        self.lua.execute("""
            boot({historyMode=true})
            create(L.copyProfile,"Zwei")
            cmd("debug")
            tap("M")
            press("OnKeyDown","K")
            cmd("preview")
            set("profileCurrent","Default")
            assert(not InputMonitorPreview:IsVisible() and not InputMonitorDiagnostics:IsVisible())
            press("OnKeyUp","K")
            tick(.1)
            checkCaptions(0)
            assert(not deviceCell("K",true))
            local count=#frames
            for i=1,20 do
                set("profileCurrent","Zwei")
                set("profileCurrent","Default")
            end
            assert(count==#frames)
            assert(not db.profileStore.saved.Zwei.profileStore)
        """)

    def test_rule_changes_between_press_and_release_do_not_leak_captions(self):
        self.lua.execute("""
            boot({combatRule="hide",historyMode=true})
            press("OnKeyDown","K")
            combat=true
            press("OnKeyUp","K")
            assert(not InputMonitorScrollLayer:IsVisible())
            combat=false
            tick(.01)
            checkCaptions(0)
            tap("B")
            assert(rendered("B"))
        """)
