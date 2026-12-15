"""Integration checks for display options, using the same WoW simulation as Core."""
import unittest

import test_input_monitor as sim


class AppearanceTests(unittest.TestCase):
    def setUp(self):
        harness = sim.InputMonitorTests()
        harness.setUp()
        self.lua = harness.lua
        self.lua.execute("""
            local create = addonNamespace.CreateDeviceBoard
            addonNamespace.CreateDeviceBoard = function(...)
                local current = create(...)
                board = board or current
                return current
            end
            function set(key, value)
                assert(nativeOptions["InputMonitor_" .. key], key):SetValue(value)
            end
            function tap(key)
                press("OnKeyDown", key)
                press("OnKeyUp", key)
            end
            cmd = SlashCmdList.INPUTMONITOR
        """)

    def test_device_scale_compact_layouts_and_custom_keys(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            set("keyboardScale", 150)
            set("mouseScale", 80)
            set("controllerScale", 125)
            assert(InputMonitorOverlay.width == 729 and InputMonitorMouseOverlay.width == 117 * .8)
            assert(InputMonitorControllerOverlay.height == 123 * 1.25)
            set("keyboardView", "75")
            assert(InputMonitorOverlay.width < 360 * 1.5)
            assert(deviceCell("F1") and board.sections.keyboard.cells.LEFT.frame:IsVisible() and not deviceCell("Num"))
            set("keyboardView", "65")
            assert(not deviceCell("F1") and board.sections.keyboard.cells.LEFT.frame:IsVisible())
            set("keyboardView", "60")
            assert(not board.sections.keyboard.cells.LEFT.frame:IsVisible() and deviceCell("Ü"))
            set("keyboardView", "wasd")
            assert(deviceCell("W") and not deviceCell("Ü"))
            cmd("keys Q E 1 SPACE")
            assert(deviceCell("Q") and deviceCell("Leer") and not deviceCell("W"))
            tap("W")
            assert(rendered("W"))
            set("keyboardView", "standard")
            assert(deviceCell("Num") and deviceCell("W"))
        """)

    def test_mouse_button_limits_and_rows_on_every_skin(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local counts = nativeOptions.InputMonitor_mouseButtonCount
            local rows = nativeOptions.InputMonitor_showMouseExtraRows
            assert(counts.control == "dropdown" and rows.control == "checkbox")
            assert(counts.category == nativeOptions.InputMonitor_mouseSkin.category)
            assert(rows.category == counts.category and rows:GetValue() and counts:GetValue() == "17")
            local options = counts.options()
            assert(#options == 5)
            set("mouseScale", 125)
            for _,skin in ipairs(addonNamespace.MouseSkinOrder) do
                set("mouseSkin", skin)
                local section = board.sections.mouse
                local cells = section.cells
                local positions = addonNamespace.MouseSkins[skin].buttons
                local shell = positions and #positions - 2 or 3
                local frameCount = #frames
                for i,n in ipairs({3,5,8,12,17}) do
                    assert(options[i][1] == tostring(n))
                    counts:SetValue(options[i][1])
                    for _,show in ipairs({false,true}) do
                        rows:SetValue(show)
                        local last = show and n or math.min(n,shell)
                        for k=1,17 do
                            local cell = cells["BUTTON"..k]
                            assert(cell.frame:IsVisible() == (k <= last), skin..":"..n..":"..k)
                            if k <= last then
                                local x, y = cell.frame.point[4], -cell.frame.point[5]
                                assert(x >= 0 and x+cell.width <= section.width)
                                assert(y >= 0 and y+cell.height <= section.height)
                            end
                        end
                        assert(cells.WHEELUP.frame:IsVisible() and cells.WHEELDOWN.frame:IsVisible())
                        assert(section.height * 1.25 == InputMonitorMouseOverlay.height)
                        if last <= shell then
                            assert(section.height < (positions and 150 or 70))
                            if positions then
                                assert(section.frame.surface.texCoord[4] < 150 / 190)
                            end
                        end
                        assert(#frames == frameCount)
                    end
                end
            end
        """)

    def test_compact_mouse_keeps_held_buttons_chords_and_history(self):
        self.lua.execute("""
            InputMonitorDB={mouseSkin="sport", mouseButtonCount="5", showMouseExtraRows=false}
            fire("ADDON_LOADED", "InputMonitor")
            assert(deviceCell("M5") and not deviceCell("M6"))
            fire("GLOBAL_MOUSE_DOWN","Button5")
            set("mouseButtonCount","3")
            assert(not deviceCell("M5"))
            set("mouseButtonCount","5")
            assert(deviceCell("M5",true))
            fire("GLOBAL_MOUSE_UP","Button5")
            tick(1.2)
            set("historyMode",true)
            fire("MODIFIER_STATE_CHANGED","LCTRL",1)
            fire("GLOBAL_MOUSE_DOWN","Button17")
            fire("GLOBAL_MOUSE_UP","Button17")
            fire("MODIFIER_STATE_CHANGED","LCTRL",0)
            assert(rendered("STRG + Taste 17") and not deviceCell("M17"))
            CameraZoomIn(1)
            assert(board.sections.mouse.cells.WHEELUP.lit)
            tick(1.2)
            assert(rendered("Mausrad hoch"))
            checkCaptions(2)
        """)

    def test_mouse_preview_and_resets_follow_visible_rows(self):
        self.lua.execute("""
            InputMonitorDB={mouseButtonCount="999",mouseSkin="sport"}
            fire("ADDON_LOADED", "InputMonitor")
            assert(InputMonitorDB.mouseButtonCount=="17" and deviceCell("M17"))
            cmd("preview mouse")
            tick(.1)
            local large = InputMonitorPreview.height
            set("showMouseExtraRows",false)
            tick(.1)
            assert(InputMonitorPreview.height < large and not deviceCell("M6"))
            set("mouseButtonCount","3")
            set("historyMode",true)
            local category=nativeOptions.InputMonitor_mouseButtonCount.category
            Settings.OpenToCategory(category:GetID())
            category.page.Header.DefaultsButton.scripts.OnClick()
            local dialog=nativeOptions.dialog
            StaticPopupDialogs[dialog.name].OnAccept(nil,dialog.data)
            assert(InputMonitorDB.historyMode and InputMonitorDB.showMouseExtraRows)
            assert(InputMonitorDB.mouseButtonCount=="17" and deviceCell("M17"))
            set("mouseButtonCount","8")
            set("showMouseExtraRows",false)
            cmd("reset")
            assert(InputMonitorDB.mouseButtonCount=="17" and InputMonitorDB.showMouseExtraRows)
            assert(deviceCell("M17"))
        """)

    def test_compact_mouse_reflows_group_without_changing_saved_anchor(self):
        self.lua.execute("""
            InputMonitorDB={mouseSkin="sport",mouseGrouped=true,controllerGrouped=true,showKeyboard=false}
            fire("ADDON_LOADED", "InputMonitor")
            cmd("pos mouse 700 500")
            local mouse, pad = InputMonitorMouseOverlay, InputMonitorControllerOverlay
            local anchor = InputMonitorDB.mousePosition
            local x,y = anchor.x,anchor.y
            for _,n in ipairs({"3","8","17"}) do
                set("mouseButtonCount",n)
                tick(.05)
                assert(mouse.point[5] - mouse.height - pad.point[5] == InputMonitorDB.groupGap)
                assert(anchor.x == x and anchor.y == y)
            end
        """)

    def test_paint_and_analog_state(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            set("keyboardHighlight", "FFFF0000")
            set("keyFontSize", 14)
            set("keyBorder", 2)
            set("roundedKeys", true)
            press("OnKeyDown", "G")
            local g = board.sections.keyboard.cells.G
            assert(g.fill.vertex[1] == 1 and g.fill.vertex[2] == 0)
            assert(g.border:IsVisible() and g.label.size == 14 and g.fill.texture:find("Rounded"))
            set("analogMotion", true)
            C_GamePad.AxisIndexToConfigName = function(i) return i == 0 and "LTrigger" or "RTrigger" end
            padState = {name="Xbox", stickCount=1, sticks={{x=.5, y=-.5}}, axisCount=2, axes={.25, .75}}
            tick(.03)
            local cells = board.sections.controller.cells
            assert(cells.PADLSTICK.dot.point[4]>0 and cells.PADLSTICK.dot.point[5]<0)
            assert(cells.PADLTRIGGER.meter.width == cells.PADLTRIGGER.width * .25)
            assert(cells.PADRTRIGGER.meter.width == cells.PADRTRIGGER.width * .75)
            padState=nil
            tick(.03)
            assert(not cells.PADLSTICK.dot:IsVisible() and not cells.PADRTRIGGER.meter:IsVisible())
        """)

    def test_highlight_contrast_tracks_held_keys_and_restores_theme(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local key = board.sections.keyboard.cells.G
            local idle = key.label.textColor[1]
            set("keyboardHighlight", "FF131B30")
            press("OnKeyDown", "G")
            assert(key.label.textColor[1] == 1)
            set("keyboardHighlight", "FFFFFFFF")
            assert(key.label.textColor[1] == 0)
            press("OnKeyUp", "G")
            tick(.5)
            assert(key.label.textColor[1] == idle)
        """)

    def test_group_alignment_snap_cancel_and_reset(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local k,m=InputMonitorOverlay,InputMonitorMouseOverlay
            cmd("pos mouse 777 222")
            assert(m.point[4]==777 and m.point[5]==222)
            set("groupGap", 16)
            set("keyboardGrouped", true)
            set("mouseGrouped", true)
            set("gridSize", 20)
            set("showGrid", true)
            set("snap", true)
            local picker=InputMonitorPositionPicker
            cmd("place keyboard")
            assert(picker:IsVisible())
            cursorX,cursorY=1207,793
            tick(.03)
            picker.scripts.OnMouseDown(picker,"LeftButton")
            assert(m.point[4] - k.point[4]==k.width+16)
            assert(InputMonitorDB.groupX==600 and InputMonitorDB.groupY==400)
            assert(InputMonitorDB.mousePosition.x==777)
            cmd("place mouse")
            cursorX=100
            tick(.03)
            assert(UISpecialFrames[1] == "InputMonitorPositionPicker")
            picker:Hide()
            assert(InputMonitorDB.groupX==600 and m.point[4] - k.point[4]==k.width+16)
            set("mouseGrouped",false)
            assert(m.point[4]==777 and m.point[5]==222)
            cmd("reset mouse")
            assert(m.point[4]~=777 and InputMonitorDB.keyboardGrouped)
        """)

    def test_caption_format_speed_lanes_repeats_and_history(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            set("scrollFontSize", 24)
            set("scrollOutline", "OUTLINE")
            set("scrollSpeed", 150)
            set("scrollLanes", 1)
            set("keyboardTextColor", "FF00FF00")
            set("mergeRepeats", true)
            tap("G")
            tap("G")
            tick(.5)
            local g=rendered("G × 2")
            assert(g.size==24 and g.flags=="OUTLINE" and g.textColor[1]==0)
            assert(g.point[5]==72)
            tap("H")
            assert(rendered("H").point[4]==g.point[4])
            set("historyMode", true)
            set("historyLines", 2)
            set("historyTime", true)
            tap("W")
            tap("W")
            tick(5)
            assert(rendered("12:34:56  W × 2"))
            tap("Q")
            tap("E")
            tick(10)
            assert(not rendered("12:34:56  W × 2") and rendered("12:34:56  E"))
            checkCaptions(2)
            chatFocused=true
            tick(.005)
            checkCaptions(0)
        """)

    def test_wheel_chord_and_preview_are_isolated(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            fire("MODIFIER_STATE_CHANGED","LCTRL",1)
            CameraZoomIn(1)
            fire("MODIFIER_STATE_CHANGED","LCTRL",0)
            assert(rendered("STRG + Mausrad hoch"))
            checkCaptions(1)
            tick(1.2)
            cmd("preview")
            assert(InputMonitorPreview:IsVisible())
            tick(.4)
            checkCaptions(0)
            combat=true
            fire("PLAYER_REGEN_DISABLED")
            assert(not InputMonitorPreview:IsVisible())
        """)

    def test_all_layouts_fit_their_keyboard_surface(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            for _, layout in ipairs(nativeOptions.InputMonitor_keyboardLayout.options()) do
                set("keyboardLayout",layout[1])
                for _, view in ipairs({"75","65","60","wasd","custom","standard"}) do
                    set("keyboardView",view)
                    local s = board.sections.keyboard
                    local visible = {}
                    for id, a in pairs(s.cells) do
                        if a.frame:IsVisible() then
                            local ax, ay = a.frame.point[4], -a.frame.point[5]
                            local message = layout[1].." "..view.." "..id
                            assert(ax>=0 and ay>=0 and ax+a.width<=s.width and ay+a.height<=s.height, message)
                            for _, b in ipairs(visible) do
                                local bx, by = b.frame.point[4], -b.frame.point[5]
                                assert(ax+a.width<=bx or bx+b.width<=ax or ay+a.height<=by or by+b.height<=ay, message)
                            end
                            visible[#visible+1] = a
                        end
                    end
                    assert(#visible>0 and (view~="wasd" or #visible==4), layout[1])
                end
            end
        """)

    def test_editor_rejects_bad_coordinates_and_saved_options_reset(self):
        self.lua.execute("""
            InputMonitorDB={keyboardView="compactInvalid",keyboardScale=900,historyLines=-20,
                mouseScale="bad",scrollFontSize=18,scrollLanes=2,groupGap=-10,controllerHighlight="?"}
            fire("ADDON_LOADED", "InputMonitor")
            local db=InputMonitorDB
            assert(db.keyboardScale==200 and db.keyboardView=="standard" and db.historyLines==1)
            assert(db.mouseScale==100 and db.groupGap==0 and db.controllerHighlight=="FF3DD1FF")
            nativeOptions["MausX / Y eingeben"]()
            local box=InputMonitorEditor.box
            box:SetText("999999 3")
            box.scripts.OnEnterPressed()
            assert(InputMonitorEditor:IsVisible())
            box:SetText("777 332")
            box.scripts.OnEnterPressed()
            assert(not InputMonitorEditor:IsVisible() and db.mousePosition.x==777)
            nativeOptions["TastaturTasten auswählen"]()
            box:SetText("Q E R")
            box.scripts.OnEnterPressed()
            assert(db.keyboardView=="custom" and deviceCell("Q") and not deviceCell("W"))
            cmd("reset")
            assert(db.keyboardView=="standard" and db.keyboardScale==100 and db.scrollLanes==5)
        """)

    def test_preview_tabs_update_without_accumulating_frames_or_stalling(self):
        self.lua.execute("""
            fire("ADDON_LOADED","InputMonitor")
            set("analogMotion", true)
            cmd("preview controller")
            tick(.1)
            cmd("preview mouse")
            tick(.1)
            cmd("preview text")
            local function sample()
                for _, widget in ipairs(frames) do
                    if widget.kind=="FontString" and widget.text=="STRG + G" and widget:IsVisible() then
                        return widget
                    end
                end
            end
            tick(.85)
            local pos=sample().point[5]
            tick(.3)
            assert(sample().point[5]<pos, "animation did not restart")
            set("scrollFontSize",24)
            tick(.02)
            assert(sample().size==24)
            local n=#frames
            for i=1,5 do
                cmd("preview keyboard")
                tick(.1)
                cmd("preview text")
                tick(.1)
            end
            assert(#frames==n)
            checkCaptions(0)
        """)

    def test_history_toggle_and_immediate_repeats_keep_current_labels(self):
        self.lua.execute("""
            fire("ADDON_LOADED","InputMonitor")
            set("combinations", false)
            set("mergeRepeats", true)
            tap("A")
            tap("A")
            assert(rendered("A × 2"))
            set("historyMode",true)
            tap("X")
            tick(3)
            tap("X")
            checkCaptions(2)
            set("historyLines",1)
            checkCaptions(1)
            set("historyMode",false)
            checkCaptions(0)
            tap("X")
            tick(1.2)
            checkCaptions(0)
        """)

    def test_grouped_displays_at_screen_edges_and_missing_axes(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            set("keyboardScale", 150)
            set("mouseSkin","sport")
            for _,name in ipairs({"keyboard","mouse","controller","text"}) do set(name.."Grouped", true) end
            set("analogMotion", true)
            padState={name="Xbox",stickCount=1,sticks={{x=0,y=0}},axes={0.9},axisCount=1}
            tick(.03)
            assert(not board.sections.controller.cells.PADLTRIGGER.meter)
            for _,target in ipairs({"0 0", "1920 1080"}) do
                cmd("pos text "..target)
                tap("G")
                tick(.6)
                local seen={}
                for _,frame in ipairs({InputMonitorOverlay,InputMonitorMouseOverlay,
                                       InputMonitorControllerOverlay,InputMonitorScrollLayer}) do
                    local x,y=frame.point[4],frame.point[5]
                    local w,h=frame:GetSize()
                    assert(x>=0 and x+w<=1920.001 and y<=1080.001 and y-h>=-.001)
                    for _,last in ipairs(seen) do
                        local a,b=last.point[4],last.point[5]
                        assert(x+w<=a or a+last.width<=x or y-h>=b or b-last.height>=y)
                    end
                    seen[#seen+1]=frame
                end
                tick(1)
            end
        """)

    def test_preview_stops_on_hide_and_unknown_keys_do_not_overwrite_selection(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            cmd("keys A B")
            cmd("keys X NOTAKEY")
            assert(InputMonitorDB.customKeys=="A B")
            cmd("preview")
            cmd("hide")
            assert(not InputMonitorPreview:IsVisible())
        """)

    def test_caption_lanes_and_held_text_survive_reconfiguration(self):
        self.lua.execute("""
            fire("ADDON_LOADED","InputMonitor")
            set("combinations", false)
            press("OnKeyDown","K")
            tick(.35)
            for i=1,9 do
                set("scrollLanes",i)
                set("direction",i%2==0 and "left" or "down")
                for _,k in ipairs({"A","B","C","D","E","F"}) do tap(k) end
                tick(.1)
                checkCaptions(7)
                tick(1.2)
                checkCaptions(1)
            end
            press("OnKeyUp","K")
            tick(1.2)
            checkCaptions(0)
        """)
