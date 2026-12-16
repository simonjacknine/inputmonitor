"""Use real input listeners and the private settings pages in the WoW simulation."""
import unittest

import test_input_monitor as sim


class CaptionTests(unittest.TestCase):
    def setUp(self):
        harness = sim.InputMonitorTests()
        harness.setUp()
        self.lua = harness.lua
        self.lua.execute("""
            function start(db)
                InputMonitorDB = db or {}
                fire("ADDON_LOADED", "InputMonitor")
            end
            function set(key,value)
                assert(nativeOptions["InputMonitor_"..key], key):SetValue(value)
            end
            function down(k) press("OnKeyDown", k) end
            function up(k) press("OnKeyUp", k) end
            function tap(k) down(k); up(k) end
            function ctrl(v) fire("MODIFIER_STATE_CHANGED","LCTRL",v) end
            function click(k) fire("GLOBAL_MOUSE_DOWN",k); fire("GLOBAL_MOUSE_UP",k) end
            function example(label)
                for _,f in ipairs(frames) do
                    if f.kind=="FontString" and f:IsVisible() and f.text==label
                       and f.parent and f.parent.parent==InputMonitorPreview then return f end
                end
            end
        """)

    def test_motion_filter_keeps_device_and_emits_on_either_first_release(self):
        self.lua.execute("""
            start({keyboardFilter="exclude",captionLabels={["STRG + Q"]="Unterbrechen"}})
        """)
        for first in ("Q", "CTRL"):
            with self.subTest(first=first):
                self.lua.execute("""
                    down("W"); tick(.4)
                    assert(deviceCell("W",true))
                    ctrl(1);down("Q");tick(.35)
                    checkCaptions(0)
                    if ... == "Q" then up("Q") else ctrl(0) end
                    local c=assert(rendered("STRG + Q · Unterbrechen"))
                    assert(deviceCell("W",true))
                    tick(.1)
                    if ... == "Q" then ctrl(0) else up("Q") end
                    up("W")
                    checkCaptions(1)
                    assert(c.alpha < 1)
                    tick(1.1)
                """, first)

    def test_filtering_all_sources_does_not_change_physical_input(self):
        self.lua.execute("""
            start({mouseFilter="exclude",controllerFilter="exclude",historyMode=true})
            fire("GLOBAL_MOUSE_DOWN","RightButton")
            assert(deviceCell("R",true))
            fire("GLOBAL_MOUSE_UP","RightButton")
            padState={name="Xbox",stickCount=1,sticks={{x=1,y=0}},buttonCount=1,buttons={false}}
            tick(.03)
            checkCaptions(0)
            padState.buttons[1]=true;tick(.03);padState.buttons[1]=false;tick(.03)
            assert(rendered("A"))
            click("Button4")
            assert(rendered("Taste 4"))
            set("mouseFilter","none")
            CameraZoomIn(1)
            assert(deviceCell("Up",true))
            checkCaptions(0)
            set("controllerFilter","none")
            padState.buttons[1]=true;tick(.03)
            assert(deviceCell("A",true))
            padState.buttons[1]=false;tick(.03)
            checkCaptions(0)
        """)

    def test_positive_lists_and_wheel_with_modifier(self):
        self.lua.execute("""
            start({keyboardFilter="include",keyboardFilterKeys="CTRL Q",
                   mouseFilter="include",mouseFilterKeys="M4 WHEELUP",
                   controllerFilter="include",controllerFilterKeys="PAD2",
                   captionLabels={["CTRL+WHEELUP"]="Zoom",["CTRL+M4"]="Ping"}})
            ctrl(1)
            click("LeftButton"); CameraZoomOut(1); tap("E")
            checkCaptions(0)
            CameraZoomIn(1);click("Button4");ctrl(0)
            assert(rendered("STRG + Mausrad hoch · Zoom") and rendered("STRG + Taste 4 · Ping"))
            padState={name="Xbox",buttonCount=1,buttons={true}}
            tick(.03);padState.buttons[1]=false;tick(.03)
            checkCaptions(2)
        """)

    def test_only_chords_skips_holds_singletons_wheel_and_sticks(self):
        self.lua.execute("""
            start({combinations=false})
            set("captionMode","chords")
            assert(InputMonitorDB.combinations)
            down("K");tick(.5);up("K");click("LeftButton");CameraZoomIn(1)
            padState={stickCount=1,sticks={{x=.7,y=0}}};tick(.03)
            checkCaptions(0)
            down("W");down("G");up("W");up("G")
            ctrl(1); CameraZoomIn(1);ctrl(0)
            assert(rendered("G + W") and rendered("STRG + Mausrad hoch"))
            checkCaptions(2)
            set("combinations",false)
            assert(InputMonitorDB.captionMode=="all")
            tap("K")
            assert(rendered("K"))
        """)

    def test_modifier_mode_does_not_consume_unrelated_releases(self):
        self.lua.execute("""
            start({captionMode="modifiers"})
            down("W");ctrl(1);down("Q");down("E");up("W")
            assert(rendered("W") and not rendered("STRG + Q"))
            up("E")
            assert(rendered("STRG + E") and not rendered("STRG + Q"))
            ctrl(0);up("Q")
            assert(rendered("STRG + Q"))
            checkCaptions(3)
            tick(1.2)
            ctrl(1);down("Q");down("E");ctrl(0);up("E");up("Q")
            assert(rendered("STRG + Q") and rendered("STRG + E"))
            checkCaptions(2)
        """)

    def test_names_and_repeat_identity_are_independent(self):
        self.lua.execute("""
            start({captionLabelMode="name",historyMode=true,mergeRepeats=true,
                   captionLabels={Q="Test",E="Test",["Q+CTRL"]="Test",PAD1="Pad"}})
            tap("Q");tap("E");tap("E")
            assert(rendered("Test") and rendered("Test × 2"))
            ctrl(1);tap("Q");tap("Q");ctrl(0)
            checkCaptions(3)
            tap("X")
            assert(rendered("X"))
            padState={buttonCount=1,buttons={true}};tick(.03)
            padState.buttons[1]=false;tick(.03)
            assert(rendered("Pad"))
            set("captionLabelMode","keys")
            tap("Q");assert(rendered("Q"))
            set("captionLabelMode","both")
            tap("Q");assert(rendered("Q · Test"))
        """)

    def test_invalid_saved_values_and_filter_changes(self):
        self.lua.execute("""
            start({captionMode="bad",keyboardFilter=true,mouseFilterKeys={},
                   captionLabels={Q="|cffff0000bad",E=false,R=string.rep("x",100),Z="Good"}})
            assert(InputMonitorDB.captionMode=="all" and InputMonitorDB.keyboardFilter=="all")
            assert(InputMonitorDB.mouseFilterKeys=="M1 M2")
            tap("Q");tap("E");tap("R");tap("Z")
            assert(rendered("Q") and rendered("E") and rendered("R") and rendered("Z · Good"))
            down("W");ctrl(1);down("Q")
            set("keyboardFilter","exclude");up("Q");up("W");ctrl(0)
            checkCaptions(0)
            ctrl(1);down("Q");chatFocused=true;tick(.03)
            chatFocused=false;up("Q");ctrl(0)
            checkCaptions(0)
        """)

    def test_scenario_examples_obey_rules_without_live_history(self):
        self.lua.execute("""
            start({historyMode=true,keyboardFilter="exclude",captionLabels={["CTRL+Q"]="Kick"}})
            tap("V")
            SlashCmdList.INPUTMONITOR("preview text")
            local function pick(key)
                local f=InputMonitorPreview
                f.scenarios[key].scripts.OnClick()
                tick(.05)
            end
            pick("move");assert(example("STRG + Q · Kick"))
            pick("mouse");assert(example("Umschalt + Taste 4"))
            pick("sequence");assert(example("Q") and example("E"))
            assert(rendered("V") and not deviceCell("W",true))
            checkCaptions(1)
            set("historyLines",1);tick(.1)
            assert(example("E") and not example("Q"))
            set("captionMode","chords");tick(.1)
            assert(not example("Q") and not example("E"))
            pick("move");assert(example("STRG + Q · Kick"))
            assert(not deviceCell("W",true) and rendered("V")==false)
            checkCaptions(0)
        """)

    def test_preview_staggers_quick_keys_and_keeps_real_chord_intact(self):
        self.lua.execute("""
            start({keyboardFilter="exclude"})
            ctrl(1);down("G")
            SlashCmdList.INPUTMONITOR("preview text")
            local f=InputMonitorPreview
            f.scenarios.sequence.scripts.OnClick()
            tick(.01)
            assert(example("Q") and not example("E"))
            tick(.16)
            assert(example("Q") and example("E"))
            checkCaptions(0)
            up("G");ctrl(0)
            assert(rendered("STRG + G"))
            checkCaptions(1)
            f.scenarios.move.scripts.OnClick()
            tick(.01)
            assert(example("STRG + Q"))
            set("keyboardFilter","none")
            tick(.01)
            assert(not example("STRG + Q") and example(addonNamespace.L.noMatches))
        """)

    def test_native_filter_editors_validate_and_reset_only_their_page(self):
        self.lua.execute("""
            start({keyboardView="60",historyMode=true,mouseButtonCount="5"})
            SlashCmdList.INPUTMONITOR("filters")
            local category=nativeOptions.InputMonitor_captionMode.category
            assert(category.name=="Eingabefilter" and category.page==SettingsPanel.page)
            nativeOptions["TastaturAuswahl bearbeiten"]()
            local edit=InputMonitorEditor
            assert(edit.box:GetText()=="W A S D")
            edit.box:SetText("M1 Q");edit.box.scripts.OnEnterPressed()
            assert(edit:IsVisible() and InputMonitorDB.keyboardFilterKeys=="W A S D")
            edit.box:SetText("strg q Q space");edit.box.scripts.OnEnterPressed()
            assert(not edit:IsVisible() and InputMonitorDB.keyboardFilterKeys=="CTRL Q SPACE")
            set("keyboardFilter","include")
            tap("W");tap("Q");assert(rendered("Q"))
            checkCaptions(1)
            nativeOptions["MausAuswahl bearbeiten"]()
            edit.box:SetText("Button5 wheelup M5");edit.box.scripts.OnEnterPressed()
            assert(InputMonitorDB.mouseFilterKeys=="M5 WHEELUP")
            nativeOptions["ControllerAuswahl bearbeiten"]()
            edit.box:SetText("pad1 padlsticks");edit.box.scripts.OnEscapePressed()
            assert(InputMonitorDB.controllerFilterKeys=="STICKS")
            set("captionMode","chords")
            nativeOptions["Eigene NamenNamen verwalten"]()
            local f=InputMonitorLabelEditor
            f.shortcut:SetText("Q");f.nameBox:SetText("Kick");f.nameBox.scripts.OnEnterPressed()
            assert(InputMonitorDB.captionLabels.Q=="Kick")
            category.page.Header.DefaultsButton.scripts.OnClick()
            StaticPopupDialogs[nativeOptions.dialog.name].OnAccept()
            local db=InputMonitorDB
            assert(db.keyboardFilter=="all" and db.captionMode=="all" and db.combinations)
            assert(db.keyboardFilterKeys=="W A S D" and db.mouseFilterKeys=="M1 M2")
            assert(not next(db.captionLabels) and db.keyboardView=="60" and db.historyMode)
            assert(db.mouseButtonCount=="5")
        """)

    def test_name_editor_handles_invalid_input_duplicates_rename_and_delete(self):
        self.lua.execute("""
            start()
            local open=nativeOptions["Eigene NamenNamen verwalten"]
            open()
            local f=InputMonitorLabelEditor
            local function submit(key,name)
                f.shortcut:SetText(key)
                f.nameBox:SetText(name)
                f.nameBox.scripts.OnEnterPressed()
            end
            submit("CTRL++Q","Bad")
            submit("Q+Q","Bad")
            submit("Q","|Tbad|t")
            submit("Q","   ")
            assert(f:IsVisible() and not next(InputMonitorDB.captionLabels))
            submit("q + strg","  Unterbrechen  ")
            assert(not f:IsVisible() and InputMonitorDB.captionLabels["CTRL+Q"]=="Unterbrechen")
            ctrl(1);tap("Q");ctrl(0)
            assert(rendered("STRG + Q · Unterbrechen"))
            open();f.new.scripts.OnClick()
            submit("LCTRL + Q","Duplicate")
            assert(f:IsVisible() and f.hint.text==addonNamespace.L.duplicateKey)
            submit("M4","Ping")
            open();f.next.scripts.OnClick()
            assert(f.shortcut:GetText()=="M4" and f.nameBox:GetText()=="Ping")
            submit("M5","Marker")
            click("Button5")
            assert(rendered("Taste 5 · Marker") and not InputMonitorDB.captionLabels.M4)
            open();f.previous.scripts.OnClick();f.remove.scripts.OnClick()
            assert(not InputMonitorDB.captionLabels.M5)
            open();fire("PLAYER_REGEN_DISABLED")
            assert(not f:IsVisible())
            combat=true;open();assert(not f:IsVisible());combat=false
            SlashCmdList.INPUTMONITOR("reset")
            assert(not next(InputMonitorDB.captionLabels))
        """)

    def test_unmapped_controller_buttons_do_not_inherit_mouse_names(self):
        self.lua.execute("""
            start({captionLabels={M2="Camera",PADBUTTON2="Extra"}})
            padState={name="Custom",buttonCount=2,buttons={false,true}}
            tick(.03)
            padState.buttons[2]=false;tick(.03)
            assert(rendered("Taste 2 · Extra"))
            click("RightButton")
            assert(rendered("Rechtsklick · Camera"))
            checkCaptions(2)
        """)

    def test_device_only_stops_unused_listeners_and_recovers_in_combat(self):
        self.lua.execute("""
            local listener
            for _, f in ipairs(frames) do
                if f.events.ADDON_LOADED then listener = f end
            end
            start({showDeviceOverlay=false,keyboardFilter="none",mouseFilter="none",controllerFilter="none"})
            assert(not listener.keyboard and not listener.events.GLOBAL_MOUSE_DOWN)
            assert(not InputMonitorOverlay:IsVisible())
            set("showDeviceOverlay",true)
            assert(listener.keyboard and listener.events.GLOBAL_MOUSE_DOWN)
            down("K");assert(deviceCell("K",true));up("K");checkCaptions(0)
            set("showDeviceOverlay",false)
            combat=true
            set("mouseFilter","all");set("keyboardFilter","all")
            assert(not listener.keyboard and listener.events.PLAYER_REGEN_ENABLED)
            click("RightButton");assert(rendered("Rechtsklick"))
            combat=false;fire("PLAYER_REGEN_ENABLED")
            assert(listener.keyboard and listener.propagates)
            tap("K");assert(rendered("K"))
            checkCaptions(2)
        """)

    def test_all_locales_share_filter_keys_and_keep_names_across_device_styles(self):
        for locale in ("enUS", "deDE", "frFR", "esES", "esMX", "koKR"):
            with self.subTest(locale=locale):
                client = sim.InputMonitorTests()
                client.load_addon(locale)
                client.lua.execute("""
                    InputMonitorDB={controllerFilter="include",controllerFilterKeys="PAD1",
                        captionLabels={PAD1="Acción"},captionLabelMode="name",historyMode=true}
                    fire("ADDON_LOADED","InputMonitor")
                    local L=addonNamespace.L
                    assert(nativeOptions.InputMonitor_captionMode.category.name==L.captionFilters)
                    assert(nativeOptions[L.showKeyboard..L.editList] and nativeOptions[L.captionNames..L.editNames])
                    for _,layout in ipairs({"xbox","playstation"}) do
                        nativeOptions.InputMonitor_controllerGraphic:SetValue(layout)
                        padState={name="Pad",buttonCount=1,buttons={true}}
                        tick(.03);padState.buttons[1]=false;tick(.03)
                        assert(rendered("Acción"))
                    end
                    checkCaptions(2)
                """)
