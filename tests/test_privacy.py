"""Privacy regressions exercised through the normal WoW event and settings paths."""
import unittest

import test_sessions as sim


class PrivacyTests(unittest.TestCase):
    def setUp(self):
        suite = sim.SessionTests()
        suite.setUp()
        self.lua = suite.lua
        self.lua.execute("""
            local createDiagnostics=addonNamespace.CreateDiagnostics
            addonNamespace.CreateDiagnostics=function(...)
                diag=createDiagnostics(...)
                return diag
            end
            function UnitGUID() return "Player-1" end
            function GetSpecialization() return 1 end
            function GetSpecializationInfo() return 101 end
            function create(kind,name)
                nativeOptions[L.profiles..kind]()
                InputMonitorEditor.box:SetText(name)
                InputMonitorEditor.box.scripts.OnEnterPressed()
            end
            function prompt()
                assert(nativeOptions.dialog,"expected a confirmation")
                return StaticPopupDialogs[nativeOptions.dialog.name]
            end
            function accept() prompt().OnAccept() end
            function focus(on)
                chatFocused=on
                tick(.04)
            end
            function clickMouse()
                fire("GLOBAL_MOUSE_DOWN","Button4")
                fire("GLOBAL_MOUSE_UP","Button4")
            end
        """)

    def test_new_and_streaming_profiles_hide_every_input_during_text_entry(self):
        self.lua.execute("""
            boot()
            function verify()
                tap("Q"); focus(true); tap("T");clickMouse();CameraZoomIn(1)
                padState={name="Pad",buttons={true},buttonCount=1};tick(.04)
                assert(not InputMonitorMouseOverlay:IsVisible() and not InputMonitorControllerOverlay:IsVisible())
                assert(not InputMonitorScrollLayer:IsVisible() and not deviceCell("G"))
                checkCaptions(0)
                focus(false)
                padState.buttons={false};tick(.04);checkCaptions(0)
                tap("G");assert(rendered("G"))
            end
            verify()
            set("chatRule","any")
            create(L.streaming,"Stream"); verify()
            set("profileCurrent","Default")
            assert(db.chatRule=="any")
        """)

    def test_privacy_hides_tools_immediately_and_resumes_without_replaying_focus(self):
        self.lua.execute("""
            boot({chatRule="hide"});begin();mod(1);tap("Q");mod(0);tick(.4)
            cmd("debug");cmd("preview text")
            chatFocused=true;clickMouse()
            assert(not panel:IsVisible() and not InputMonitorDiagnostics:IsVisible() and not InputMonitorPreview:IsVisible())
            assert(#diag.rows==0 and sessions.focused)
            tap("M");focus(false)
            assert(panel:IsVisible() and InputMonitorDiagnostics:IsVisible() and InputMonitorPreview:IsVisible())
            assert(sessions.live.mouse.count==0 and sessions.keys.M==nil)
            cmd("train")
            local t=InputMonitorTraining
            mod(1);focus(true);mod(0)
            assert(not t:IsVisible() and t.state=="paused")
            focus(false);assert(t:IsVisible() and t.state=="ready")
            focus(true);combat=true;fire("PLAYER_REGEN_DISABLED");focus(false)
            assert(not t:IsVisible() and not diag.open and not sessions.training)
        """)

    def test_focus_protects_panels_even_if_no_input_source_is_active(self):
        self.lua.execute("""
            boot({showMouse=false,showController=false,showKeyboard=false,chatRule="hide"})
            cmd("stats");focus(true)
            assert(not InputMonitorStats:IsVisible())
            focus(false);assert(InputMonitorStats:IsVisible())
            focus(true);cmd("hide");focus(false)
            assert(not InputMonitorStats:IsVisible())
        """)

    def test_persistent_pause_button_when_only_counting_and_while_training(self):
        self.lua.execute("""
            boot({showDeviceOverlay=false,showScrollingText=false,chatRule="hide"})
            begin();cmd("stats")
            local badge=InputMonitorRecording
            assert(badge and badge:IsVisible())
            tap("Q");focus(true);assert(not badge:IsVisible());focus(false)
            cmd("train")
            assert(badge:IsVisible() and InputMonitorTraining.notice:IsVisible())
            badge.IsMouseOver=function() return true end
            fire("GLOBAL_MOUSE_DOWN","LeftButton");click(badge);fire("GLOBAL_MOUSE_UP","LeftButton")
            tick(.1)
            assert(not sessions.running and not badge:IsVisible() and sessions.live.mouse.count==0)
            assert(not InputMonitorTraining.notice:IsVisible())
            cmd("train");cmd("stats");click(panel.record)
            combat=true;fire("PLAYER_REGEN_DISABLED");tick(.1)
            assert(badge:IsVisible())
            click(badge);assert(not sessions.running and not badge:IsVisible())
        """)

    def test_profile_change_forgets_detail_and_requires_a_choice_before_resuming_totals(self):
        self.lua.execute("""
            boot();begin();mod(1);tap("Q");mod(0);tick(.4)
            create(L.newProfile,"Stream")
            assert(not sessions.running and not next(sessions.keys) and not next(sessions.combos))
            assert(not panel.top[1]:GetText():find("CTRL"))
            cmd("stats")
            assert(panel.resumeTotals:IsVisible() and panel.left.rows[1][2]:GetText()=="0")
            click(panel.resumeTotals)
            assert(sessions.running and sessions.live.keyboard.count==2)
            assert(not next(sessions.keys) and not next(sessions.combos))
            tap("K");set("profileCurrent","Default");cmd("stats")
            click(panel.record)
            assert(not sessions.running)
            accept()
            assert(sessions.running and sessions.live.keyboard.count==0)
            tap("M"); click(panel.save)
            assert(InputMonitorSessions[1].keyboard.count==1)
        """)

    def test_deleted_summary_not_retained_by_confirmation(self):
        self.lua.execute("""
            boot();begin();tap("Q");tick(.5);click(panel.save)
            local weak=setmetatable({InputMonitorSessions[1]},{__mode="v"})
            click(panel.deleteOne);accept()
            assert(not InputMonitorSessions)
            collectgarbage("collect");collectgarbage("collect")
            assert(not weak[1])
        """)

    def test_close_cancels_stale_delete_even_after_reopening(self):
        self.lua.execute("""
            boot();begin();tap("Q");click(panel.save);click(panel.deleteAll)
            local previous=prompt()
            cmd("stats");cmd("stats")
            previous.OnAccept()
            assert(InputMonitorSessions and #InputMonitorSessions==1)
        """)

    def test_recycled_captions_and_editor_are_scrubbed(self):
        self.lua.execute("""
            boot({historyMode=true});tap("Q")
            local old=assert(rendered("Q"))
            focus(true)
            assert(not old:IsVisible() and old:GetText()=="")
            focus(false)
            nativeOptions[L.profiles..L.newProfile]()
            local box=InputMonitorEditor.box
            box:SetText("Discarded");box.scripts.OnEscapePressed()
            assert(box:GetText()=="" and not InputMonitorEditor.accept)
            nativeOptions["Eigene NamenNamen verwalten"]()
            local names=InputMonitorLabelEditor
            names.nameBox:SetText("Discarded");names.shortcut:SetText("CTRL+Q")
            names.nameBox.scripts.OnEscapePressed()
            assert(names.nameBox:GetText()=="" and names.shortcut:GetText()=="" and not names.names)
        """)

    def test_archive_cap_applies_to_loaded_rows_in_newest_first_order(self):
        self.lua.execute("""
            InputMonitorSessions={{date="invalid"}}
            for i=1,23 do
                local row={count=i,completed=i,hold=.1,seconds=1,extra="discard"}
                table.insert(InputMonitorSessions,{date="2026-12-22 07:00",mouse=row,keyboard=row,
                    controller=row,chords=0})
            end
            boot()
            assert(#sessions.saved==20 and sessions.saved[1].keyboard.count==1)
            assert(sessions.saved[20].keyboard.count==20 and not sessions.saved[20].keyboard.extra)
            assert(#InputMonitorSessions==23 and not InputMonitorSessions[23].keyboard.extra)
            cmd("stats")
            local stats=InputMonitorStats
            assert(stats.trim:IsVisible() and stats.trim:GetText():find("3"))
            click(stats.trim);prompt().OnCancel()
            assert(#InputMonitorSessions==23)
            click(stats.deleteOne);accept()
            assert(#InputMonitorSessions==22 and #sessions.saved==20)
            assert(sessions.saved[20].keyboard.count==21 and stats.trim:GetText():find("2"))
            click(stats.trim);accept()
            assert(#InputMonitorSessions==20 and not stats.trim:IsVisible())
            assert(InputMonitorSessions[1].keyboard.count==2 and InputMonitorSessions[20].keyboard.count==21)
        """)

    def test_erasing_all_data_also_clears_oversized_legacy_archive(self):
        self.lua.execute("""
            InputMonitorSessions={}
            local row={count=1,completed=1,hold=.1,seconds=1}
            for i=1,21 do
                InputMonitorSessions[i]={date="2026-12-22 07:00",mouse=row,keyboard=row,controller=row,chords=0}
            end
            boot()
            cmd("privacy");click(InputMonitorPrivacy.erase);accept()
            assert(not InputMonitorSessions)
            cmd("stats")
            assert(not InputMonitorStats.trim:IsVisible() and #sessions.saved==0)
        """)

    def test_profile_cleanup_covers_legacy_inactive_nested_and_late_fields(self):
        self.lua.execute("""
            NextHelperDB={extraField={personal="marker"},transparency=41,
                keyboardPosition={point="LEFT",x=45,y=11,private="marker"},
                profileStore={active="Default",account="Default",unrelated="marker",
                characters={Deleted="gone"},specs={["Player-2/spec/3"]="ghost"},
                saved={Other={captionLabels={Q="Kick"},historyMode=true,
                    unknown="marker",mousePosition={point="LEFT",x=44,y=12,unknown=true}}}}}
            boot()
            local p=db.profileStore
            assert(NextHelperDB==nil and not db.extraField and not p.unrelated)
            assert(not next(p.characters) and not next(p.specs))
            assert(not p.saved.Other.unknown and not p.saved.Other.mousePosition.unknown)
            assert(db.transparency==41 and db.keyboardPosition.x==45)
            db.unknown="marker";db.keyboardPosition.unknown="marker"
            create(L.copyProfile,"Copy")
            assert(not db.unknown and not p.saved.Default.unknown)
            assert(not db.keyboardPosition.unknown and not p.saved.Default.keyboardPosition.unknown)
            set("profileCurrent","Other")
            assert(db.captionLabels.Q=="Kick" and db.historyMode and db.mousePosition.x==44)
        """)

    def test_delete_selected_profile_and_all_references_without_deleting_other_profiles(self):
        self.lua.execute("""
            boot({profileStore={saved={Old={keyboardScale=85},Other={mouseScale=110}},
                characters={["Player-2"]="Old",["Player-3"]="Other"},
                specs={["Player-2/spec/3"]="Old"}}})
            set("profileCurrent","Old");set("profileCharacter","Old")
            cmd("privacy")
            local p,win=db.profileStore,InputMonitorPrivacy
            assert(win and win:IsVisible())
            click(win.delete);prompt().OnCancel()
            assert(p.active=="Old" and p.characters["Player-2"]=="Old")
            click(win.delete);accept()
            assert(p.active=="Default" and p.account=="Default" and not p.saved.Old)
            assert(not p.characters["Player-2"] and not p.characters["Player-1"] and not next(p.specs))
            assert(p.saved.Other.mouseScale==110 and p.characters["Player-3"]=="Other")
            assert(db.keyboardScale==100)
        """)

    def test_bulk_unbind_including_unreachable_characters_and_cancel_on_combat(self):
        self.lua.execute("""
            boot({profileStore={saved={Spare={}},characters={["Player-2"]="Spare"},
                specs={["Player-2/spec/3"]="Spare"}}})
            cmd("privacy")
            local win=InputMonitorPrivacy
            assert(win and win:IsVisible())
            click(win.unbind);local stale=prompt()
            combat=true;fire("PLAYER_REGEN_DISABLED");combat=false;fire("PLAYER_REGEN_ENABLED")
            cmd("privacy");stale.OnAccept()
            local p=db.profileStore
            assert(p.characters["Player-2"]=="Spare")
            click(win.unbind);accept()
            assert(not next(p.characters) and not next(p.specs) and p.saved.Spare)
            assert(not win.delete:IsVisible())
            click(win.next);click(win.delete);accept()
            assert(not p.saved.Spare and p.active=="Default")
        """)

    def test_full_wipe_requires_confirmation_and_leaves_a_clean_disabled_default(self):
        self.lua.execute("""
            boot({captionLabels={Q="Marker"}});create(L.copyProfile,"Secret")
            set("profileSpec","Secret");begin();tap("Q");click(panel.save)
            click(panel.record);tap("G");cmd("debug");tap("A")
            cmd("privacy")
            local win=InputMonitorPrivacy
            assert(win and win:IsVisible())
            click(win.erase)
            assert(db.profileStore.active=="Secret" and #InputMonitorSessions==1)
            accept()
            local p=db.profileStore
            assert(not InputMonitorSessions and not NextHelperDB and db.hidden)
            assert(p.active=="Default" and p.account=="Default" and not next(p.saved))
            assert(not next(p.specs) and not next(p.characters) and not next(db.captionLabels))
            assert(not sessions.running and not sessions.previous and not next(sessions.keys))
            assert(not diag.open and #diag.rows==0 and not win:IsVisible())
            cmd("show");tap("Q");assert(rendered("Q"))
            create(L.newProfile,"Secret")
            assert(db.profileStore.active=="Secret")
        """)

    def test_private_export_excludes_identifiers_unknowns_labels_input_and_visibility(self):
        self.lua.execute("""
            boot({keyboardView="custom",customKeys="Q W",keyboardScale=125,roundedKeys=true,
                captionLabels={Q="Player-200"}, keyboardFilterKeys="HIDDEN",chatRule="any"})
            create(L.copyProfile,"PRIVATE");set("profileCharacter","PRIVATE")
            begin();mod(1);tap("Q");mod(0);click(panel.save)
            db.unrelated="LEAK";db.keyboardTheme="Player-1"
            cmd("export")
            local w=InputMonitorTransfer
            assert(w and w:IsVisible())
            local text=w.box:GetText()
            assert(text:match("^IM1;") and text:find("keyboardScale=125") and text:find("roundedKeys=true"))
            for _,word in ipairs({"Player","LEAK","PRIVATE","HIDDEN","profile","label","chatRule","keyboardView",
                "keyboardTheme","session","CTRL","customKeys","showKeyboard","Filter","Position"}) do
                assert(not text:lower():find(word:lower(),1,true),word)
            end
            cmd("export")
            assert(not w:IsVisible() and w.box:GetText()=="")
        """)

    def test_import_only_after_preview_and_new_name_never_overwrites_or_weakens_privacy(self):
        self.lua.execute("""
            boot({keyboardScale=135,keyboardTheme="midnight",mouseScale=120,captionLabels={Q="private"}})
            cmd("export")
            local w=InputMonitorTransfer
            assert(w and w:IsVisible())
            local code=w.box:GetText()
            cmd("import"); assert(not w.apply:IsVisible())
            w.box:SetText(code);click(w.review)
            assert(w.apply:IsVisible() and w.rows[1]:GetText()~="" and db.profileStore.active=="Default")
            local first=w.rows[1]:GetText();click(w.next)
            assert(w.rows[1]:GetText()~=first)
            w.box:SetText("IM1;mouseScale=50");click(w.apply)
            assert(not InputMonitorEditor or not InputMonitorEditor:IsVisible())
            w.box:SetText(code);click(w.review);click(w.apply)
            local box=InputMonitorEditor.box
            box:SetText("Default");box.scripts.OnEnterPressed()
            assert(InputMonitorEditor:IsVisible() and db.profileStore.active=="Default")
            box:SetText("Shared");box.scripts.OnEnterPressed()
            assert(db.profileStore.active=="Shared" and db.keyboardScale==135 and db.mouseScale==120)
            assert(not next(db.captionLabels) and db.chatRule=="hide" and not w:IsVisible())
            assert(db.profileStore.saved.Default.captionLabels.Q=="private")
            assert(w.box:GetText()=="" and w.rows[1]:GetText()=="")
        """)

    def test_import_rejects_malformed_unbounded_unknown_or_private_values(self):
        self.lua.execute("""
            boot();cmd("import")
            local w=InputMonitorTransfer
            assert(w and w:IsVisible())
            for _,bad in ipairs({"IM2;keyBorder=3","IM1;","IM1;keyBorder=4","IM1;keyBorder=1;keyBorder=3",
                "IM1;mouseScale=NaN","IM1;mouseScale=50.2","IM1;roundedKeys=1","IM1;profileStore=Default",
                "IM1;chatRule=any","IM1;keyboardView=custom","IM1;keyboardFilterKeys=W","IM1;keyboardTheme=Player-2",
                "IM1;keyboardScale=120;","IM1;keyboardScale=120;run()","IM1;keyBorder=1|Tfoo",
                "IM1;keyBorder=1\\n","IM1;mouseScale=0x40","IM1;"..string.rep("x",7000)}) do
                w.box:SetText(bad);click(w.review)
                assert(not w.apply:IsVisible() and not next(db.profileStore.saved),bad)
            end
            w.box:SetText("IM1;roundedKeys=false;keyBorder=2");click(w.review)
            assert(w.apply:IsVisible())
            combat=true;fire("PLAYER_REGEN_DISABLED")
            assert(not w:IsVisible() and w.box:GetText()=="" and not next(db.profileStore.saved))
        """)

    def test_privacy_and_transfer_controls_localized_and_available_in_settings(self):
        for locale in ("enUS", "deDE", "frFR", "esES", "esMX"):
            with self.subTest(locale=locale):
                harness = sim.sim.InputMonitorTests()
                harness.load_addon(locale)
                harness.lua.execute("""
                    fire("ADDON_LOADED","InputMonitor")
                    local L=addonNamespace.L
                    assert(L.privacy and L.exportProfile and L.importProfile)
                    nativeOptions[L.profiles..L.privacy]()
                    assert(InputMonitorPrivacy:IsVisible())
                    nativeOptions[L.profiles..L.exportProfile]()
                    assert(InputMonitorTransfer:IsVisible() and not InputMonitorPrivacy:IsVisible())
                    nativeOptions[L.profiles..L.importProfile]()
                    assert(InputMonitorTransfer.review:IsVisible())
                """)

    def test_import_must_not_reenable_disabled_inputs_or_the_addon(self):
        self.lua.execute("""
            boot({hidden=true,showKeyboard=false,showController=false,showScrollingText=false})
            cmd("import")
            local w=InputMonitorTransfer
            w.box:SetText("IM1;keyBorder=3");click(w.review);click(w.apply)
            local box=InputMonitorEditor.box
            box:SetText("Import");box.scripts.OnEnterPressed()
            assert(db.keyBorder==3 and db.hidden and not db.showKeyboard and not db.showController)
            assert(not db.showScrollingText and not InputMonitorOverlay:IsVisible())
            cmd("show");tap("A");checkCaptions(0)
        """)

    def test_external_focus_scrubs_private_editors_but_allows_typing_in_own_field(self):
        self.lua.execute("""
            boot();cmd("import")
            local w=InputMonitorTransfer
            local focusBox=w.box
            function GetCurrentKeyBoardFocus() return focusBox end
            w.box:SetText("IM1;keyBorder=1");tick(.1)
            assert(w:IsVisible() and w.box:GetText()=="IM1;keyBorder=1")
            focusBox={};tick(.1)
            assert(not w:IsVisible() and w.box:GetText()=="")
            focusBox=nil;tick(.1)
            nativeOptions[L.profiles..L.newProfile]()
            focusBox=InputMonitorEditor.box
            focusBox:SetText("Secret");tick(.1)
            assert(InputMonitorEditor:IsVisible())
            focusBox={};tick(.1)
            assert(not InputMonitorEditor:IsVisible() and InputMonitorEditor.box:GetText()=="")
        """)

    def test_delete_is_invalidated_by_changing_the_selection(self):
        self.lua.execute("""
            boot({profileStore={saved={A={},B={}}}})
            cmd("privacy")
            local w=InputMonitorPrivacy
            click(w.next);click(w.delete);local stale=prompt()
            click(w.next);stale.OnAccept()
            assert(db.profileStore.saved.A and db.profileStore.saved.B)
            cmd("privacy");begin();tap("Q");click(panel.save)
            click(panel.record);tap("R");click(panel.save)
            click(panel.deleteOne);stale=prompt();click(panel.right.next);stale.OnAccept()
            assert(#InputMonitorSessions==2)
        """)

    def test_profile_switch_while_typing_does_not_restore_suspended_tools_or_counters(self):
        self.lua.execute("""
            boot({profileStore={saved={Next={chatRule="hide"}}}});begin()
            tap("A");cmd("train");cmd("debug");focus(true)
            set("profileCurrent","Next")
            focus(false)
            assert(not sessions.running and not sessions.training and not diag.open)
            assert(not InputMonitorDiagnostics:IsVisible() and not InputMonitorTraining:IsVisible())
            cmd("stats");click(panel.deleteAll);accept()
            assert(not panel.resumeTotals:IsVisible() and not sessions.previous and not InputMonitorSessions)
        """)

    def test_status_and_input_surfaces_stay_private_when_opened_with_focus(self):
        self.lua.execute("""
            boot();chatFocused=true;cmd("stats")
            assert(not InputMonitorStats:IsVisible())
            focus(false)
            assert(InputMonitorStats:IsVisible())
            cmd("stats");chatFocused=true;cmd("debug")
            assert(not InputMonitorDiagnostics:IsVisible())
            focus(false)
            assert(InputMonitorDiagnostics:IsVisible())
        """)

    def test_import_preserves_local_filter_rules_and_restricted_device_views(self):
        self.lua.execute("""
            boot({keyboardView="custom",customKeys="Q W",keyboardFilter="exclude",keyboardFilterKeys="Q",
                mouseFilter="none",controllerFilter="include",controllerFilterKeys="PAD1",
                combatRule="hide",controllerVisibility="active",idleSeconds=10})
            cmd("import")
            local w=InputMonitorTransfer
            w.box:SetText("IM1;keyBorder=3");click(w.review);click(w.apply)
            local box=InputMonitorEditor.box
            box:SetText("Safe");box.scripts.OnEnterPressed()
            assert(db.keyBorder==3 and db.profileStore.active=="Safe")
            assert(db.keyboardFilter=="exclude" and db.keyboardFilterKeys=="Q")
            assert(db.mouseFilter=="none" and db.controllerFilter=="include" and db.controllerFilterKeys=="PAD1")
            assert(db.combatRule=="hide" and db.controllerVisibility=="active" and db.idleSeconds==10)
            assert(db.keyboardView=="custom" and db.customKeys=="Q W")
            tap("Q");clickMouse();checkCaptions(0)
            tap("W");checkCaptions(1)
        """)

    def test_detach_legacy_assignments_by_profile_without_showing_guids_or_losing_settings(self):
        self.lua.execute("""
            boot({profileStore={saved={A={mouseScale=115},B={}},
                characters={["Player-2"]="A",["Player-3"]="B"},
                specs={["Player-2/spec/3"]="A",["Player-3/spec/3"]="B"}}})
            cmd("privacy")
            local p,win=db.profileStore,InputMonitorPrivacy
            assert(not win.detach:IsVisible())
            click(win.next)
            assert(win.selected:GetText()=="A" and win.detach:IsVisible() and win.detach:GetText():find("2"))
            click(win.detach);prompt().OnCancel()
            assert(p.characters["Player-2"]=="A" and p.specs["Player-2/spec/3"]=="A")
            click(win.detach);accept()
            assert(not p.characters["Player-2"] and not p.specs["Player-2/spec/3"])
            assert(p.characters["Player-3"]=="B" and p.specs["Player-3/spec/3"]=="B")
            assert(p.saved.A.mouseScale==115 and p.active=="Default")
            assert(not win.counts:GetText():find("Player"))
        """)

    def test_trainer_can_accept_its_own_editor_while_privacy_mode_hides_the_trainer(self):
        self.lua.execute("""
            boot();cmd("train")
            local t=InputMonitorTraining
            click(t.custom)
            local box=InputMonitorEditor.box
            local focused=box
            function GetCurrentKeyBoardFocus() return focused end
            box:SetText("CTRL+M4");tick(.03)
            assert(t.suspended and not t:IsVisible() and InputMonitorEditor:IsVisible())
            box.scripts.OnEnterPressed()
            focused=nil;tick(.03)
            assert(t:IsVisible() and t.target=="CTRL+M4" and t.state=="ready")
            assert(not InputMonitorEditor:IsVisible() and box:GetText()=="")
        """)

    def test_placement_is_cancelled_during_focus_even_if_displays_are_disabled(self):
        self.lua.execute("""
            boot({showDeviceOverlay=false,showScrollingText=false})
            cmd("place text");assert(InputMonitorPositionPicker:IsVisible())
            focus(true);assert(not InputMonitorPositionPicker:IsVisible())
            focus(false);assert(not InputMonitorScrollLayer:IsVisible())
        """)

    def test_disabled_addon_does_not_poll_text_focus_without_open_tools(self):
        self.lua.execute("""
            boot({hidden=true})
            local checks=0
            function GetCurrentKeyBoardFocus() checks=checks+1 end
            tick(.01);tick(.01);assert(checks==0)
            cmd("privacy");tick(.01);assert(checks>0)
            cmd("privacy");checks=0;tick(.01);assert(checks==0)
        """)

    def test_key_bar_forgets_all_devices_at_text_focus_even_with_legacy_visibility(self):
        self.lua.execute("""
            boot({historyMode=true,historyBar=true,chatRule="any"})
            tap("A");clickMouse()
            padState={name="Pad",buttons={true},buttonCount=1};tick(.04)
            padState.buttons={false};tick(.04);checkCaptions(3)
            fire("GLOBAL_MOUSE_DOWN","Button4")
            chatFocused=true
            fire("GLOBAL_MOUSE_UP","Button4")
            checkCaptions(0)
            clickMouse();tap("F");CameraZoomIn(1)
            padState.buttons={true};tick(.04);checkCaptions(0)
            fire("GLOBAL_MOUSE_DOWN","Button4")
            focus(false);fire("GLOBAL_MOUSE_UP","Button4")
            padState.buttons={false};tick(.04);checkCaptions(0)
            tap("G");checkCaptions(1)
            cmd("hide");cmd("show");checkCaptions(0)
            assert(not InputMonitorSessions and not sessions.running)
        """)

    def test_horizontal_key_bar_is_opt_in_distinct_bounded_and_filter_aware(self):
        self.lua.execute("""
            boot({historyMode=true,historyLines=1,historyTime=true,mergeRepeats=true,
                keyboardFilter="exclude",keyboardFilterKeys="W"})
            tap("R");assert(rendered("12:34:56  R"))
            set("historyBar",true);checkCaptions(0)
            tap("Q");tap("E");tap("W");tap("R");tap("E");tap("E")
            tick(10);checkCaptions(3)
            local e,r,q=rendered("E"),rendered("R"),rendered("Q")
            assert(e and r and q and not rendered("W"))
            assert(e.point[4]<r.point[4] and r.point[4]<q.point[4])
            assert(e.point[5]==q.point[5] and r.point[5]==q.point[5])
            tap("T");checkCaptions(3);assert(not rendered("Q"))
            set("historyLines",16)
            for _,key in ipairs({"Q","A","B","C","D","E","F"}) do tap(key) end
            checkCaptions(6);assert(not rendered("Q") and rendered("F"))
            set("historyLines",4);checkCaptions(4)
            assert(addonNamespace.ExportDisplay(db):find("historyBar=true"))
            set("historyBar",false);checkCaptions(0)
            tap("A");assert(rendered("12:34:56  A"))
        """)
