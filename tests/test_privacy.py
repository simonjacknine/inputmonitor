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
            function UnitGUID() return "Player-11-00000001" end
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

    def test_manual_hide_survives_deferred_spec_switch_and_blocks_all_listeners(self):
        self.lua.execute("""
            local spec=101
            function GetSpecializationInfo() return spec end
            boot({profileStore={saved={Raid={hidden=false,chatRule="any"}},
                specs={["Player-11-00000001/spec/102"]="Raid"}}})
            begin();tap("Q");cmd("hide")
            combat=true;spec=102;fire("PLAYER_SPECIALIZATION_CHANGED","player")
            assert(db.profileStore.active=="Default")
            combat=false;fire("PLAYER_REGEN_ENABLED")
            assert(db.profileStore.active=="Raid" and not db.hidden)
            assert(not nativeOptions.InputMonitor_enabled:GetValue())
            cmd("debug");cmd("train");cmd("stats");click(panel.resumeTotals)
            tap("G");clickMouse();CameraZoomIn(1)
            padState={name="Pad",buttons={true},buttonCount=1};tick(.05)
            assert(not InputMonitorOverlay:IsVisible() and not InputMonitorMouseOverlay:IsVisible())
            assert(not InputMonitorScrollLayer:IsVisible() and not InputMonitorControllerOverlay:IsVisible())
            assert(not sessions.running and not sessions.training and not diag.open)
            assert(sessions.previous.keyboard.count==1)
            checkCaptions(0)
            cmd("show");tap("G");assert(rendered("G") and not sessions.running)
            spec=101;fire("PLAYER_SPECIALIZATION_CHANGED","player")
            assert(db.profileStore.active=="Default" and InputMonitorOverlay:IsVisible())
        """)

    def test_hidden_profile_delete_and_detach_cannot_resume_display(self):
        self.lua.execute("""
            boot({profileStore={saved={Raid={}},characters={["Player-11-00000001"]="Raid"}}})
            cmd("hide");cmd("privacy");click(InputMonitorPrivacy.detach);accept()
            assert(db.profileStore.active=="Default" and not InputMonitorOverlay:IsVisible())
            set("profileCurrent","Raid")
            cmd("privacy");click(InputMonitorPrivacy.delete);accept()
            assert(db.profileStore.active=="Default" and not db.profileStore.saved.Raid)
            cmd("place keyboard");tap("G")
            assert(not InputMonitorOverlay:IsVisible() and not rendered("G"))
            create(L.newProfile,"Stream")
            assert(not InputMonitorOverlay:IsVisible())
            set("enabled",true);tap("G");assert(rendered("G"))
        """)

    def test_disabling_in_settings_also_protects_new_profiles_and_preview(self):
        self.lua.execute("""
            boot()
            set("enabled",false);create(L.streaming,"Stream")
            cmd("preview text");tap("R")
            assert(not InputMonitorOverlay:IsVisible() and not rendered("R"))
            assert(not InputMonitorPreview or not InputMonitorPreview:IsVisible())
            cmd("show");set("profileCurrent","Default");tap("R");assert(rendered("R"))
        """)

    def test_manual_pause_survives_reload_and_profile_defaults(self):
        self.lua.execute("""
            boot({profileStore={paused=true,saved={Other={hidden=false}}}})
            assert(not InputMonitorOverlay:IsVisible())
            local category=nativeOptions.InputMonitor_enabled.category
            click(category.page.Header.DefaultsButton);accept()
            set("profileCurrent","Other");tap("G")
            assert(not InputMonitorOverlay:IsVisible() and not rendered("G"))
            cmd("show");assert(InputMonitorOverlay:IsVisible())
        """)

    def test_reopening_statistics_while_paused_does_not_reveal_previous_shortcuts(self):
        self.lua.execute("""
            boot();begin();mod(1);tap("Q");mod(0);tick(.4)
            assert(panel.top[1]:GetText():find("CTRL"))
            cmd("hide");cmd("stats");click(panel.record);tick(.4)
            assert(not sessions.running and sessions.live.keyboard.count==2)
            assert(not panel.top[1]:GetText():find("CTRL"))
        """)

    def test_clicks_on_privacy_and_transfer_controls_are_not_player_input(self):
        self.lua.execute("""
            boot();begin();cmd("stats");cmd("debug")
            for _,command in ipairs({"privacy","import","export"}) do
                cmd(command)
                local frame=command=="privacy" and InputMonitorPrivacy or InputMonitorTransfer
                assert(frame:IsVisible())
                frame.IsMouseOver=function() return true end
                for _,button in ipairs({"LeftButton","RightButton","Button1","Button2"}) do
                    fire("GLOBAL_MOUSE_DOWN",button);fire("GLOBAL_MOUSE_UP",button)
                end
                assert(sessions.live.mouse.count==0 and #diag.rows==0)
                checkCaptions(0)
                cmd(command)
            end
            fire("GLOBAL_MOUSE_DOWN","LeftButton");fire("GLOBAL_MOUSE_UP","LeftButton")
            assert(sessions.live.mouse.count==1 and #diag.rows==2)
            checkCaptions(1)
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

    def test_archive_only_keeps_minute_timestamps_in_the_saved_date_field(self):
        self.lua.execute("""
            InputMonitorSessions={}
            local row={count=1,completed=1,hold=.1,seconds=1}
            for _,stamp in ipairs({"123 456 7890","2026-99-22 07:00","2026-12-22 28:90",
                    "2026-12-22 07:00","2026-12-22 07:00:15"}) do
                table.insert(InputMonitorSessions,{date=stamp,mouse=row,keyboard=row,controller=row,chords=0})
            end
            boot()
            assert(#InputMonitorSessions==1 and InputMonitorSessions[1].date=="2026-12-22 07:00")
            begin();tap("Q");click(panel.save)
            assert(#InputMonitorSessions==2 and InputMonitorSessions[1].date=="2026-12-22 07:00")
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

    def test_inactive_profiles_reject_free_text_in_typed_settings(self):
        self.lua.execute("""
            NextHelperDB={profileStore={saved={Prior={
                controllerStyle="UNWANTED",controllerGraphic="UNWANTED",hidden="UNWANTED",
                customKeys="UNWANTED",keyboardLayout="UNWANTED",keyboardEffect="UNWANTED",
                keyboardPosition={x="COORD-MARKER",y="-23.5",mode="UNWANTED",point="LEFT"},
                scrollPosition={relativePoint="UNWANTED",mode="target",cursorX=0/0},
                x="UNWANTED",y=math.huge,groupX=-math.huge,groupY=20,display="UNWANTED",
                scrollTextColor="UNWANTED",transparency="UNWANTED",fadeDuration="UNWANTED",
                mouseSkin="UNWANTED",showMouse="UNWANTED",keyboardTKL="UNWANTED",
                keyboardFilterKeys="UNWANTED",captionLabels={UNWANTED="Bogus",Q="Kick"}
            }}}}
            boot()
            local p=db.profileStore.saved.Prior
            assert(p.controllerStyle=="auto" and p.controllerGraphic=="auto" and p.hidden==false)
            assert(p.keyboardLayout=="auto" and p.keyboardEffect=="classic")
            assert(p.keyboardPosition.y==-23.5 and p.keyboardPosition.point=="LEFT")
            assert(not p.keyboardPosition.x and not p.keyboardPosition.mode)
            assert(not p.scrollPosition.relativePoint and not p.scrollPosition.cursorX)
            assert(p.scrollPosition.mode=="target" and not p.x and not p.y and not p.groupX and p.groupY==20)
            assert(not p.display and p.direction=="up" and p.mouseSkin=="diagram")
            assert(p.scrollTextColor=="FFFFFFFF" and p.fadeDuration==1 and p.transparency==30)
            assert(p.showMouse==true and p.keyboardTKL==false and p.keyboardFilterKeys=="W A S D")
            assert(p.customKeys=="Q W E R A S D F" and p.captionLabels.Q=="Kick" and not p.captionLabels.UNWANTED)
            set("profileCurrent","Prior")
            assert(db.keyboardPosition.y==-23.5 and db.controllerStyle=="auto")
        """)

    def test_only_wow_character_and_qualified_spec_identifiers_survive_migration(self):
        self.lua.execute("""
            local id="Player-3674-0aC312AB"
            local characters={[id]="Other",["arbitrary-MARKER"]="Other",
                ["Player-123-01234567/suffix"]="Other",["Player-3-GARBAGE1"]="Other"}
            local specs={[id.."/group/2"]="Other",[id.."/index/1"]="Other",[id.."/spec/101"]="Other",
                [id.."/spec/0"]="Other",[id.."/slot/3"]="Other",[id.."/spec/1/extra"]="Other",
                ["arbitrary-MARKER/spec/101"]="Other",[id]="Other"}
            boot({profileStore={saved={Other={}},characters=characters,specs=specs}})
            local p=db.profileStore
            assert(p.characters[id]=="Other" and p.specs[id.."/spec/101"]=="Other")
            assert(p.specs[id.."/group/2"]=="Other" and p.specs[id.."/index/1"]=="Other")
            p.characters[id]=nil
            for _,kind in ipairs({"group/2","index/1","spec/101"}) do p.specs[id.."/"..kind]=nil end
            assert(not next(p.characters) and not next(p.specs))
            function UnitGUID() return "invalid" end
            fire("PLAYER_ENTERING_WORLD");set("profileCharacter","Other");set("profileSpec","Other")
            assert(not next(p.characters) and not next(p.specs))
        """)

    def test_custom_keys_and_filtered_tokens_keep_real_bindings_only(self):
        self.lua.execute("""
            boot({customKeys="Q UNWANTED W",keyboardFilter="include",keyboardFilterKeys="Q WORKEMAIL W",
                mouseFilterKeys="M2 M3",controllerFilterKeys="PAD1 PADBACK LSTICKUP",
                profileStore={saved={Other={customKeys="F1 Ü VK_Q NUMPAD1 CTRL OEM_102 SPACE",
                    keyboardLayout="de",keyboardView="custom",chatRule="any"}}}})
            assert(db.customKeys=="Q W" and db.keyboardFilterKeys=="Q W")
            assert(db.controllerFilterKeys=="PAD1 PADBACK LSTICKUP" and db.mouseFilterKeys=="M2 M3")
            set("profileCurrent","Other")
            assert(db.customKeys=="F1 Ü VK_Q NUMPAD1 CTRL OEM_102 SPACE")
            assert(db.chatRule=="any" and deviceCell("Ü"))
            db.customKeys=string.rep("Q ",300)
            create(L.copyProfile,"Copy")
            assert(#db.customKeys<=512 and #db.profileStore.saved.Other.customKeys<=512)
        """)

    def test_partial_or_invalid_filter_lists_never_enable_extra_outputs(self):
        self.lua.execute("""
            boot({keyboardView="custom",customKeys="BADTOKEN",
                controllerFilterKeys="PADBACK PADUNWANTED PAD1 LSTICKBAD PADPADDLE2 PADLSTICKUP",
                mouseFilter="include",mouseFilterKeys="M123456789",
                keyboardFilter="include",keyboardFilterKeys="BADTOKEN"})
            assert(db.controllerFilterKeys=="PADBACK PAD1 PADPADDLE2 LSTICKUP")
            assert(db.mouseFilter=="none" and db.keyboardFilter=="none")
            tap("W");fire("GLOBAL_MOUSE_DOWN","LeftButton");fire("GLOBAL_MOUSE_UP","LeftButton")
            assert(not deviceCell("W") and not db.showKeyboardDiagram)
            checkCaptions(0)
        """)

    def test_profile_cleanup_covers_legacy_inactive_nested_and_late_fields(self):
        self.lua.execute("""
            NextHelperDB={extraField={personal="marker"},transparency=41,
                keyboardPosition={point="LEFT",x=45,y=11,private="marker"},
                profileStore={active="Default",account="Default",unrelated="marker",
                characters={Deleted="gone"},specs={["Player-11-00000002/spec/3"]="ghost"},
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
                characters={["Player-11-00000002"]="Old",["Player-11-00000003"]="Other"},
                specs={["Player-11-00000002/spec/3"]="Old"}}})
            set("profileCurrent","Old");set("profileCharacter","Old")
            cmd("privacy")
            local p,win=db.profileStore,InputMonitorPrivacy
            assert(win and win:IsVisible())
            click(win.delete);prompt().OnCancel()
            assert(p.active=="Old" and p.characters["Player-11-00000002"]=="Old")
            click(win.delete);accept()
            assert(p.active=="Default" and p.account=="Default" and not p.saved.Old)
            assert(not p.characters["Player-11-00000002"] and not p.characters["Player-11-00000001"] and not next(p.specs))
            assert(p.saved.Other.mouseScale==110 and p.characters["Player-11-00000003"]=="Other")
            assert(db.keyboardScale==100)
        """)

    def test_bulk_unbind_including_unreachable_characters_and_cancel_on_combat(self):
        self.lua.execute("""
            boot({profileStore={saved={Spare={}},characters={["Player-11-00000002"]="Spare"},
                specs={["Player-11-00000002/spec/3"]="Spare"}}})
            cmd("privacy")
            local win=InputMonitorPrivacy
            assert(win and win:IsVisible())
            click(win.unbind);local stale=prompt()
            combat=true;fire("PLAYER_REGEN_DISABLED");combat=false;fire("PLAYER_REGEN_ENABLED")
            cmd("privacy");stale.OnAccept()
            local p=db.profileStore
            assert(p.characters["Player-11-00000002"]=="Spare")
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
            db.unrelated="LEAK";db.keyboardTheme="Player-11-00000001"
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
                "IM1;chatRule=any","IM1;keyboardView=custom","IM1;keyboardFilterKeys=W","IM1;keyboardTheme=Player-11-00000002",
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

    def test_partial_import_keeps_masking_and_does_not_expand_device_views(self):
        self.lua.execute("""
            boot({captionLabelMode="name",captionLabels={Q="Kick",["CTRL+Q"]="Cleanse"},
                keyboardLayout="de",keyboardTKL=true,mouseButtonCount="3",showMouseExtraRows=false,
                historyMode=true,historyLines=2})
            cmd("import")
            local w=InputMonitorTransfer
            w.box:SetText("IM1;keyBorder=2");click(w.review)
            assert(w.rows[1]:GetText():find("Namen"))
            click(w.apply)
            assert(not prompt().text:find("Kick") and not prompt().text:find("Cleanse"))
            accept()
            local box=InputMonitorEditor.box
            box:SetText("Safe");box.scripts.OnEnterPressed()
            assert(db.keyBorder==2 and db.keyboardLayout=="de" and db.keyboardTKL)
            assert(db.mouseButtonCount=="3" and not db.showMouseExtraRows and db.historyLines==2)
            tap("Q");assert(rendered("Kick") and not rendered("Q"))
            mod(1);tap("Q");mod(0);assert(rendered("Cleanse"))
            assert(not addonNamespace.ExportDisplay(db):find("Kick"))
            db.captionLabels.Q="Changed"
            assert(db.profileStore.saved.Default.captionLabels.Q=="Kick")
        """)

    def test_import_warns_about_effective_visibility_and_requires_fresh_consent(self):
        self.lua.execute("""
            boot({keyboardView="custom",customKeys="Q W",keyboardFilter="exclude",keyboardFilterKeys="G",
                mouseButtonCount="3",showMouseExtraRows=false})
            local code="IM1;keyboardView=standard;mouseButtonCount=17;showMouseExtraRows=true;"..
                "historyMode=true;historyLines=16;historyTime=true"
            cmd("import");local w=InputMonitorTransfer
            w.box:SetText(code);click(w.review);click(w.apply)
            assert(w:IsVisible() and db.profileStore.active=="Default" and not deviceCell("G"))
            local warning=prompt().text
            for _,word in ipairs({"Tastatur","Maus","16","Uhrzeit"}) do
                assert(warning:find(word),word)
            end
            prompt().OnCancel()
            assert(w:IsVisible() and not next(db.profileStore.saved))
            click(w.apply);local stale=prompt()
            w.box:SetText("IM1;keyBorder=2");stale.OnAccept()
            assert(not w.apply:IsVisible() and not InputMonitorEditor)
            w.box:SetText(code);click(w.review);click(w.apply);accept()
            local box=InputMonitorEditor.box
            box:SetText("Reviewed");box.scripts.OnEnterPressed()
            assert(db.profileStore.active=="Reviewed" and db.keyboardView=="standard")
            assert(db.historyMode and db.historyLines==16 and db.historyTime)
            tap("G");checkCaptions(0)
            tap("Q");tick(30);assert(rendered("12:34:56  Q"))
        """)

    def test_import_preview_handles_bar_limit_and_rechecks_after_local_changes(self):
        self.lua.execute("""
            boot({historyMode=true,historyBar=true,historyLines=3,historyTime=true})
            cmd("import");local w=InputMonitorTransfer
            w.box:SetText("IM1;historyLines=16");click(w.review);click(w.apply)
            assert(w:IsVisible())
            assert(prompt().text:find("6") and not prompt().text:find("Uhrzeit"))
            prompt().OnCancel()
            w.box:SetText("IM1;keyboardTKL=false");click(w.review)
            set("keyboardTKL",true);click(w.apply)
            assert(w:IsVisible() and not InputMonitorEditor)
            click(w.review);click(w.apply)
            assert(prompt().text:find("Tastatur"))
            combat=true;fire("PLAYER_REGEN_DISABLED");combat=false;accept()
            assert(not InputMonitorEditor and not next(db.profileStore.saved))
        """)

    def test_import_rechecks_visibility_before_accepting_a_profile_name(self):
        self.lua.execute("""
            boot();cmd("import");local w=InputMonitorTransfer
            w.box:SetText("IM1;historyMode=true;historyLines=10;historyTime=true;analogMotion=true")
            click(w.review);click(w.apply)
            assert(w:IsVisible() and prompt().text:find("Stick"))
            accept()
            set("historyMode",true);set("historyLines",12)
            local box=InputMonitorEditor.box
            box:SetText("Test");box.scripts.OnEnterPressed()
            assert(w:IsVisible() and not next(db.profileStore.saved))
            click(w.apply);assert(not prompt().text:find("10") and prompt().text:find("Uhrzeit"))
            prompt().OnCancel()
            w.box:SetText("IM1;fadeDuration=3");set("historyMode",false)
            click(w.review);click(w.apply);assert(prompt().text:find("länger"))
        """)

    def test_import_warns_about_additional_controller_buttons_and_text_focus_rule(self):
        self.lua.execute("""
            boot({controllerGraphic="xbox",chatRule="only"})
            cmd("import");local w=InputMonitorTransfer
            w.box:SetText("IM1;controllerGraphic=playstation");click(w.review);click(w.apply)
            assert(w:IsVisible() and db.controllerGraphic=="xbox" and db.chatRule=="only")
            assert(prompt().text:find("Controller") and prompt().text:find("Textfeld"))
            prompt().OnCancel()
            assert(db.profileStore.active=="Default" and not next(db.profileStore.saved))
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
                characters={["Player-11-00000002"]="A",["Player-11-00000003"]="B"},
                specs={["Player-11-00000002/spec/3"]="A",["Player-11-00000003/spec/3"]="B"}}})
            cmd("privacy")
            local p,win=db.profileStore,InputMonitorPrivacy
            assert(not win.detach:IsVisible())
            click(win.next)
            assert(win.selected:GetText()=="A" and win.detach:IsVisible() and win.detach:GetText():find("2"))
            click(win.detach);prompt().OnCancel()
            assert(p.characters["Player-11-00000002"]=="A" and p.specs["Player-11-00000002/spec/3"]=="A")
            click(win.detach);accept()
            assert(not p.characters["Player-11-00000002"] and not p.specs["Player-11-00000002/spec/3"])
            assert(p.characters["Player-11-00000003"]=="B" and p.specs["Player-11-00000003/spec/3"]=="B")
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
