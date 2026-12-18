"""The local diagnostic panel must observe only live inputs while open."""
import unittest

import test_input_monitor as sim


class DiagnosticTests(unittest.TestCase):
    def setUp(self):
        harness = sim.InputMonitorTests()
        harness.setUp()
        self.lua = harness.lua
        self.lua.execute("""
            local create=addonNamespace.CreateDiagnostics
            addonNamespace.CreateDiagnostics=function(...)
                diag=create(...)
                return diag
            end
            cmd=SlashCmdList.INPUTMONITOR
            function tap(k) press("OnKeyDown",k); press("OnKeyUp",k) end
            function open(saved)
                InputMonitorDB=saved
                fire("ADDON_LOADED","InputMonitor")
                tap("Z")
                cmd("debug")
                panel=InputMonitorDiagnostics
                assert(panel:IsVisible() and #diag.rows==0)
            end
        """)

    def test_intervals_overlaps_filtering_and_expiry(self):
        self.lua.execute("""
            open({keyboardFilter="exclude",captionMode="chords"})
            press("OnKeyDown","W")
            tick(.1)
            press("OnKeyDown","Q")
            tick(.1)
            press("OnKeyUp","Q")
            press("OnKeyUp","W")
            assert(#diag.rows==4)
            assert(diag.rows[1].reason=="exclude" and diag.rows[1].overlap)
            assert(diag.rows[2].overlap and diag.rows[3].reason=="mode")
            assert(diag.rows[3].duration==.1 and diag.rows[4].duration==.2)
            CameraZoomIn(1)
            assert(#diag.rows==6 and diag.rows[5].id=="WHEELUP")
            assert(diag.rows[5].reason=="mode")
            tick(9.85)
            assert(#diag.rows==5)
            tick(.25)
            assert(#diag.rows==0)
        """)

    def test_preview_freezing_focus_and_close_do_not_leave_records(self):
        self.lua.execute("""
            open()
            cmd("preview text")
            tick(.5)
            assert(#diag.rows==0)
            tap("A")
            panel.freeze.scripts.OnClick()
            tick(12);tap("B")
            assert(#diag.rows==2 and diag.rows[1].id=="A")
            chatFocused=true
            fire("GLOBAL_MOUSE_DOWN","LeftButton")
            assert(#diag.rows==0 and not diag.frozen)
            tap("X"); CameraZoomOut(1); tick(.5)
            assert(#diag.rows==0)
            chatFocused=false
            fire("GLOBAL_MOUSE_UP","LeftButton")
            tap("G")
            assert(#diag.rows==2)
            panel.clear.scripts.OnClick()
            assert(#diag.rows==0)
            tap("J"); cmd("debug")
            assert(not panel:IsVisible() and #diag.rows==0)
            tap("C")
            assert(#diag.rows==0 and not InputMonitorDB.diagnostics)
        """)

    def test_short_controller_press_is_sampled_once_with_axis_and_button(self):
        self.lua.execute("""
            open()
            C_GamePad.ButtonIndexToBinding=function(i) return i==0 and "PAD1" or "PADLSTICKRIGHT" end
            C_GamePad.AxisIndexToConfigName=function() return "LTrigger" end
            padState={name="Xbox",buttons={true,true},buttonCount=2,axes={.45},axisCount=1,
                      sticks={{x=.7,y=0}},stickCount=1}
            tick(.008)
            tick(.008)
            assert(#diag.rows==2)
            padState.buttons={false,false};padState.sticks[1].x=0
            tick(.008)
            assert(#diag.rows==4)
            tick(.15)
            assert(panel.devices.text:find("Xbox") and panel.axes.text:find("LTrigger") and panel.axes.text:find("0.45"))
            padState=nil
            tick(.15)
            assert(not panel.devices.text:find("Xbox") and not panel.axes.text:find("LTrigger"))
        """)

    def test_every_frame_polling_for_one_frame_presses_without_diagnostics(self):
        self.lua.execute("""
            InputMonitorDB={controllerEveryFrame=true,historyMode=true,historyLines=16}
            local calls=0
            C_GamePad.GetDeviceMappedState=function() calls=calls+1;return padState end
            fire("ADDON_LOADED","InputMonitor")
            padState={name="Pad",buttons={false},buttonCount=1}
            local count=0
            for _,fps in ipairs({30,60,144}) do
                local start=calls
                for i=1,fps do
                    padState.buttons[1]=i==1 or i==6 or i==11
                    tick(1/fps)
                end
                count=count+3
                local rows=0
                for _,f in ipairs(frames) do
                    if f.kind=="FontString" and f.parent==InputMonitorScrollLayer and f:IsVisible() then
                        rows=rows+1
                    end
                end
                assert(rows==count and calls-start==fps and #diag.rows==0)
            end
            nativeOptions.InputMonitor_showController:SetValue(false)
            local last=calls
            tick(.01);tick(.04)
            assert(calls==last)
        """)

    def test_diagnostics_only_is_bounded_and_restores_listener_state(self):
        self.lua.execute("""
            open({showDeviceOverlay=false,showScrollingText=false})
            for i=1,190 do tap("Q") end
            assert(#diag.rows==256 and diag.rows[256].reason=="textOff")
            panel.older.scripts.OnClick()
            assert(diag.page==1)
            cmd("hide")
            assert(#diag.rows==0 and not panel:IsVisible() and not InputMonitorOverlay:IsVisible())
            cmd("show")
            assert(not InputMonitorOverlay:IsVisible())
        """)
