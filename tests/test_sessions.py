"""Exercise opt-in sessions through the real Lua event listeners and UI."""
import unittest

import test_input_monitor as sim


class SessionTests(unittest.TestCase):
    def setUp(self):
        harness = sim.InputMonitorTests()
        harness.setUp()
        self.lua = harness.lua
        self.lua.execute("""
            local create = addonNamespace.CreateSessions
            addonNamespace.CreateSessions = function(...)
                sessions = create(...)
                return sessions
            end
            cmd = SlashCmdList.INPUTMONITOR
            function boot(saved)
                InputMonitorDB = saved
                fire("ADDON_LOADED","InputMonitor")
                db = InputMonitorDB
                L = addonNamespace.L
            end
            function set(key,value)
                nativeOptions["InputMonitor_"..key]:SetValue(value)
            end
            function tap(key)
                press("OnKeyDown",key)
                press("OnKeyUp",key)
            end
            function click(button) button.scripts.OnClick(button) end
            function mod(state) fire("MODIFIER_STATE_CHANGED","LCTRL",state) end
            function begin()
                cmd("stats")
                panel=InputMonitorStats
                click(panel.record)
                assert(sessions.running)
            end
            function near(a,b) assert(math.abs(a-b)<.00001,tostring(a).." vs "..tostring(b)) end
        """)

    def test_collection_requires_start_and_ignores_preview_and_wheel(self):
        self.lua.execute("""
            boot()
            tap("W")
            cmd("stats")
            panel=InputMonitorStats
            assert(panel:IsVisible() and not sessions.running and InputMonitorSessions==nil)
            tap("A")
            click(panel.record)
            cmd("stats")
            assert(not panel:IsVisible())
            press("OnKeyDown","K");press("OnKeyDown","K")
            tick(.3)
            press("OnKeyUp","K")
            fire("GLOBAL_MOUSE_DOWN","LeftButton")
            tick(.1)
            fire("GLOBAL_MOUSE_UP","LeftButton")
            CameraZoomIn(1)
            cmd("preview text")
            tick(59.6)
            local live=sessions:Report()
            assert(live.keyboard.count==1 and live.mouse.count==1 and live.controller.count==0)
            near(live.keyboard.seconds,60)
            near(live.keyboard.hold,.3)
            near(live.mouse.hold,.1)
            near(live.mouse.seconds,60)
            near(live.controller.seconds,0)
            assert(InputMonitorSessions==nil)
            cmd("stats")
            click(panel.record)
            tick(20);tap("Y")
            near(sessions:Report().keyboard.seconds,60)
            assert(not sessions.keys.Y and sessions.keys.K==1)
        """)

    def test_focus_cancels_pending_holds_and_pauses_all_sources_and_time(self):
        self.lua.execute("""
            boot();begin()
            mod(1);tick(.2)
            chatFocused=true
            fire("GLOBAL_MOUSE_DOWN","LeftButton")
            tap("T");mod(0)
            padState={name="Xbox",buttons={true},buttonCount=1}
            tick(12)
            fire("GLOBAL_MOUSE_UP","LeftButton")
            chatFocused=false
            tick(.1)
            padState.buttons={false}
            tick(.1)
            tap("K")
            local report=sessions:Report()
            assert(report.mouse.count==0 and report.controller.count==0)
            assert(report.keyboard.count==2 and report.keyboard.completed==1)
            near(report.keyboard.seconds,.3)
            assert(not sessions.keys.T and report.chords==0)
        """)

    def test_counts_are_independent_of_captions_and_restore_listeners(self):
        self.lua.execute("""
            boot({showDeviceOverlay=false,showScrollingText=false,keyboardFilter="none"})
            assert(not InputMonitorOverlay:IsVisible())
            begin()
            for i=1,3 do
                mod(1);tap("Q");mod(0)
            end
            mod(1);fire("GLOBAL_MOUSE_DOWN","Button4");mod(0);fire("GLOBAL_MOUSE_UP","Button4")
            assert(sessions.combos["CTRL+Q"]==3 and sessions.combos["CTRL+M4"]==1)
            assert(sessions:Report().chords==4)
            assert(sessions:Top()[1].key=="CTRL+Q")
            checkCaptions(0)
            click(panel.record)
            assert(not InputMonitorOverlay:IsVisible())
        """)

    def test_device_time_and_gamepad_disconnect(self):
        self.lua.execute("""
            boot();begin()
            tick(2)
            set("showMouse",false)
            padState={name="Xbox",buttons={true},buttonCount=1,stickCount=1,sticks={{x=1,y=0}}}
            tick(.1)
            tick(.4)
            padState=nil
            tick(.1);tick(3)
            local report=sessions:Report()
            near(report.keyboard.seconds,5.6)
            near(report.mouse.seconds,2)
            near(report.controller.seconds,.5)
            assert(report.controller.count==1 and report.controller.completed==0)
            assert(report.chords==0)
            tap("G")
            assert(sessions:Report().chords==0)
        """)

    def test_heatmap_preserves_lit_keys_theme_and_layout(self):
        self.lua.execute("""
            boot();begin()
            local function cell(id) return sessions.board.sections.keyboard.cells[id] end
            local idle=cell("A").fill.vertex[1]
            click(panel.heat)
            tap("A");tap("A");tap("B")
            tick(.55)
            assert(cell("A").heat and cell("A").heat~=cell("B").heat)
            assert(not cell("G").heat and cell("A").fill.vertex[1]~=idle)
            press("OnKeyDown","A")
            assert(cell("A").fill.vertex[2]==cell("A").highlight[2])
            press("OnKeyUp","A");tick(.6)
            assert(cell("A").fill.vertex[2]==cell("A").heat[2])
            set("keyboardLayout","fr")
            assert(cell("A").heat and not cell("G").heat)
            set("keyboardTheme","midnight")
            click(panel.heat)
            assert(not cell("A").heat)
            near(cell("A").fill.vertex[1],idle)
        """)

    def test_archive_has_totals_only_and_deletes_require_confirmation(self):
        self.lua.execute("""
            boot();begin()
            mod(1);tap("Q");mod(0);tick(3)
            assert(InputMonitorSessions==nil)
            click(panel.save)
            assert(not sessions.running and #InputMonitorSessions==1)
            local snapshot=InputMonitorSessions[1]
            assert(snapshot.keyboard.count==2 and snapshot.chords==1)
            local fields={date=true,keyboard=true,mouse=true,controller=true,chords=true}
            for k,v in pairs(snapshot) do
                assert(fields[k])
                if type(v)=="table" then
                    for name,n in pairs(v) do
                        assert(({count=true,hold=true,completed=true,seconds=true})[name] and type(n)=="number")
                    end
                end
            end
            click(panel.save)
            assert(#InputMonitorSessions==1)
            click(panel.record);tap("Z");tick(.1);click(panel.save)
            assert(#InputMonitorSessions==2 and snapshot.keyboard.count==2)
            click(panel.left.next)
            assert(panel.left.index~=0 and panel.right.index~=0)
            click(panel.deleteOne)
            assert(#InputMonitorSessions==2)
            StaticPopupDialogs[nativeOptions.dialog.name].OnAccept()
            assert(#InputMonitorSessions==1)
            click(panel.deleteAll)
            StaticPopupDialogs[nativeOptions.dialog.name].OnAccept()
            assert(InputMonitorSessions==nil and not next(sessions.keys) and not next(sessions.combos))
            assert(sessions:Report().keyboard.count==0)
        """)

    def test_trainer_checks_only_simultaneous_presses_and_rejects_extra_keys(self):
        self.lua.execute("""
            boot({showDeviceOverlay=false,showScrollingText=false})
            cmd("train")
            local t=InputMonitorTraining
            assert(t:IsVisible() and t.target=="CTRL+Q" and not sessions.running)
            mod(1)
            assert(t.state=="partial")
            press("OnKeyDown","Q")
            assert(t.state=="match")
            press("OnKeyUp","Q");mod(0)
            assert(t.hits==1 and t.misses==0)
            mod(1);mod(0)
            assert(t.state=="early" and t.misses==1)
            mod(1);press("OnKeyDown","X")
            assert(t.state=="wrong" and t.misses==2)
            tap("Q");press("OnKeyUp","X");mod(0)
            assert(t.hits==1 and t.misses==2)
            mod(1);press("OnKeyDown","Q");tap("X")
            press("OnKeyUp","Q");mod(0)
            assert(t.hits==1 and t.misses==3)
            click(t.next)
            assert(t.target~="CTRL+Q")
            cmd("train")
            assert(not t:IsVisible() and not InputMonitorOverlay:IsVisible())
            assert(InputMonitorSessions==nil and not next(sessions.keys))
        """)

    def test_custom_training_validation_focus_and_combat(self):
        self.lua.execute("""
            boot()
            cmd("train")
            local t=InputMonitorTraining
            click(t.custom)
            local box=InputMonitorEditor.box
            for _,bad in ipairs({"Q","Q+Q","CTRL+NO_SUCH_KEY","M4+WHEELUP","CTRL+LSTICKUP"}) do
                box:SetText(bad);box.scripts.OnEnterPressed()
                assert(InputMonitorEditor:IsVisible() and t.target=="CTRL+Q")
            end
            box:SetText("M4+STRG");box.scripts.OnEnterPressed()
            assert(t.target=="CTRL+M4")
            mod(1);fire("GLOBAL_MOUSE_DOWN","Button4");mod(0);fire("GLOBAL_MOUSE_UP","Button4")
            assert(t.hits==1 and t.misses==0)
            mod(1);chatFocused=true;tick(.01)
            assert(t.state=="paused")
            tap("Z");mod(0)
            chatFocused=false;tick(.01)
            assert(t.hits==1 and t.misses==0 and t.state=="ready")
            combat=true;fire("PLAYER_REGEN_DISABLED")
            assert(not t:IsVisible() and not sessions.training)
            cmd("train")
            assert(not t:IsVisible())
        """)

    def test_long_hold_and_input_rates_ignore_paused_time_and_ui_clicks(self):
        self.lua.execute("""
            boot();begin()
            panel.IsMouseOver=function() return true end
            fire("GLOBAL_MOUSE_DOWN","LeftButton")
            fire("GLOBAL_MOUSE_UP","LeftButton")
            panel.IsMouseOver=function() return false end
            press("OnKeyDown","G");tick(.6);press("OnKeyUp","G")
            tick(29.4)
            click(panel.record)
            tick(90)
            click(panel.record)
            tap("Q");tick(30)
            assert(panel.left.rows[1][3].text=="2.0")
            assert(panel.left.rows[1][4].text=="300")
            assert(panel.left.rows[1][5].text=="00:01:00")
            assert(panel.left.rows[2][2].text=="0")
            click(panel.heat)
            assert(sessions.heat)
            cmd("hide");cmd("show")
            assert(not sessions.running and not sessions.heat)
            tap("H")
            assert(sessions:Report().keyboard.count==2)
        """)

    def test_saved_totals_survive_profile_switch_without_copying_session(self):
        self.lua.execute("""
            boot();begin()
            tap("G");tick(1)
            click(panel.save)
            click(panel.record)
            cmd("profiles")
            nativeOptions[L.profiles..L.copyProfile]()
            InputMonitorEditor.box:SetText("Test")
            InputMonitorEditor.box.scripts.OnEnterPressed()
            assert(not sessions.running and not panel:IsVisible())
            assert(#InputMonitorSessions==1 and not db.sessions)
            assert(not db.profileStore.saved.Default.sessions)
            tap("Q")
            assert(InputMonitorSessions[1].keyboard.count==1 and not sessions.keys.Q)
            cmd("stats")
            click(panel.reset)
            StaticPopupDialogs[nativeOptions.dialog.name].OnAccept()
            assert(sessions:Report().keyboard.count==0 and #InputMonitorSessions==1)
            assert(panel.right.rows[1][2].text=="1")
        """)

    def test_archive_limit_and_loaded_records_whitelist(self):
        self.lua.execute("""
            local row={count=1,hold=.1,completed=1,seconds=1,raw="never retain"}
            InputMonitorSessions={{date="2026-12-22 07:00",mouse=row,keyboard=row,
                controller=row,chords=0,keys={Q=1}},{date="abc"}, "invalid"}
            boot();begin()
            assert(#InputMonitorSessions==1 and not InputMonitorSessions[1].keys)
            assert(not InputMonitorSessions[1].keyboard.raw)
            for i=2,sessions.limit do
                tap("G")
                click(panel.save)
                click(panel.record)
            end
            tap("Z")
            click(panel.save)
            assert(#InputMonitorSessions==sessions.limit and sessions.running and sessions.unsaved)
            assert(InputMonitorSessions[sessions.limit].date=="2026-12-22 07:00")
        """)

    def test_training_with_gamepad_and_no_caption_sources(self):
        self.lua.execute("""
            boot({showDeviceOverlay=false,showScrollingText=false})
            cmd("train")
            local t=InputMonitorTraining
            click(t.previous)
            assert(t.target=="PAD1+PAD2")
            C_GamePad.ButtonIndexToBinding=function(i) return "PAD"..(i+1) end
            padState={name="Pad",buttons={true,true},buttonCount=2}
            tick(.1)
            assert(t.state=="match")
            padState=nil;tick(.1)
            assert(t.hits==0 and t.misses==0 and t.state=="ready")
            padState={name="Pad",buttons={true,true},buttonCount=2}
            tick(.1)
            padState.buttons={false,false};tick(.1)
            assert(t.hits==1 and t.misses==0)
            assert(sessions.live.controller.count==0)
        """)

    def test_statistics_and_training_in_all_supported_languages(self):
        for locale in ("enUS", "deDE", "frFR", "esES", "esMX", "itIT"):
            with self.subTest(locale=locale):
                harness=sim.InputMonitorTests()
                harness.load_addon(locale)
                harness.lua.execute("""
                    fire("ADDON_LOADED","InputMonitor")
                    local L=addonNamespace.L
                    local stats=nativeOptions["InputMonitor"..L.statistics]
                    local train=nativeOptions["InputMonitor"..L.training]
                    stats();tick(.4)
                    assert(InputMonitorStats:IsVisible())
                    train()
                    assert(InputMonitorTraining:IsVisible() and not InputMonitorStats:IsVisible())
                    local n=#frames
                    for i=1,4 do stats();train() end
                    assert(n==#frames)
                    fire("PLAYER_REGEN_DISABLED")
                    assert(not InputMonitorTraining:IsVisible())
                """)

    def test_combat_stop_works_without_reopening_the_panel(self):
        self.lua.execute("""
            boot({showDeviceOverlay=false,showScrollingText=false})
            begin()
            combat=true
            fire("PLAYER_REGEN_DISABLED")
            assert(not panel:IsVisible() and sessions.running)
            tap("A")
            cmd("stats stop")
            tap("B")
            assert(not sessions.running and not panel:IsVisible())
            assert(sessions.keys.A==1 and not sessions.keys.B)
            combat=false;fire("PLAYER_REGEN_ENABLED")
            assert(not InputMonitorOverlay:IsVisible())
        """)

    def test_overlap_count_uses_normalized_maximal_chord_and_no_releases_after_focus(self):
        self.lua.execute("""
            boot();begin()
            mod(1);fire("MODIFIER_STATE_CHANGED","LSHIFT",1)
            press("OnKeyDown","F")
            mod(0);press("OnKeyUp","F");fire("MODIFIER_STATE_CHANGED","LSHIFT",0)
            assert(sessions.combos["CTRL+SHIFT+F"]==1 and not sessions.combos["CTRL+SHIFT"])
            mod(1);press("OnKeyDown","Q")
            chatFocused=true
            press("OnKeyUp","Q");mod(0)
            chatFocused=false;tick(.1)
            assert(sessions:Report().chords==1 and not sessions.combos["CTRL+Q"])
        """)
