"""Exercise InputMonitor against a simulated WoW Lua UI."""

import json
from pathlib import Path
import unittest

from lupa.lua51 import LuaRuntime


ADDON = Path(__file__).resolve().parents[1] / "InputMonitor"

WOW = """
SlashCmdList, UIParent, frames, keyState = {}, {}, {}, {}
UISpecialFrames = {}
function date(format)
    if format=="%Y-%m-%d %H:%M" then return "2026-12-22 07:00" end
    return "12:34:56"
end
now, chatFocused, combat = 0, false, false
locale, heldMouse = "deDE", {}
missingAtlases = {}
C_Texture = {GetAtlasInfo = function(name) return not missingAtlases[name] and {} or nil end}
function GetLocale() return locale end
padID = 1
C_GamePad = {
    GetActiveDeviceID = function() return padID end,
    GetDeviceMappedState = function() return padState end,
    ButtonIndexToBinding = function(index)
        if index == 0 then return "PAD1" end
    end,
    StickIndexToConfigName = function(index)
        if index == 0 then return "Movement" end
    end,
}
function GetTime() return now end
function GetCurrentKeyBoardFocus() return chatFocused and {} or nil end
function CreateColorFromHexString(hex)
    return {GetRGB = function()
        return tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255,
            tonumber(hex:sub(7, 8), 16) / 255
    end}
end
function IsKeyDown(key) return keyState[key] == true end
function IsLeftControlKeyDown() return keyState.LCTRL == true end
function IsControlKeyDown() return keyState.LCTRL == true or keyState.RCTRL == true end
function IsShiftKeyDown() return false end
function IsAltKeyDown() return false end
function IsMetaKeyDown() return false end
wheelBindings = {MOUSEWHEELUP = "CAMERAZOOMIN", MOUSEWHEELDOWN = "CAMERAZOOMOUT"}
zoomKeys = {CAMERAZOOMIN = {"MOUSEWHEELUP"}, CAMERAZOOMOUT = {"MOUSEWHEELDOWN"}}
zoomCount = 0
function CameraZoomIn() zoomCount = zoomCount + 1 end
function CameraZoomOut() zoomCount = zoomCount + 1 end
function GetBindingAction(key) return wheelBindings[key] or "" end
function GetBindingKey(action) return unpack(zoomKeys[action] or {}) end
function hooksecurefunc(name, callback)
    local original = _G[name]
    _G[name] = function(...) original(...); callback(...) end
end
function IsMouseButtonDown(button) return heldMouse[button] or false end
function InCombatLockdown() return combat end
cursorX, cursorY = 600, 500
cursorLookups, nameplateLookups = 0, 0
function GetCursorPosition()
    cursorLookups = cursorLookups + 1
    return cursorX, cursorY
end
function UIParent:GetEffectiveScale() return 2 end
function UIParent:GetSize() return 1920, 1080 end
local plates = {}
C_NamePlate = {GetNamePlateForUnit = function(unit)
    nameplateLookups = nameplateLookups + 1
    return plates[unit]
end}
function issecretvalue(value) return type(value) == "table" and value.secret == true end
function setPlate(unit, x, y, scale)
    if not x then plates[unit] = nil; return end
    plates[unit] = {
        IsForbidden = function() return false end, IsVisible = function() return true end,
        GetCenter = function() return x, y end,
        GetEffectiveScale = function() return scale end,
    }
end

local methods = {}
for _, method in ipairs({
    "SetHeight", "SetWidth", "SetAllPoints",
    "SetMovable", "SetClampedToScreen", "RegisterForDrag", "SetJustifyH", "SetJustifyV",
    "SetWordWrap", "SetMinMaxValues", "SetValueStep",
    "SetObeyStepOnDrag", "EnableMouseWheel", "SetClipsChildren",
}) do methods[method] = function() end end
function methods:SetPropagateKeyboardInput(value)
    assert(not combat)
    self.propagates = value
end
function methods:EnableKeyboard(enabled)
    assert(not combat)
    self.keyboard = enabled
end
function methods:EnableMouse(enabled) self.mouse = enabled end
function methods:SetScript(event, handler) self.scripts[event] = handler end
function methods:HookScript(event, handler)
    local previous = self.scripts[event]
    self.scripts[event] = function(...)
        if previous then previous(...) end
        handler(...)
    end
end
function methods:RegisterEvent(event) self.events[event] = true end
function methods:UnregisterEvent(event) self.events[event] = nil end
function methods:SetText(text) self.text = text end
function methods:GetStringWidth() return #self.text * 9 end
function methods:GetStringHeight() return self.size or 18 end
function methods:SetAtlas(atlas) self.atlas = atlas end
function methods:SetTexture(texture) self.texture = texture end
function methods:SetTexCoord(...) self.texCoord = {...} end
function methods:SetBlendMode(mode) self.blendMode = mode end
function methods:SetRotation(rotation) self.rotation = rotation end
function methods:SetTextColor(...) self.textColor = {...} end
function methods:SetSize(width, height) self.width, self.height = width, height end
function methods:SetScale(value) self.scale = value end
function methods:GetFont() return self.path or "Default.ttf", self.size or 18, self.flags or "" end
function methods:SetFont(path, size, flags) self.path, self.size, self.flags = path, size, flags; return true end
function methods:GetText() return self.text end
function methods:SetFocus() self.focus = true end
function methods:HighlightText() end
function methods:SetAutoFocus() end
function methods:SetMaxLetters() end
function methods:GetSize() return self.width, self.height end
function methods:SetVertexColor(r, g, b, a) self.vertex = {r, g, b, a} end
function methods:SetAlpha(alpha) self.alpha = alpha end
function methods:SetFrameStrata(strata) self.strata = strata end
function methods:SetFrameLevel(level) self.level = level end
function methods:SetColorTexture(r, g, b, opacity)
    self.color, self.opacity = {r, g, b}, opacity
end
function methods:StartMoving() self.moving = true end
function methods:StopMovingOrSizing() self.moving = false end
function methods:ClearAllPoints() self.point = nil end
function methods:SetPoint(...) self.point = {...} end
function methods:GetPoint() return unpack(self.point) end
function methods:Show()
    if self.shown then return end
    self.shown = true
    if self.scripts.OnShow then self.scripts.OnShow(self) end
end
function methods:IsVisible()
    return self.shown and (not self.parent or not self.parent.IsVisible or self.parent:IsVisible())
end
function methods:Hide()
    if not self.shown then return end
    self.shown = false
    if self.scripts.OnHide then self.scripts.OnHide(self) end
end
function methods:SetShown(shown) if shown then self:Show() else self:Hide() end end
function methods:SetValue(value)
    self.value = value
    if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
end

local function widget(kind, name, parent)
    local item = setmetatable({
        kind = kind, parent = parent, shown = true, scripts = {}, events = {},
    }, { __index = methods })
    if name then _G[name] = item end
    table.insert(frames, item)
    return item
end
function CreateFrame(kind, name, parent, template)
    local frame = widget(kind, name, parent)
    frame.template = template
    if template == "SettingsListTemplate" then
        frame.Header = {Title = widget("FontString", nil, frame), DefaultsButton = widget("Button", nil, frame)}
        frame.Header.DefaultsButton.Text = widget("FontString", nil, frame.Header.DefaultsButton)
        frame.ScrollBox = {
            offset = 0,
            GetDerivedScrollOffset = function(self) return self.offset end,
            ScrollToOffset = function(self, offset) self.offset = offset end,
        }
        frame.Display = function(self, initializers)
            self.displayed = initializers
            self.ScrollBox.offset = 0
        end
        frame.RepairDisplay = function(self, layout) self.displayed = layout:GetInitializers() end
    end
    return frame
end
function methods:CreateTexture() return widget("Texture", nil, self) end
function methods:CreateFontString(_, _, template)
    local font = widget("FontString", nil, self)
    font.template = template
    return font
end
nativeOptions = {}
SETTINGS_DEFAULTS, CANCEL = "Defaults", "Cancel"
StaticPopupDialogs = {}
function StaticPopup_Show(name, _, _, data) nativeOptions.dialog = {name = name, data = data} end
MinimalSliderWithSteppersMixin = { Label = { Right = 2 } }
ScrollBoxConstants = { NoScrollInterpolation = true }
Settings = { VarType = { Boolean = "boolean", String = "string", Number = "number" } }
SettingsPanel = widget("Frame", nil, UIParent)
SettingsPanel:Hide()
GameMenuFrame = widget("Frame", nil, UIParent)
GameMenuFrame:Hide()
function SettingsPanel:Close()
    if self.page then self.page:Hide() end
    self:Hide()
end
local pagesByID, nextCategoryID = {}, 7
function Settings.RegisterVerticalLayoutCategory(name)
    return {name = name, GetID = function() return 7 end},
        {AddInitializer = function(_, initializer) nativeOptions.positionButton = initializer end}
end
function Settings.RegisterVerticalLayoutSubcategory(parent, name)
    return {name = name, parent = parent},
        {AddInitializer = function(_, initializer)
            if initializer.action then nativeOptions[initializer.name .. initializer.label] = initializer.action end
        end}
end
function Settings.RegisterCanvasLayoutCategory(page, name)
    local id = nextCategoryID
    nextCategoryID = id + 1
    pagesByID[id] = page
    return {name = name, page = page, GetID = function() return id end}
end
function Settings.RegisterCanvasLayoutSubcategory(parent, page, name)
    local category = Settings.RegisterCanvasLayoutCategory(page, name)
    category.parent = parent
    return category
end
function CreateVerticalLayout()
    local rows = {}
    return {
        AddInitializer = function(_, row)
            rows[#rows + 1] = row
            if row.action then nativeOptions[row.name .. row.label] = row.action end
        end,
        GetInitializers = function() return rows end,
    }
end
function CreateSettingsListSectionHeaderInitializer(name) return {heading = name} end
function Settings.RegisterAddOnCategory(category) nativeOptions.category = category end
function Settings.OpenToCategory(id)
    assert(not combat)
    nativeOptions.opened = id
    local page = assert(pagesByID[id])
    if SettingsPanel.page then SettingsPanel.page:Hide() end
    SettingsPanel.page = page
    SettingsPanel:Show()
    page:Show()
end
function Settings.RegisterProxySetting(category, key, kind, _, default, get, set)
    local setting = { kind = kind, default = default, GetValue = get,
        category = category, GetDefaultValue = function() return default end,
        SetValue = function(_, value) set(value) end }
    nativeOptions[key] = setting
    return setting
end
function chooseOutputs(mode)
    nativeOptions.InputMonitor_showDeviceOverlay:SetValue(mode ~= "text")
    nativeOptions.InputMonitor_showScrollingText:SetValue(mode ~= "devices")
end
function Settings.CreateCheckbox(_, setting)
    setting.control = "checkbox"
    return {}
end
function Settings.CreateColorSwatch(_, setting)
    setting.control = "color"
    return {SetParentInitializer = function(_, _, predicate) setting.canModify = predicate end}
end
function Settings.CreateDropdown(_, setting, options)
    setting.control, setting.options = "dropdown", options
end
function Settings.CreateSlider(_, setting, options)
    setting.control, setting.options = "slider", options
end
function Settings.CreateCheckboxInitializer(setting, _, tooltip)
    setting.tooltip = tooltip
    Settings.CreateCheckbox(nil, setting)
    return {setting = setting}
end
function Settings.CreateColorSwatchInitializer(setting)
    local row = Settings.CreateColorSwatch(nil, setting)
    row.setting = setting
    row.AddModifyPredicate = function(_, predicate) setting.canModify = predicate end
    return row
end
function Settings.CreateDropdownInitializer(setting, options)
    Settings.CreateDropdown(nil, setting, options)
    return {setting = setting}
end
function Settings.CreateSliderInitializer(setting, options)
    Settings.CreateSlider(nil, setting, options)
    return {setting = setting}
end
function Settings.CreateSliderOptions(low, high, step)
    return {low = low, high = high, step = step, SetLabelFormatter = function() end}
end
function Settings.CreateControlTextContainer()
    local data = {}
    return {Add = function(_, value, label) table.insert(data, {value, label}) end,
        GetData = function() return data end}
end
function CreateSettingsButtonInitializer(name, label, click) return {name = name, label = label, action = click} end
function fire(event, ...)
    if event == "GLOBAL_MOUSE_DOWN" or event == "GLOBAL_MOUSE_UP" then
        heldMouse[(...)] = event == "GLOBAL_MOUSE_DOWN"
    elseif event == "MODIFIER_STATE_CHANGED" then
        local key, down = ...
        keyState[key] = down == 1
    end
    for _, frame in ipairs(frames) do
        if frame.events[event] then frame.scripts.OnEvent(frame, event, ...) end
    end
end
function tick(seconds)
    now = now + seconds
    for _, frame in ipairs(frames) do
        if frame.shown and frame.scripts.OnUpdate then
            frame.scripts.OnUpdate(frame, seconds)
        end
    end
end
function press(event, key)
    keyState[key] = event == "OnKeyDown"
    for _, frame in ipairs(frames) do
        if frame.shown and frame.keyboard and frame.scripts[event] then
            frame.scripts[event](frame, key)
        end
    end
end
function rendered(text)
    for _, frame in ipairs(frames) do
        if frame.kind == "FontString" and frame.parent == InputMonitorScrollLayer
            and frame:IsVisible() and frame.text == text then
            return frame
        end
    end
    return false
end
function backdropFor(font)
    for _, frame in ipairs(frames) do
        if frame.kind == "Texture" and frame.shown and frame.point and frame.point[2] == font then
            return frame
        end
    end
end
function checkCaptions(expected)
    local visible = {}
    for _, font in ipairs(frames) do
        if font.kind == "FontString" and font.parent == InputMonitorScrollLayer and font:IsVisible() then
            assert(backdropFor(font))
            for _, other in ipairs(visible) do
                local dx = math.abs(font.point[4] - other.point[4])
                local dy = math.abs(font.point[5] - other.point[5])
                assert(dx >= (font:GetStringWidth() + other:GetStringWidth()) / 2 + 14
                    or dy >= (font:GetStringHeight() + other:GetStringHeight()) / 2 + 6,
                    font.text .. " overlaps " .. other.text)
            end
            visible[#visible + 1] = font
        end
    end
    assert(#visible == expected, #visible)
end
function deviceCell(label, lit)
    for _, font in ipairs(frames) do
        if font.kind == "FontString" and font:IsVisible() and font.text == label
            and font.parent ~= InputMonitorOverlay then
            for _, texture in ipairs(frames) do
                if texture.kind == "Texture" and texture.parent == font.parent and texture.vertex
                    and (not lit or texture.vertex[2] > 0.4) then
                    return texture
                end
            end
        end
    end
end
function findWidget(kind, parent)
    for _, frame in ipairs(frames) do
        if frame.kind == kind and (not parent or frame.parent == parent) then return frame end
    end
end
"""


class InputMonitorTests(unittest.TestCase):
    def setUp(self):
        self.load_addon("deDE")

    def load_addon(self, locale):
        self.assertTrue((ADDON / "InputMonitor.toc").is_file(), "InputMonitor addon is not implemented")
        self.lua = LuaRuntime()
        self.lua.execute(WOW)
        self.lua.globals().locale = locale
        self.lua.execute("addonNamespace = {}")
        for line in (ADDON / "InputMonitor.toc").read_text(encoding="utf-8").splitlines():
            if line.endswith(".lua"):
                self.lua.execute(
                    'assert(loadstring(...))("InputMonitor", addonNamespace)',
                    (ADDON / line).read_text(encoding="utf-8"),
                )

    def test_manifest_declares_supported_client_interfaces(self):
        manifest = (ADDON / "InputMonitor.toc").read_text(encoding="utf-8")
        self.assertIn(r"## IconTexture: Interface\Icons\INV_Gizmo_01", manifest.splitlines())
        line = next(line for line in manifest.splitlines() if line.startswith("## Interface:"))
        versions = json.loads((ADDON.parent / "tools/client-versions.json").read_text(encoding="utf-8"))
        active = {client["interface"] for client in versions["flavors"].values()}
        legacy = set(map(int, versions["legacyInterfaces"]))
        self.assertIn(50504, active)
        self.assertFalse(active & legacy)
        self.assertEqual(set(map(int, line.split(":", 1)[1].split(","))), active | legacy)

    def test_missing_client_atlases_keep_controller_symbols_and_effects_visible(self):
        self.lua.execute("""
            missingAtlases["editmode-up-arrow"] = true
            missingAtlases["gamepad-actionbar-ps-cross-normal"] = true
            missingAtlases["gamepad-actionbar-ps-cross-pressed"] = true
            missingAtlases["OBJFX_Glow"] = true
            missingAtlases["ui-hud-actionbar-iconframe-c60"] = true
            fire("ADDON_LOADED", "InputMonitor")
            nativeOptions.InputMonitor_controllerGraphic:SetValue("playstation")
            padState = {name = "DualSense", labelStyle = "Shapes", buttons = {true}, buttonCount = 1,
                sticks = {}, stickCount = 0}
            tick(0.03)
            assert(deviceCell("X", true) and not deviceCell("✕"))
            press("OnKeyDown", "UP")
            assert(deviceCell("^", true))
            nativeOptions.InputMonitor_keyboardTheme:SetValue("parchment")
            nativeOptions.InputMonitor_keyboardEffect:SetValue("surge")
            press("OnKeyDown", "G")
            local button = assert(deviceCell("G", true))
            for _, item in ipairs(frames) do
                if item.parent == button.parent and item:IsVisible()
                    and item.texture == "Interface/Buttons/UI-ActionButton-Border" then return end
            end
            error("Expected a visible fallback for the missing glow atlas")
        """)

    def test_client_without_optional_key_poll_still_tracks_key_presses_and_releases(self):
        self.lua.execute("""
            IsKeyDown, IsMetaKeyDown = nil, nil
            fire("ADDON_LOADED", "InputMonitor")
            press("OnKeyDown", "G")
            tick(0.06)
            assert(deviceCell("G", true))
            press("OnKeyUp", "G")
            tick(0.25)
            assert(not deviceCell("G", true))
            CameraZoomIn(1)
            assert(rendered("Mausrad hoch"))
        """)

    def test_each_device_scrolls_and_a_held_key_does_not_repeat(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("text")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            press("OnKeyDown", "G")
            fire("GLOBAL_MOUSE_DOWN", "RightButton")
            fire("GLOBAL_MOUSE_UP", "RightButton")
            padState = {
                name = "Test pad", labelStyle = "Generic",
                buttons = {true}, buttonCount = 1,
                sticks = {{x = 0, y = 0.8, len = 0.8}}, stickCount = 1,
                axes = {}, axisCount = 0,
            }
            tick(0.05)
            assert(rendered("G") and rendered("Rechtsklick") and rendered("A"))
            assert(rendered("Stick L · Nach oben"))
            press("OnKeyDown", "G")
            tick(2)
            assert(rendered("G") and rendered("G").alpha == 1 and not rendered("Rechtsklick"))
            padState = nil
            press("OnKeyUp", "G")
            tick(2)
            tick(2)
            assert(not rendered("G") and not rendered("A"))
        """)

    def test_keyboard_focus_and_combat_initialization(self):
        self.lua.execute("""
            combat = true
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("text")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            combat = false
            fire("PLAYER_REGEN_ENABLED")
            press("OnKeyDown", "J")
            tick(0.05)
            assert(rendered("J"))
            chatFocused = true
            press("OnKeyDown", "K")
            tick(0.05)
            assert(not rendered("J") and not rendered("K"))
            chatFocused = false
            tick(0.05)
            assert(not rendered("K"))
        """)

    def test_options_commands_and_picker_respect_combat_lockdown(self):
        self.lua.execute("""
            SlashCmdList.INPUTMONITOR()
            fire("ADDON_LOADED", "InputMonitor")
            combat = true
            SlashCmdList.INPUTMONITOR()
            SlashCmdList.INPUTMONITOR("options")
            SlashCmdList.INPUTMONITOR("place")
            assert(not SettingsPanel:IsVisible() and not InputMonitorPositionPicker:IsVisible())
            combat = false
            SlashCmdList.INPUTMONITOR()
            assert(SettingsPanel:IsVisible())
            nativeOptions["MausPunkt zum Verschieben wählen"]()
            assert(InputMonitorPositionPicker:IsVisible() and not SettingsPanel:IsVisible())
            combat = true
            local picker = InputMonitorPositionPicker
            picker.scripts.OnMouseDown(picker, "LeftButton")
            assert(not picker:IsVisible() and not SettingsPanel:IsVisible())
        """)

    def test_input_listeners_follow_device_and_addon_toggles(self):
        self.lua.execute("""
            local input
            for _, frame in ipairs(frames) do
                if frame.events.ADDON_LOADED then input = frame end
            end
            fire("ADDON_LOADED", "InputMonitor")
            assert(input.keyboard and input.propagates and input.events.MODIFIER_STATE_CHANGED)
            nativeOptions.InputMonitor_showKeyboard:SetValue(false)
            assert(not input.keyboard and not input.events.MODIFIER_STATE_CHANGED)
            assert(input.events.GLOBAL_MOUSE_DOWN and input.events.GLOBAL_MOUSE_UP)
            nativeOptions.InputMonitor_showKeyboard:SetValue(true)
            combat = true
            SlashCmdList.INPUTMONITOR("hide")
            assert(input.keyboard and input.events.PLAYER_REGEN_ENABLED)
            assert(not input.events.MODIFIER_STATE_CHANGED and not input.events.GLOBAL_MOUSE_DOWN
                and not input.events.GLOBAL_MOUSE_UP)
            combat = false
            fire("PLAYER_REGEN_ENABLED")
            assert(not input.keyboard and not input.events.PLAYER_REGEN_ENABLED)
            SlashCmdList.INPUTMONITOR("show")
            assert(input.keyboard and input.events.MODIFIER_STATE_CHANGED and input.events.GLOBAL_MOUSE_DOWN)
            nativeOptions.InputMonitor_showMouse:SetValue(false)
            assert(input.keyboard and not input.events.GLOBAL_MOUSE_DOWN and not input.events.GLOBAL_MOUSE_UP)
        """)

    def test_unpollable_localized_keys_stay_held_and_meta_can_use_generic_polling(self):
        self.lua.execute("""
            local readKey = IsKeyDown
            IsKeyDown = function(key, ...)
                if key == "ü" then return false end
                if readKey(key, ...) then return true end
            end
            fire("ADDON_LOADED", "InputMonitor")
            press("OnKeyDown", "ü")
            tick(0.35)
            assert(rendered("ü") and deviceCell("Ü", true))
            press("OnKeyUp", "ü")
            tick(1.1)
            assert(not rendered("ü") and not deviceCell("Ü", true))
            fire("MODIFIER_STATE_CHANGED", "LMETA", 1)
            assert(deviceCell("Win", true))
            keyState.LMETA = false
            tick(0.35)
            assert(not deviceCell("Win", true))
        """)

    def test_transparency_and_picked_position_persist(self):
        self.lua.execute("""
            InputMonitorDB = { transparency = 25, point = "TOPLEFT",
                relativePoint = "TOPLEFT", x = 33, y = -44 }
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("text")
            local background = findWidget("Texture", InputMonitorOverlay)
            assert(background.opacity == 0.75)
            assert(InputMonitorOverlay.point[4] == 38)
            SlashCmdList.INPUTMONITOR("")
            assert(nativeOptions.opened == 7)
            nativeOptions.InputMonitor_transparency:SetValue(100)
            assert(background.opacity == 0 and InputMonitorDB.transparency == 100)
            assert(not nativeOptions["TastaturVerschieben"])
            nativeOptions["TastaturPunkt zum Verschieben wählen"]()
            cursorX, cursorY = 40, 180
            InputMonitorPositionPicker.scripts.OnMouseDown(InputMonitorPositionPicker, "LeftButton")
            assert(InputMonitorDB.keyboardPosition.y == 90)
            assert(InputMonitorDB.scrollPosition.y == -44)
            SlashCmdList.INPUTMONITOR("lock")
            SlashCmdList.INPUTMONITOR("alpha 40")
            assert(background.opacity == 0.6)
        """)

    def test_cursor_anchor_returns_after_placement_is_cancelled(self):
        self.lua.execute("""
            InputMonitorDB = { cursorAnchor = "bottomright", x = 33, y = 44 }
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("text")
            tick(0.05)
            assert(InputMonitorScrollLayer.point[1] == "TOPLEFT")
            assert(InputMonitorScrollLayer.point[4] > 300 and InputMonitorScrollLayer.point[5] < 250)
            local x = InputMonitorScrollLayer.point[4]
            cursorX = cursorX + 80
            tick(0.05)
            assert(InputMonitorScrollLayer.point[4] == x + 40)
            SlashCmdList.INPUTMONITOR("place")
            tick(0.05)
            assert(InputMonitorScrollLayer.point[4] == 340 and InputMonitorScrollLayer.point[5] == 250)
            SlashCmdList.INPUTMONITOR("lock")
            SlashCmdList.INPUTMONITOR("cursor obenlinks")
            tick(0.05)
            assert(InputMonitorDB.scrollPosition.mode == "topleft")
            assert(InputMonitorScrollLayer.point[1] == "BOTTOMRIGHT")
            SlashCmdList.INPUTMONITOR("cursor fixed")
            assert(InputMonitorScrollLayer.point[4] == 33 and InputMonitorScrollLayer.point[5] == 44)
        """)

    def test_native_options_drive_all_directions_and_fade_duration(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("text")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            assert(InputMonitorOverlay.strata == "TOOLTIP" and InputMonitorOverlay.level >= 10000)
            assert(not rendered("Next! Helper") and not rendered("Tastatur"))
            assert(nativeOptions.category.name == "InputMonitor")
            local direction = nativeOptions.InputMonitor_direction
            local duration = nativeOptions.InputMonitor_fadeDuration
            assert(direction.control == "dropdown" and #direction.options() == 4)
            assert(duration.control == "slider" and duration.options.low <= 0.5)
            assert(nativeOptions.InputMonitor_keyboardAnchor.control == "dropdown")
            assert(nativeOptions.InputMonitor_scrollAnchor.control == "dropdown")
            assert(nativeOptions.InputMonitor_enabled.control == "checkbox")
            for mode, vector in pairs({ up = {0, 1}, down = {0, -1}, left = {-1, 0}, right = {1, 0} }) do
                direction:SetValue(mode)
                duration:SetValue(1)
                press("OnKeyDown", "X")
                local frame = rendered("X")
                assert(frame and frame.alpha == 1)
                local x, y = frame.point[4], frame.point[5]
                tick(0.25)
                assert(frame.alpha < 1 and frame.alpha > 0)
                assert((frame.point[4] - x) * vector[1] + (frame.point[5] - y) * vector[2] > 0)
                press("OnKeyUp", "X")
                tick(0.8)
                assert(not rendered("X"))
            end
            duration:SetValue(2)
            press("OnKeyDown", "Z")
            press("OnKeyUp", "Z")
            tick(1.05)
            assert(rendered("Z") and rendered("Z").alpha > 0)
            tick(1.05)
            assert(not rendered("Z") and InputMonitorDB.fadeDuration == 2)
        """)

    def test_bursts_leave_room_for_sixth_caption_and_wide_chords(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            for _, mode in ipairs({"up", "down", "left", "right"}) do
                nativeOptions.InputMonitor_direction:SetValue(mode)
                for _, key in ipairs({"A", "B", "C", "D", "E", "F"}) do
                    press("OnKeyDown", key)
                    press("OnKeyUp", key)
                end
                checkCaptions(6)
                keyState.LCTRL = true
                fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
                for _, key in ipairs({"SPACE", "BACKSPACE", "F12"}) do
                    press("OnKeyDown", key)
                    press("OnKeyUp", key)
                end
                fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
                keyState.LCTRL = false
                assert(rendered("STRG + Leertaste"))
                for i = 1, 9 do
                    checkCaptions(9)
                    tick(0.1)
                end
                tick(0.2)
                checkCaptions(0)
            end
        """)

    def test_held_previews_share_lanes_with_moving_captions_and_recycled_fonts(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            for _, key in ipairs({"A", "B", "C", "D", "E", "F"}) do press("OnKeyDown", key) end
            tick(0.35)
            checkCaptions(6)
            for _, mode in ipairs({"left", "down", "right", "up"}) do
                nativeOptions.InputMonitor_direction:SetValue(mode)
                nativeOptions.InputMonitor_fadeDuration:SetValue(1)
                press("OnKeyDown", "SPACE")
                press("OnKeyUp", "SPACE")
                nativeOptions.InputMonitor_fadeDuration:SetValue(0.3)
                press("OnKeyDown", "G")
                press("OnKeyUp", "G")
                for i = 1, 8 do
                    tick(0.03)
                    checkCaptions(8)
                end
                tick(0.2)
                checkCaptions(7)
                tick(0.6)
                checkCaptions(6)
            end
            for _, key in ipairs({"A", "B", "C", "D", "E", "F"}) do press("OnKeyUp", key) end
            checkCaptions(6)
            tick(0.4)
            checkCaptions(0)
        """)

    def test_saved_text_only_profile_limits_bursts_and_clamps_at_different_scales(self):
        self.lua.execute("""
            InputMonitorDB = {showDeviceOverlay = false, direction = "down",
                scrollPosition = {mode = "bottomright", x = 70, y = 81}}
            fire("ADDON_LOADED", "InputMonitor")
            local layer = InputMonitorScrollLayer
            for _, scale in ipairs({0.7, 1, 1.5}) do
                function UIParent:GetEffectiveScale() return scale end
                function UIParent:GetSize() return 1920 / scale, 1080 / scale end
                cursorX, cursorY = 1900, 3
                for i = 1, 60 do
                    press("OnKeyDown", "G")
                    press("OnKeyUp", "G")
                end
                tick(0.8)
                checkCaptions(36)
                local x, y = layer.point[4] + layer.width / 2, layer.point[5] - layer.height / 2
                for _, f in ipairs(frames) do
                    if f.kind == "FontString" and f.parent == layer and f:IsVisible() then
                        assert(x + f.point[4] + f:GetStringWidth()/2 + 7 <= 1920 / scale)
                        assert(y + f.point[5] - f:GetStringHeight()/2 - 3 >= 0)
                    end
                end
                tick(0.3)
                checkCaptions(0)
                cursorX, cursorY = 600, 500
                tick(0.03)
                assert(math.abs(layer.point[4] - 600 / scale - 18) < 0.001)
                assert(math.abs(layer.point[5] - 500 / scale + 18) < 0.001)
            end
            assert(InputMonitorDB.scrollPosition.x == 70 and InputMonitorDB.scrollPosition.y == 81)
        """)

    def test_device_layouts_highlight_current_and_recent_presses(self):
        self.lua.execute("""
            NextHelperDB = { transparency = 48 }
            fire("ADDON_LOADED", "InputMonitor")
            assert(InputMonitorDB.transparency == 48)
            assert(deviceCell("Ü") and deviceCell("ß"))
            local key = deviceCell("Ü")
            local idle = key.vertex[2]
            press("OnKeyDown", "ü")
            assert(key.vertex[2] > idle)
            tick(0.5)
            assert(key.vertex[2] > idle)
            press("OnKeyUp", "ü")
            tick(0.5)
            assert(key.vertex[2] == idle)

            local layout = nativeOptions.InputMonitor_keyboardLayout
            layout:SetValue("fr")
            assert(deviceCell("É 2") and not deviceCell("Ü"))
            layout:SetValue("es")
            assert(deviceCell("Ñ"))
            layout:SetValue("us")
            assert(deviceCell("[") and not deviceCell("Ñ"))

            local mouse = deviceCell("M4")
            local before = mouse.vertex[2]
            fire("GLOBAL_MOUSE_DOWN", "Button4")
            assert(mouse.vertex[2] > before)
            fire("GLOBAL_MOUSE_UP", "Button4")
            tick(0.5)
            assert(mouse.vertex[2] == before)
        """)

    def test_controller_changes_resolve_releases_before_new_presses(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            C_GamePad.ButtonIndexToBinding = function(i) return "PAD" .. (i + 1) end
            local function sample(a, b)
                padState = {name = "Xbox", buttonCount = 2, buttons = {a, b}}
                tick(0.03)
            end
            sample(true, false)
            sample(false, true)
            assert(rendered("A") and not rendered("A + B"))
            sample(false, false)
            assert(rendered("B") and not rendered("A + B"))
            tick(1.1)
            sample(true, false)
            sample(true, true)
            sample(false, true)
            assert(rendered("A + B") and not rendered("A"))
            sample(false, false)
            assert(not rendered("B"))
            nativeOptions.InputMonitor_controllerGraphic:SetValue("playstation")
            sample(true, false)
            sample(false, false)
            assert(rendered("✕"))
        """)

    def test_switching_off_an_unrelated_device_preserves_the_open_chord(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            press("OnKeyDown", "G")
            nativeOptions.InputMonitor_showController:SetValue(false)
            nativeOptions.InputMonitor_showMouse:SetValue(false)
            press("OnKeyUp", "G")
            assert(rendered("STRG + G"))
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
        """)

    def test_controller_polling_tracks_short_presses_at_different_frame_rates(self):
        self.lua.execute("""
            local polls = 0
            C_GamePad.GetDeviceMappedState = function()
                polls = polls + 1
                return padState
            end
            C_GamePad.ButtonIndexToBinding = function() return "PAD1" end
            fire("ADDON_LOADED", "InputMonitor")
            for _, fps in ipairs({30, 60, 144}) do
                padState = {name = "Xbox", buttonCount = 1, buttons = {false}}
                local before = polls
                for i = 1, 2 * fps do tick(1 / fps) end
                local expected = 2 * math.min(40, fps)
                assert(math.abs(polls - before - expected) <= 1, fps)
                assert(not rendered("A"))
                for _, pressed in ipairs({true, false}) do
                    padState.buttons[1] = pressed
                    for i = 1, math.ceil(fps * 0.06) do tick(1 / fps) end
                end
                assert(rendered("A"), fps)
            end
        """)

    def test_controller_polling_keeps_remainder_and_pauses_without_outputs(self):
        self.lua.execute("""
            local polls = 0
            C_GamePad.GetDeviceMappedState = function() polls = polls + 1 end
            fire("ADDON_LOADED", "InputMonitor")
            for i = 1, 120 do tick(1 / 60) end
            assert(polls >= 79 and polls <= 80, polls)
            local before = polls
            tick(0.5)
            assert(polls == before + 1)
            nativeOptions.InputMonitor_showDeviceOverlay:SetValue(false)
            nativeOptions.InputMonitor_showScrollingText:SetValue(false)
            for i = 1, 60 do tick(1 / 60) end
            assert(polls == before + 1)
            press("OnKeyDown", "G")
            SlashCmdList.INPUTMONITOR("place mouse")
            cursorX = 860
            tick(0.05)
            assert(InputMonitorMouseOverlay.point[4] == 430 and polls == before + 1)
            SlashCmdList.INPUTMONITOR("lock")
            nativeOptions.InputMonitor_showDeviceOverlay:SetValue(true)
            assert(not deviceCell("G", true))
            tick(0.05)
            assert(polls == before + 2)
        """)

    def test_static_effect_stays_in_place_and_animated_effect_resumes(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local option = nativeOptions.InputMonitor_keyboardEffect
            option:SetValue("silver")
            press("OnKeyDown", "K")
            local effect
            for _, f in ipairs(frames) do
                if f.atlas == "bags-glow-white" and f:IsVisible() then effect = f end
            end
            local point = effect.point
            tick(0.05)
            assert(effect.point == point and effect:IsVisible())
            option:SetValue("orbit")
            local angle = effect.rotation
            tick(0.05)
            assert(effect.rotation ~= angle)
            option:SetValue("silver")
            press("OnKeyUp", "K")
            tick(0.5)
            assert(not effect:IsVisible())
            press("OnKeyDown", "K")
            assert(effect:IsVisible())
        """)

    def test_controller_buttons_have_a_gap_between_shoulder_and_direction(self):
        self.lua.execute("""
            local create = addonNamespace.CreateDeviceBoard
            local board
            addonNamespace.CreateDeviceBoard = function(...)
                board = create(...)
                return board
            end
            fire("ADDON_LOADED", "InputMonitor")
            for _, style in ipairs({"xbox", "playstation"}) do
                nativeOptions.InputMonitor_controllerStyle:SetValue(style)
                local cells = board.sections.controller.cells
                local shoulder = cells.PADLSHOULDER
                local up = style == "xbox" and cells.LStickUp or cells.PADDUP
                assert(shoulder.frame.point[5] - shoulder.height >= up.frame.point[5] + 2)
                for id, a in pairs(cells) do
                    for other, b in pairs(cells) do
                        if id < other then
                            local ax, ay = a.frame.point[4], -a.frame.point[5]
                            local bx, by = b.frame.point[4], -b.frame.point[5]
                            assert(ax + a.width <= bx or bx + b.width <= ax
                                or ay + a.height <= by or by + b.height <= ay, id .. " / " .. other)
                        end
                    end
                end
            end
        """)

    def test_controller_brand_autodetection_switch_and_sticks(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            padState = {
                name = "DualSense", labelStyle = "Shapes",
                buttons = {true}, buttonCount = 1,
                sticks = {{x = 0, y = 0.8, len = 0.8}}, stickCount = 1,
                axes = {}, axisCount = 0,
            }
            tick(0.05)
            local cross = deviceCell("✕")
            assert(cross and cross.vertex[2] > 0.4)
            assert(deviceCell("Up", true))
            assert(deviceCell("L3"))
            nativeOptions.InputMonitor_controllerStyle:SetValue("xbox")
            assert(deviceCell("LT") and deviceCell("LB") and not deviceCell("✕"))
        """)

    def test_controller_accepts_missing_apis_and_incomplete_mapped_state(self):
        self.lua.execute("""
            local gamepad = C_GamePad
            C_GamePad = nil
            fire("ADDON_LOADED", "InputMonitor")
            tick(0.05)
            C_GamePad = {}
            tick(0.05)
            C_GamePad.GetActiveDeviceID = gamepad.GetActiveDeviceID
            tick(0.05)
            C_GamePad = gamepad
            local readPad = gamepad.GetDeviceMappedState
            gamepad.GetDeviceMappedState = function(id)
                assert(id > 0)
                return readPad(id)
            end
            padID = 0
            tick(0.05)
            padID = 1
            padState = {buttonCount = 1, stickCount = 1}
            tick(0.05)
            padState = {buttons = {}, sticks = {}}
            tick(0.05)
            gamepad.ButtonIndexToBinding, gamepad.StickIndexToConfigName = nil, nil
            padState = {buttons = {true}, buttonCount = 1, sticks = {{x = 0.8}}, stickCount = 2}
            tick(0.05)
            assert(rendered("Stick 1 · Nach rechts"))
        """)

    def test_stick_hysteresis_keeps_one_caption_and_resets_with_the_pad(self):
        self.load_addon("enUS")
        self.lua.execute("""
            local board
            local createBoard = addonNamespace.CreateDeviceBoard
            addonNamespace.CreateDeviceBoard = function(...)
                board = createBoard(...)
                return board
            end
            fire("ADDON_LOADED", "InputMonitor")
            local stick = {x = 0, y = 0}
            local pad = {
                name = "Xbox", labelStyle = "Letters", buttonCount = 0,
                sticks = {stick}, stickCount = 1,
            }
            padState = pad
            local function captions(text)
                local count = 0
                for _, frame in ipairs(frames) do
                    if frame.kind == "FontString" and frame.parent == InputMonitorScrollLayer
                        and frame:IsVisible() and frame.text == text then count = count + 1 end
                end
                return count
            end
            local function held(direction)
                return board.sections.controller.cells["LStick" .. direction].down
            end
            local right = "Stick L · Right"
            for i = 1, 10 do
                stick.x = i % 2 == 1 and 0.251 or 0.249
                tick(0.026)
            end
            tick(0.4)
            assert(captions(right) == 1, captions(right))
            assert(held("Right"))

            stick.x = 0
            tick(0.026)
            assert(not held("Right"), "stick highlight did not clear")
            stick.x, stick.y = 0.26, 0.26
            tick(0.026)
            assert(captions(right) == 2 and rendered("Stick L · Up"))
            stick.x = -0.26
            tick(0.026)
            assert(rendered("Stick L · Left"))

            padID = 2
            stick.x, stick.y = -0.249, 0.249
            tick(0.026)
            assert(not held("Left") and not held("Up"))
            stick.x = 0.26
            tick(0.026)
            assert(captions(right) == 3)
            padState = nil
            tick(0.4)
            assert(not held("Right"), "stick highlight did not clear")
            local afterDisconnect = captions(right)
            padState = pad
            stick.x = 0.249
            tick(0.026)
            assert(captions(right) == afterDisconnect and not held("Right"))
        """)

    def test_combinations_scroll_when_the_first_member_is_released(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("both")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            press("OnKeyDown", "SPACE")
            assert(deviceCell("Strg", true) and deviceCell("Leer", true))
            assert(not rendered("STRG + Leertaste") and not rendered("Leertaste"))
            press("OnKeyUp", "SPACE")
            local combo = rendered("STRG + Leertaste")
            assert(combo and combo.template == "GameFontNormalLarge")
            assert(combo.textColor[1] == 1 and combo.textColor[2] == 0.88)
            assert(not rendered("Leertaste") and not rendered("Strg L"))
            tick(0.25)
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            assert(rendered("STRG + Leertaste") == combo and combo.alpha < 1)
            tick(1.1)
            assert(not rendered("STRG + Leertaste"))
            chooseOutputs("text")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            press("OnKeyDown", "SPACE")
            assert(rendered("Leertaste") and not rendered("STRG + Leertaste"))
            press("OnKeyUp", "SPACE")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            assert(not rendered("STRG + Leertaste"))
        """)

    def test_device_toggle_discards_chords_that_were_in_progress(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("both")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            fire("GLOBAL_MOUSE_DOWN", "RightButton")
            nativeOptions.InputMonitor_showMouse:SetValue(false)
            fire("GLOBAL_MOUSE_UP", "RightButton")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            assert(not rendered("STRG + Rechtsklick") and not rendered("Rechtsklick"))
            assert(deviceCell("Ü") and not deviceCell("M4"))

            nativeOptions.InputMonitor_showMouse:SetValue(true)
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            fire("GLOBAL_MOUSE_DOWN", "RightButton")
            fire("GLOBAL_MOUSE_DOWN", "RightButton")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            assert(rendered("STRG + Rechtsklick"))
            fire("GLOBAL_MOUSE_UP", "RightButton")
        """)

    def test_overlapping_chords_each_appear_on_release_with_a_shared_modifier(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            press("OnKeyDown", "A")
            press("OnKeyUp", "A")
            assert(rendered("STRG + A") and not rendered("STRG + B"))
            press("OnKeyDown", "B")
            press("OnKeyUp", "B")
            assert(rendered("STRG + A") and rendered("STRG + B"))
            assert(not rendered("STRG + A + B"))
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            assert(not rendered("Strg L"))
        """)

    def test_emitted_chord_retires_held_modifier_preview_without_recreating_it(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            tick(0.35)
            assert(rendered("Strg L"))
            press("OnKeyDown", "A")
            press("OnKeyUp", "A")
            assert(rendered("STRG + A") and not rendered("Strg L"))
            tick(0.1)
            assert(rendered("STRG + A") and not rendered("Strg L"))
            press("OnKeyDown", "B")
            press("OnKeyUp", "B")
            assert(rendered("STRG + B"))
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            assert(not rendered("Strg L"))
        """)

    def test_a_held_key_wobbles_past_the_normal_fade_until_released(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            nativeOptions.InputMonitor_fadeDuration:SetValue(0.3)
            press("OnKeyDown", "K")
            tick(0.34)
            local held = rendered("K")
            assert(held and held.alpha == 1 and deviceCell("K", true))
            local x, y = held.point[4], held.point[5]
            tick(0.06)
            assert(held.point[4] ~= x or held.point[5] ~= y)
            tick(1.1)
            assert(rendered("K") == held and held.alpha == 1)
            press("OnKeyUp", "K")
            tick(0.1)
            assert(rendered("K") and rendered("K").alpha < 1)
            tick(0.4)
            assert(not rendered("K") and not deviceCell("K", true))
        """)

    def test_device_switches_hide_and_exclude_each_input(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local keyboard = nativeOptions.InputMonitor_showKeyboard
            local mouse = nativeOptions.InputMonitor_showMouse
            local controller = nativeOptions.InputMonitor_showController
            assert(keyboard.control == "checkbox" and mouse.control == "checkbox"
                and controller.control == "checkbox")
            local mousePoint, padPoint = InputMonitorMouseOverlay.point, InputMonitorControllerOverlay.point
            keyboard:SetValue(false)
            assert(not deviceCell("Ü") and deviceCell("M4") and deviceCell("LB"))
            assert(InputMonitorMouseOverlay.point == mousePoint and InputMonitorControllerOverlay.point == padPoint)
            mouse:SetValue(false)
            assert(not deviceCell("M4") and deviceCell("LB"))
            assert(not InputMonitorMouseOverlay:IsVisible() and InputMonitorControllerOverlay.point == padPoint)
            controller:SetValue(false)
            assert(not deviceCell("LB"))

            chooseOutputs("text")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            press("OnKeyDown", "Q")
            fire("GLOBAL_MOUSE_DOWN", "RightButton")
            padState = { name = "Xbox", labelStyle = "Letters", buttonCount = 1,
                buttons = {true}, sticks = {}, stickCount = 0, axes = {}, axisCount = 0 }
            tick(0.05)
            assert(not rendered("Q") and not rendered("Rechtsklick") and not rendered("A"))
            mouse:SetValue(true)
            fire("GLOBAL_MOUSE_UP", "RightButton")
            fire("GLOBAL_MOUSE_DOWN", "RightButton")
            assert(rendered("Rechtsklick") and not rendered("A"))
        """)

    def test_native_options_follow_the_client_language(self):
        for locale, fixed_label, key in (
            ("enUS", "Fixed on screen", "["),
            ("frFR", "Fixe à l’écran", "É 2"),
            ("deDE", "Fest auf dem Bildschirm", "Ü"),
            ("esES", "Fija en pantalla", "Ñ"),
        ):
            with self.subTest(locale=locale):
                self.load_addon(locale)
                self.lua.execute("""
                    fire("ADDON_LOADED", "InputMonitor")
                    local label, key = ...
                    assert(nativeOptions.InputMonitor_keyboardAnchor.options()[1][2] == label)
                    assert(deviceCell(key))
                """, fixed_label, key)

    def test_mouse_wheel_tooltip_explains_zoom_in_each_language(self):
        for locale, phrase in (("enUS", "camera zoom"), ("deDE", "Kamerazoom"),
                               ("frFR", "zoom de la caméra"), ("esES", "zoom de la cámara"),
                               ("esMX", "zoom de la cámara")):
            with self.subTest(locale=locale):
                self.load_addon(locale)
                self.lua.execute('fire("ADDON_LOADED", "InputMonitor")')
                self.assertIn(phrase, self.lua.globals().nativeOptions.InputMonitor_showMouse.tooltip)

    def test_scrolling_colors_and_backdrop_can_be_adjusted_independently(self):
        self.lua.execute("""
            InputMonitorDB = { transparency = 42 }
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("text")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            local useColor = nativeOptions.InputMonitor_useCustomScrollColor
            local fontColor = nativeOptions.InputMonitor_scrollTextColor
            local backgroundColor = nativeOptions.InputMonitor_scrollBackgroundColor
            local transparency = nativeOptions.InputMonitor_scrollBackgroundTransparency
            assert(fontColor.control == "color" and backgroundColor.control == "color")
            assert(not fontColor.canModify() and transparency:GetValue() == 42)

            press("OnKeyDown", "G")
            local font = rendered("G")
            local backdrop = backdropFor(font)
            assert(font and font.textColor[2] == 0.88 and backdrop)
            assert(math.abs(backdrop.opacity - 0.58) < 0.001)
            useColor:SetValue(true)
            assert(fontColor.canModify())
            fontColor:SetValue("FF00FF80")
            backgroundColor:SetValue("FF336699")
            transparency:SetValue(65)
            assert(font.textColor[1] == 0 and font.textColor[2] == 1)
            assert(backdrop.color[1] == 0.2 and backdrop.color[2] == 0.4 and backdrop.color[3] == 0.6)
            assert(math.abs(backdrop.opacity - 0.35) < 0.001 and InputMonitorDB.transparency == 42)
            tick(0.25)
            assert(font.alpha == 0.75 and backdrop.alpha == font.alpha)
            transparency:SetValue(100)
            assert(backdrop.opacity == 0)
            useColor:SetValue(false)
            assert(font.textColor[2] == 0.88)
            press("OnKeyUp", "G")
            tick(1)
            assert(not font.shown and not backdrop.shown)
        """)

    def test_native_subcategories_keep_shared_sources_and_parallel_output_controls(self):
        self.lua.execute("""
            InputMonitorDB = { display = "text" }
            fire("ADDON_LOADED", "InputMonitor")
            local root = nativeOptions.category
            local devices = nativeOptions.InputMonitor_showDeviceOverlay
            local text = nativeOptions.InputMonitor_showScrollingText
            assert(devices.control == "checkbox" and text.control == "checkbox")
            assert(devices.category == root and text.category == root)
            assert(nativeOptions.InputMonitor_showKeyboard.category == root)
            assert(not devices:GetValue() and text:GetValue() and InputMonitorDB.display == nil)
            assert(nativeOptions.InputMonitor_keyboardLayout.category.name == "Geräteansicht")
            assert(nativeOptions.InputMonitor_fadeDuration.category.name == "Scrolling Combat Text")
            assert(nativeOptions.InputMonitor_keyboardAnchor.category.name == "Position")
            assert(nativeOptions.InputMonitor_scrollAnchor.category.name == "Position")
            assert(nativeOptions.InputMonitor_keyboardLayout.category.parent == root)
            assert(nativeOptions.InputMonitor_scrollBackgroundColor.category == nativeOptions.InputMonitor_direction.category)
            assert(not deviceCell("Ü"))

            nativeOptions.InputMonitor_combinations:SetValue(false)
            devices:SetValue(true)
            press("OnKeyDown", "G")
            assert(rendered("G") and deviceCell("G", true))
            local visibleText = rendered("G")
            devices:SetValue(false)
            assert(rendered("G") == visibleText and not deviceCell("Ü"))
            devices:SetValue(true)
            assert(deviceCell("G", true) and rendered("G") == visibleText)
            text:SetValue(false)
            assert(not rendered("G") and deviceCell("G", true))
            tick(0.5)
            assert(not rendered("G") and deviceCell("G", true))
            press("OnKeyUp", "G")
            nativeOptions.InputMonitor_combinations:SetValue(true)
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            press("OnKeyDown", "G")
            assert(deviceCell("G", true))
            press("OnKeyUp", "G")
            assert(not rendered("STRG + G"))
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            devices:SetValue(false)
            assert(not devices:GetValue() and not text:GetValue())
        """)

    def test_positions_can_be_picked_independently_and_cancelled(self):
        self.lua.execute("""
            InputMonitorDB = { cursorAnchor = "bottomright", point = "BOTTOM", x = 33, y = 44 }
            fire("ADDON_LOADED", "InputMonitor")
            local device = nativeOptions.InputMonitor_keyboardAnchor
            local scroll = nativeOptions.InputMonitor_scrollAnchor
            assert(device:GetValue() == "bottomright" and scroll:GetValue() == "bottomright")
            nativeOptions["TastaturPunkt zum Verschieben wählen"]()
            cursorX, cursorY = 640, 840
            InputMonitorPositionPicker.scripts.OnMouseDown(InputMonitorPositionPicker, "LeftButton")
            assert(device:GetValue() == "fixed" and scroll:GetValue() == "bottomright")
            assert(InputMonitorOverlay.point[4] == 320 and InputMonitorOverlay.point[5] == 420)
            nativeOptions["Scrolling Combat TextPunkt zum Verschieben wählen"]()
            cursorX, cursorY = 870, 300
            InputMonitorPositionPicker.scripts.OnMouseDown(InputMonitorPositionPicker, "RightButton")
            assert(scroll:GetValue() == "bottomright")
            nativeOptions["Scrolling Combat TextPunkt zum Verschieben wählen"]()
            InputMonitorPositionPicker.scripts.OnMouseDown(InputMonitorPositionPicker, "LeftButton")
            assert(scroll:GetValue() == "fixed" and InputMonitorScrollLayer.point[4] == 435)
            assert(InputMonitorScrollLayer.point[5] == 150 and InputMonitorOverlay.point[4] == 320)
        """)

    def test_point_picker_restores_the_options_page_and_its_scroll_offset(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local category = nativeOptions.InputMonitor_scrollAnchor.category
            local picker = InputMonitorPositionPicker
            Settings.OpenToCategory(category:GetID())
            category.page.ScrollBox:ScrollToOffset(186)

            nativeOptions["Scrolling Combat TextPunkt zum Verschieben wählen"]()
            assert(picker:IsVisible() and not SettingsPanel:IsVisible())
            picker.scripts.OnMouseDown(picker, "LeftButton")
            assert(not picker:IsVisible())
            assert(SettingsPanel:IsVisible() and category.page:IsVisible(), "position page must reopen")
            assert(category.page.ScrollBox:GetDerivedScrollOffset() == 186, "restore the scroll offset")

            category.page.ScrollBox:ScrollToOffset(74)
            nativeOptions["MausPunkt zum Verschieben wählen"]()
            picker.scripts.OnMouseDown(picker, "RightButton")
            assert(SettingsPanel:IsVisible() and category.page:IsVisible(), "cancel must reopen the position page")
            assert(category.page.ScrollBox:GetDerivedScrollOffset() == 74)

            SettingsPanel:Close()
            SlashCmdList.INPUTMONITOR("place mouse")
            picker.scripts.OnMouseDown(picker, "LeftButton")
            assert(not SettingsPanel:IsVisible(), "slash command must not open the options")
        """)

    def test_text_follows_player_and_target_without_moving_devices(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local scroll = nativeOptions.InputMonitor_scrollAnchor
            local devicePoint = InputMonitorOverlay.point
            setPlate("player", 500, 300, 1)
            scroll:SetValue("playerLeft")
            tick(0.05)
            assert(InputMonitorScrollLayer.point[4] < 250 and InputMonitorScrollLayer.point[5] == 150)
            scroll:SetValue("playerRight")
            tick(0.05)
            assert(InputMonitorScrollLayer.point[4] > 250)
            setPlate("player")
            tick(0.05)
            assert(InputMonitorScrollLayer.point[3] == "CENTER")
            setPlate("target", 900, 600, 1)
            scroll:SetValue("target")
            tick(0.05)
            assert(InputMonitorScrollLayer.point[4] == 450 and InputMonitorScrollLayer.point[5] > 300)
            setPlate("target", 840, 620, 1)
            tick(0.05)
            assert(InputMonitorScrollLayer.point[4] == 420 and InputMonitorOverlay.point == devicePoint)
            setPlate("target", {secret = true}, 620, 1)
            tick(0.05)
            assert(InputMonitorScrollLayer.point[3] == "BOTTOM")
        """)

    def test_position_defaults_restore_coordinates_and_full_reset_uses_enabled_devices(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local keys = {"keyboardPosition", "mousePosition", "controllerPosition", "scrollPosition"}
            local defaults = {}
            for _, key in ipairs(keys) do
                local p = InputMonitorDB[key]
                defaults[key] = {point = p.point, relativePoint = p.relativePoint, x = p.x, y = p.y}
            end
            local function checkDefaults()
                for key, expected in pairs(defaults) do
                    local p = InputMonitorDB[key]
                    assert(p.point == expected.point and p.relativePoint == expected.relativePoint
                        and p.x == expected.x and p.y == expected.y and p.mode == "fixed", key)
                end
            end
            nativeOptions.InputMonitor_direction:SetValue("left")
            nativeOptions.InputMonitor_keyboardAnchor:SetValue("bottomright")
            SlashCmdList.INPUTMONITOR("place mouse")
            local picker = InputMonitorPositionPicker
            picker.scripts.OnMouseDown(picker, "LeftButton")
            local category = nativeOptions.InputMonitor_mouseAnchor.category
            Settings.OpenToCategory(category:GetID())
            category.page.Header.DefaultsButton.scripts.OnClick()
            local dialog = nativeOptions.dialog
            StaticPopupDialogs[dialog.name].OnAccept(nil, dialog.data)
            checkDefaults()
            assert(InputMonitorDB.direction == "left")
            for _, option in ipairs({"showKeyboard", "showMouse", "showController"}) do
                nativeOptions["InputMonitor_" .. option]:SetValue(false)
                SlashCmdList.INPUTMONITOR("reset")
                checkDefaults()
                assert(InputMonitorDB[option])
            end
        """)

    def test_shared_cursor_anchors_keep_visible_frames_separate(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local outputs = {InputMonitorOverlay, InputMonitorMouseOverlay,
                InputMonitorControllerOverlay, InputMonitorScrollLayer}
            local function checkLayout()
                local rects = {}
                for _, f in ipairs(outputs) do
                    if f:IsVisible() then
                        local p = f.point
                        local x = p[4] - (p[1]:find("RIGHT") and f.width or 0)
                        local y = p[5] - (p[1]:find("TOP") and f.height or 0)
                        local right, top = x + f.width, y + f.height
                        if f == InputMonitorScrollLayer then
                            local direction = InputMonitorDB.direction
                            if direction == "up" then top = top + 96
                            elseif direction == "down" then y = y - 96
                            else
                                -- Two 30-unit rows on either side of the center.
                                y, top = y - 60, top + 60
                                if direction == "left" then x = x - 96 else right = right + 96 end
                            end
                            local cx, cy = p[4] + (p[1]:find("RIGHT") and -120 or 120),
                                p[5] + (p[1]:find("TOP") and -19 or 19)
                            for _, font in ipairs(frames) do
                                if font.kind == "FontString" and font.parent == f and font:IsVisible() then
                                    local w, h = font:GetStringWidth() / 2 + 7, font:GetStringHeight() / 2 + 3
                                    local fx, fy = cx + font.point[4], cy + font.point[5]
                                    x, right = math.min(x, fx - w), math.max(right, fx + w)
                                    y, top = math.min(y, fy - h), math.max(top, fy + h)
                                end
                            end
                        end
                        for _, other in ipairs(rects) do
                            assert(right <= other.x or other.right <= x
                                or top <= other.y or other.top <= y, f.name)
                        end
                        assert(x >= 0 and y >= 0 and right <= 1920 and top <= 1080)
                        rects[#rects + 1] = {x = x, y = y, right = right, top = top}
                    end
                end
            end
            for _, mode in ipairs({"bottomright", "bottomleft", "topright", "topleft"}) do
                cursorX, cursorY = 1920, 1080
                for _, name in ipairs({"keyboard", "mouse", "controller", "scroll"}) do
                    nativeOptions["InputMonitor_" .. name .. "Anchor"]:SetValue(mode)
                end
                for _, direction in ipairs({"up", "down", "left", "right"}) do
                    nativeOptions.InputMonitor_direction:SetValue(direction)
                    cursorX, cursorY = 2, 2
                    for i = 1, 12 do
                        press("OnKeyDown", "BACKSPACE")
                        press("OnKeyUp", "BACKSPACE")
                    end
                    tick(0.05)
                    checkLayout()
                    cursorX, cursorY = 3838, 2158
                    tick(0.85)
                    checkLayout()
                    tick(0.2)
                end
                nativeOptions.InputMonitor_mouseSkin:SetValue("sport")
                nativeOptions.InputMonitor_keyboardTKL:SetValue(true)
                checkLayout()
                cursorX, cursorY = 2, 2
                cursorLookups = 0
                tick(0.03)
                assert(cursorLookups == 1)
                checkLayout()
                cursorX, cursorY = 3838, 2158
                tick(0.03)
                checkLayout()
                nativeOptions.InputMonitor_showMouse:SetValue(false)
                checkLayout()
                nativeOptions.InputMonitor_showMouse:SetValue(true)
                checkLayout()
            end
        """)

    def test_hidden_device_positions_skip_updates_and_share_one_cursor_sample_when_shown(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            nativeOptions.InputMonitor_keyboardAnchor:SetValue("bottomright")
            nativeOptions.InputMonitor_mouseAnchor:SetValue("bottomleft")
            nativeOptions.InputMonitor_controllerAnchor:SetValue("topright")
            local positions = {InputMonitorOverlay, InputMonitorMouseOverlay, InputMonitorControllerOverlay}
            local previous = {}
            for i, frame in ipairs(positions) do previous[i] = frame.point end
            nativeOptions.InputMonitor_showDeviceOverlay:SetValue(false)
            cursorX = 860
            cursorLookups = 0
            for i = 1, 60 do tick(0.026) end
            assert(cursorLookups == 0)
            for i, frame in ipairs(positions) do assert(frame.point == previous[i]) end
            press("OnKeyDown", "G")
            press("OnKeyUp", "G")
            assert(rendered("G"))

            nativeOptions.InputMonitor_showDeviceOverlay:SetValue(true)
            assert(cursorLookups == 1)
            assert(positions[1].point[4] == 448)
            assert(positions[2].point[4] == 412)
            assert(positions[3].point[4] == 448)
            cursorX = 960
            cursorLookups = 0
            tick(0.026)
            assert(cursorLookups == 1 and positions[2].point[4] == 462)
            nativeOptions.InputMonitor_showKeyboardDiagram:SetValue(false)
            local keyboardPoint = positions[1].point
            cursorX = 1000
            cursorLookups = 0
            tick(0.026)
            assert(cursorLookups == 1 and positions[1].point == keyboardPoint)
            assert(positions[2].point[4] == 482)
        """)

    def test_hidden_text_skips_nameplates_and_can_be_positioned_while_disabled(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            setPlate("target", 900, 600, 1)
            nativeOptions.InputMonitor_scrollAnchor:SetValue("target")
            local scrolling = nativeOptions.InputMonitor_showScrollingText
            local layer = InputMonitorScrollLayer
            local previous = layer.point
            scrolling:SetValue(false)
            setPlate("target", 840, 620, 1)
            nameplateLookups = 0
            for i = 1, 60 do tick(0.026) end
            assert(nameplateLookups == 0 and layer.point == previous)

            nativeOptions.InputMonitor_keyboardAnchor:SetValue("bottomright")
            SlashCmdList.INPUTMONITOR("place text")
            cursorX = 960
            cursorLookups = 0
            tick(0.026)
            assert(cursorLookups == 1 and nameplateLookups == 0)
            assert(layer:IsVisible() and layer.point[4] == 480 and layer.point[5] == 250)
            assert(InputMonitorOverlay.point[4] == 498)
            SlashCmdList.INPUTMONITOR("lock")
            assert(not layer:IsVisible() and nameplateLookups == 0)

            scrolling:SetValue(true)
            assert(nameplateLookups == 1 and layer.point[4] == 420 and layer.point[5] == 350)
        """)

    def test_native_rows_are_private_and_defaults_are_limited_to_the_page(self):
        self.lua.execute("""
            Settings.RegisterVerticalLayoutCategory = function() error("shared category") end
            Settings.RegisterVerticalLayoutSubcategory = function() error("shared subcategory") end
            fire("ADDON_LOADED", "InputMonitor")
            local root = nativeOptions.category
            local keyboard = nativeOptions.InputMonitor_keyboardLayout
            local direction = nativeOptions.InputMonitor_direction
            local anchor = nativeOptions.InputMonitor_keyboardAnchor
            assert(root.page.template == "SettingsListTemplate")
            assert(keyboard.category.page ~= root.page and direction.category.page ~= keyboard.category.page)
            assert(anchor.category.page ~= direction.category.page)
            local page = direction.category.page
            page.scripts.OnShow(page)
            assert(page.Header.Title.text == "Scrolling Combat Text" and #page.displayed > 6)
            for _, row in ipairs(page.displayed) do
                assert(not row.setting or row.setting.category == direction.category)
            end
            keyboard:SetValue("fr")
            direction:SetValue("left")
            page.Header.DefaultsButton.scripts.OnClick()
            local dialog = nativeOptions.dialog
            assert(dialog and direction:GetValue() == "left")
            StaticPopupDialogs[dialog.name].OnAccept(nil, dialog.data)
            assert(direction:GetValue() == "up" and keyboard:GetValue() == "fr")
        """)

    def test_country_layouts_styles_and_effects_are_available_and_live(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local layout = nativeOptions.InputMonitor_keyboardLayout
            local style = nativeOptions.InputMonitor_keyboardTheme
            local keyboard = nativeOptions.InputMonitor_keyboardEffect
            local mouse = nativeOptions.InputMonitor_mouseEffect
            local pad = nativeOptions.InputMonitor_controllerEffect
            assert(#layout.options() == 25)
            assert(#style.options() == 10)
            assert(#keyboard.options() >= 20 and #mouse.options() == #keyboard.options()
                and #pad.options() == #keyboard.options())
            local initialFrameCount = #frames
            for _, option in ipairs(layout.options()) do
                layout:SetValue(option[1])
                assert(deviceCell("Esc"))
            end
            assert(#frames < initialFrameCount + 220)
            layout:SetValue("gb")
            press("OnKeyDown", "VK_OEM_7")
            assert(deviceCell("#", true))
            press("OnKeyUp", "VK_OEM_7")
            layout:SetValue("br")
            press("OnKeyDown", "ç")
            assert(deviceCell("Ç", true))
            press("OnKeyUp", "ç")
            layout:SetValue("jp")
            assert(deviceCell("半全") and deviceCell("無変換"))
            layout:SetValue("kr")
            assert(deviceCell("ㅂ") and deviceCell("한자"))
            layout:SetValue("ru")
            local key = deviceCell("Й")
            assert(key)
            press("OnKeyDown", "Q")
            assert(deviceCell("Й", true))
            press("OnKeyUp", "Q")
            tick(0.5)
            local original = key.vertex[1]
            style:SetValue("parchment")
            assert(key.vertex[1] > original)
            local mouseCell = deviceCell("M4")
            keyboard:SetValue("oath")
            mouse:SetValue("surge")
            assert(InputMonitorDB.keyboardEffect == "oath" and InputMonitorDB.mouseEffect == "surge")
            assert(InputMonitorDB.controllerEffect == "classic")
            press("OnKeyDown", "Q")
            fire("GLOBAL_MOUSE_DOWN", "Button4")
            local function shownAtlas(cell, atlas)
                for _, texture in ipairs(frames) do
                    if texture.kind == "Texture" and texture.parent == cell.parent
                        and texture:IsVisible() and texture.atlas == atlas then return texture end
                end
            end
            local keyEffect = shownAtlas(key, "bags-glow-artifact")
            local mouseEffect = shownAtlas(mouseCell, "OBJFX_Glow")
            assert(keyEffect and mouseEffect)
            press("OnKeyUp", "Q")
            tick(1)
            assert(not keyEffect:IsVisible() and mouseEffect:IsVisible())
        """)

    def test_controller_graphics_use_the_selected_shell_and_native_button_art(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local appearance = nativeOptions.InputMonitor_controllerGraphic
            nativeOptions.InputMonitor_controllerEffect:SetValue("oath")
            nativeOptions.InputMonitor_playstationEffect:SetValue("surge")
            assert(#appearance.options() == 4)
            local function visibleTexture(wanted)
                for _, texture in ipairs(frames) do
                    if texture.kind == "Texture" and texture:IsVisible()
                        and (texture.atlas == wanted or texture.texture == wanted) then return true end
                end
            end
            appearance:SetValue("playstation")
            assert(visibleTexture("Interface/AddOns/InputMonitor/Art/PlayStation.tga"))
            assert(visibleTexture("gamepad-actionbar-ps-cross-normal"))
            padState = {name = "Xbox controller", labelStyle = "Letters", buttonCount = 1,
                buttons = {true}, sticks = {}, stickCount = 0, axes = {}, axisCount = 0}
            tick(0.05)
            assert(visibleTexture("gamepad-actionbar-ps-cross-pressed"))
            assert(visibleTexture("OBJFX_Glow") and not visibleTexture("bags-glow-artifact"))
            appearance:SetValue("xbox")
            assert(visibleTexture("Interface/AddOns/InputMonitor/Art/Xbox.tga"))
            assert(visibleTexture("gamepad-actionbar-xbox-a-pressed"))
            assert(not visibleTexture("gamepad-actionbar-ps-cross-pressed"))
            assert(visibleTexture("bags-glow-artifact") and not visibleTexture("OBJFX_Glow"))
        """)

    def test_mouse_skins_match_their_button_layouts_and_keep_all_inputs(self):
        self.lua.execute("""
            InputMonitorDB = {mouseSkin = "unknown"}
            fire("ADDON_LOADED", "InputMonitor")
            local option = nativeOptions.InputMonitor_mouseSkin
            assert(option and #option.options() == 11 and option:GetValue() == "diagram")
            local mouse = InputMonitorMouseOverlay
            local origin = mouse.point
            local leftPositions = {}
            for _, skin in ipairs({"sport", "ergo", "mmo", "trackball", "retro",
                "ember", "jade", "cinder", "glacier", "cloud"}) do
                fire("GLOBAL_MOUSE_DOWN", "LeftButton")
                option:SetValue(skin)
                local left = assert(deviceCell("L", true))
                local point = left.parent.point
                local position = point[4] .. ":" .. point[5]
                assert(not leftPositions[position], "primary button coordinates must follow the skin")
                leftPositions[position] = true
                assert(left.parent.parent.surface.texture:find(skin .. ".tga", 1, true))
                assert(mouse.point == origin and option:GetValue() == skin)
                fire("GLOBAL_MOUSE_UP", "LeftButton")
                fire("GLOBAL_MOUSE_DOWN", "RightButton")
                assert(deviceCell("R", true))
                fire("GLOBAL_MOUSE_UP", "RightButton")
                fire("GLOBAL_MOUSE_DOWN", "MiddleButton")
                assert(deviceCell("M3", true))
                fire("GLOBAL_MOUSE_UP", "MiddleButton")
                for i = 4, 17 do
                    fire("GLOBAL_MOUSE_DOWN", "Button" .. i)
                    assert(deviceCell("M" .. i, true), skin .. " must show mouse button " .. i)
                    fire("GLOBAL_MOUSE_UP", "Button" .. i)
                end
                CameraZoomIn(1)
                assert(deviceCell("Up", true))
                CameraZoomOut(1)
                assert(deviceCell("Down", true))
                tick(1)
            end
            SlashCmdList.INPUTMONITOR("reset")
            assert(option:GetValue() == "diagram")
        """)

    def test_mouse_wheel_observes_normal_camera_bindings_without_replacing_them(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            CameraZoomIn(1)
            assert(zoomCount == 1 and deviceCell("Up", true) and rendered("Mausrad hoch"))
            CameraZoomOut(1)
            assert(zoomCount == 2 and rendered("Mausrad runter"))
            tick(1.1)
            wheelBindings.MOUSEWHEELUP = "ACTIONBUTTON1"
            CameraZoomIn(1)
            assert(zoomCount == 3 and not rendered("Mausrad hoch"))
            wheelBindings.MOUSEWHEELUP = "CAMERAZOOMIN"
            wheelBindings["CTRL-PAGEUP"] = "CAMERAZOOMIN"
            zoomKeys.CAMERAZOOMIN = {"MOUSEWHEELUP", "CTRL-PAGEUP"}
            keyState.PAGEUP = true
            CameraZoomIn(3)
            assert(zoomCount == 4 and rendered("Mausrad hoch"))
            tick(1.1)
            keyState.LCTRL = true
            CameraZoomIn(1)
            assert(zoomCount == 5 and not rendered("Mausrad hoch"))
            keyState.LCTRL, keyState.PAGEUP = false, false
            nativeOptions.InputMonitor_showMouse:SetValue(false)
            CameraZoomIn(1)
            assert(zoomCount == 6 and not rendered("Mausrad hoch"))
            nativeOptions.InputMonitor_showMouse:SetValue(true)
            SlashCmdList.INPUTMONITOR("place mouse")
            local picker = InputMonitorPositionPicker
            picker.scripts.OnMouseWheel(picker, 1)
            assert(rendered("Mausrad hoch"))
        """)

    def test_country_layouts_map_abnt2_iso_greek_punctuation_and_devanagari(self):
        self.lua.execute(r"""
            fire("ADDON_LOADED", "InputMonitor")
            local layout = nativeOptions.InputMonitor_keyboardLayout
            layout:SetValue("br")
            for _, key in ipairs({"OEM_102", [[\]]}) do
                press("OnKeyDown", key)
                assert(deviceCell([[\]], true))
                press("OnKeyUp", key)
                tick(0.3)
            end
            layout:SetValue("gr")
            press("OnKeyDown", "Q")
            assert(deviceCell(";", true) and not deviceCell("΄", true))
            press("OnKeyUp", "Q")
            tick(0.3)
            for _, key in ipairs({";", "SEMICOLON", "OEM_1"}) do
                press("OnKeyDown", key)
                assert(deviceCell("΄", true) and not deviceCell(";", true))
                press("OnKeyUp", key)
                tick(0.3)
            end
            layout:SetValue("in")
            press("OnKeyDown", "Z")
            assert(deviceCell("ॆ", true))
        """)

    def test_unknown_device_effect_uses_classic_fallback(self):
        self.lua.execute("""
            local texture = CreateFrame("Frame")
            addonNamespace.RenderDeviceEffect({effectTexture = texture}, "unknown", 0)
            assert(not texture:IsVisible())
        """)

    def test_special_keys_have_readable_labels_and_stale_control_releases(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            assert(deviceCell("Bksp") and deviceCell("PgU") and deviceCell("Ent"))
            press("OnKeyDown", "RIGHT")
            local right = deviceCell("Right", true)
            local arrow
            for _, widget in ipairs(frames) do
                if widget.parent == right.parent and widget.atlas and widget:IsVisible() then arrow = widget end
            end
            assert(arrow and arrow.atlas == "editmode-up-arrow")
            press("OnKeyUp", "RIGHT")
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            assert(deviceCell("Strg", true))
            keyState.LCTRL = false
            tick(0.5)
            tick(0.3)
            assert(not deviceCell("Strg", true))
        """)

    def test_device_positions_are_independent_and_only_use_point_placement(self):
        self.lua.execute("""
            InputMonitorDB = {devicePosition = {mode = "fixed", point = "TOPLEFT",
                relativePoint = "TOPLEFT", x = 70, y = -100}}
            fire("ADDON_LOADED", "InputMonitor")
            local keyboard = InputMonitorOverlay
            local mouse = InputMonitorMouseOverlay
            local controller = InputMonitorControllerOverlay
            assert(mouse and controller and nativeOptions.InputMonitor_mouseAnchor and nativeOptions.InputMonitor_controllerAnchor)
            local keyPoint, mousePoint, padPoint = keyboard.point, mouse.point, controller.point
            assert(keyPoint[4] < mousePoint[4] and padPoint[5] < keyPoint[5])
            assert(not nativeOptions["MausVerschieben"] and not mouse.scripts.OnDragStart)
            nativeOptions["MausPunkt zum Verschieben wählen"]()
            cursorX, cursorY = 1580, 480
            InputMonitorPositionPicker.scripts.OnMouseDown(InputMonitorPositionPicker, "LeftButton")
            assert(InputMonitorDB.mousePosition.x == 790 and InputMonitorDB.mousePosition.y == 240)
            assert(keyboard.point == keyPoint and controller.point == padPoint)
            nativeOptions["ControllerPunkt zum Verschieben wählen"]()
            cursorX, cursorY = 900, 600
            InputMonitorPositionPicker.scripts.OnMouseDown(InputMonitorPositionPicker, "LeftButton")
            assert(controller.point[4] == 450 and mouse.point[4] == 790 and keyboard.point == keyPoint)
        """)

    def test_english_position_menu_has_only_the_renamed_placement(self):
        self.load_addon("enUS")
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            assert(nativeOptions["KeyboardPick a point to move"])
            assert(not nativeOptions["KeyboardPick a point"] and not nativeOptions["KeyboardMove"])
            SlashCmdList.INPUTMONITOR("reset")
            assert(not InputMonitorPositionPicker:IsVisible())
        """)

    def test_tkl_hides_only_the_numpad_and_preserves_input_text(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local keyboard = InputMonitorOverlay
            local fullWidth = keyboard.width
            local mousePoint = InputMonitorMouseOverlay.point
            local tkl = nativeOptions.InputMonitor_keyboardTKL
            assert(tkl.control == "checkbox")
            tkl:SetValue(true)
            assert(InputMonitorDB.keyboardTKL and keyboard.width < fullWidth and not deviceCell("Num"))
            assert(deviceCell("Right") and deviceCell("PgU") and InputMonitorMouseOverlay.point == mousePoint)
            press("OnKeyDown", "NUMPAD1")
            press("OnKeyUp", "NUMPAD1")
            assert(rendered("NUMPAD1"))
            nativeOptions.InputMonitor_keyboardLayout:SetValue("gb")
            assert(not deviceCell("Num"))
            tkl:SetValue(false)
            assert(deviceCell("Num") and keyboard.width == fullWidth)
        """)

    def test_open_menus_are_above_all_overlays(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local devices = { InputMonitorOverlay, InputMonitorMouseOverlay,
                InputMonitorControllerOverlay, InputMonitorScrollLayer }
            for _, device in ipairs(devices) do assert(device.strata == "TOOLTIP") end
            GameMenuFrame:Show()
            tick(0.01)
            for _, device in ipairs(devices) do assert(device.strata == "MEDIUM") end
            SlashCmdList.INPUTMONITOR("options")
            GameMenuFrame:Hide()
            tick(0.01)
            for _, device in ipairs(devices) do
                assert(device:IsVisible() and device.strata == "MEDIUM")
            end
            SettingsPanel:Close()
            GameMenuFrame:Show()
            tick(0.01)
            for _, device in ipairs(devices) do assert(device.strata == "MEDIUM") end
            GameMenuFrame:Hide()
            tick(0.01)
            for _, device in ipairs(devices) do assert(device.strata == "TOOLTIP") end
        """)

    def test_late_menu_load_changes_layers_without_polling_visibility(self):
        self.lua.execute("""
            local menu = GameMenuFrame
            GameMenuFrame = nil
            fire("ADDON_LOADED", "InputMonitor")
            tick(0.03)
            menu:Show()
            GameMenuFrame = menu
            tick(0.03)
            assert(InputMonitorScrollLayer.strata == "MEDIUM")
            local reads, visible = 0, menu.IsVisible
            menu.IsVisible = function(self)
                reads = reads + 1
                return visible(self)
            end
            for i = 1, 60 do tick(1 / 60) end
            assert(reads == 0)
            menu:Hide()
            assert(InputMonitorScrollLayer.strata == "TOOLTIP")
            menu:Show()
            assert(InputMonitorScrollLayer.strata == "MEDIUM")
        """)

    def test_device_visibility_switches_leave_scrolling_text_and_other_positions_intact(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local padPoint = InputMonitorControllerOverlay.point
            nativeOptions.InputMonitor_showKeyboardDiagram:SetValue(false)
            nativeOptions.InputMonitor_showMouseDiagram:SetValue(false)
            assert(not deviceCell("Ü") and not deviceCell("M4") and deviceCell("LB"))
            press("OnKeyDown", "G")
            press("OnKeyUp", "G")
            fire("GLOBAL_MOUSE_DOWN", "RightButton")
            fire("GLOBAL_MOUSE_UP", "RightButton")
            assert(rendered("G") and rendered("Rechtsklick") and InputMonitorControllerOverlay.point == padPoint)
            nativeOptions.InputMonitor_showControllerDiagram:SetValue(false)
            assert(not deviceCell("LB"))
        """)

    def test_combat_cancels_placement_even_before_next_click(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local picker = InputMonitorPositionPicker
            local old = InputMonitorDB.mousePosition.x
            for _, eventFirst in ipairs({true, false}) do
                combat = false
                SlashCmdList.INPUTMONITOR("place mouse")
                combat = true
                if eventFirst then
                    fire("PLAYER_REGEN_DISABLED")
                    assert(not picker:IsVisible())
                end
                picker.scripts.OnMouseDown(picker, "LeftButton")
                assert(not picker:IsVisible() and InputMonitorDB.mousePosition.x == old)
                assert(InputMonitorMouseOverlay.point[4] == old)
            end
        """)

    def test_lost_gamepad_does_not_release_chords_or_repeat_buttons(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            local pad = {name="Xbox", buttonCount=1, buttons={true}}
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            padState = pad
            tick(0.03)
            padID = 0
            tick(0.03)
            checkCaptions(0)
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            padID = 1
            tick(0.03)
            padState = nil
            tick(0.03)
            checkCaptions(0)
            padState = pad
            tick(0.03)
            pad.buttons[1] = false
            tick(0.03)
            checkCaptions(1)
            assert(rendered("A"))
        """)

    def test_chat_focus_clears_keys_and_mixed_chords_before_sampling(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            press("OnKeyDown", "G")
            tick(0.31)
            assert(rendered("G"))
            chatFocused = true
            tick(0.001)
            assert(not rendered("G") and not deviceCell("G", true))
            chatFocused = false
            press("OnKeyUp", "G")
            press("OnKeyDown", "H")
            fire("GLOBAL_MOUSE_DOWN", "RightButton")
            chatFocused = true
            fire("GLOBAL_MOUSE_UP", "RightButton")
            press("OnKeyUp", "H")
            checkCaptions(0)
            chatFocused = false
            press("OnKeyDown", "J")
            chatFocused = true
            press("OnKeyUp", "J")
            checkCaptions(0)
            assert(not deviceCell("J", true))
        """)

    def test_position_defaults_use_real_mouse_and_keyboard_sizes(self):
        self.lua.execute("""
            InputMonitorDB = {showKeyboard=false, mouseSkin="sport"}
            fire("ADDON_LOADED", "InputMonitor")
            local mouse, pad = InputMonitorMouseOverlay, InputMonitorControllerOverlay
            assert(mouse.point[5] - mouse.height > pad.point[5])
            nativeOptions.InputMonitor_showKeyboard:SetValue(true)
            nativeOptions.InputMonitor_keyboardTKL:SetValue(true)
            local category = nativeOptions.InputMonitor_mouseAnchor.category
            Settings.OpenToCategory(category:GetID())
            category.page.Header.DefaultsButton.scripts.OnClick()
            local dialog = nativeOptions.dialog
            StaticPopupDialogs[dialog.name].OnAccept(nil, dialog.data)
            local keyboard = InputMonitorOverlay
            assert(keyboard.point[4] + keyboard.width + 7 == mouse.point[4])
            assert(mouse.point[5] - mouse.height > pad.point[5])
            assert(mouse.point[4] + mouse.width == -keyboard.point[4])
        """)

    def test_controller_style_refreshes_held_preview_and_chord(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            padState = {name="Xbox",buttonCount=1,buttons={true}}
            tick(0.03)
            tick(0.31)
            assert(rendered("A"))
            nativeOptions.InputMonitor_controllerStyle:SetValue("playstation")
            assert(rendered("✕") and not rendered("A"))
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 1)
            fire("MODIFIER_STATE_CHANGED", "LCTRL", 0)
            assert(rendered("STRG + ✕"))
            checkCaptions(1)
        """)

    def test_controller_style_refreshes_immediate_label_before_hold_delay(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            padState = {name="Xbox",buttonCount=1,buttons={true}}
            tick(0.03)
            assert(rendered("A"))
            nativeOptions.InputMonitor_controllerGraphic:SetValue("playstation")
            assert(rendered("✕") and not rendered("A"))
            checkCaptions(1)
            tick(0.35)
            assert(rendered("✕"))
            checkCaptions(1)
        """)

    def test_keyboard_layout_change_updates_held_punctuation(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            press("OnKeyDown", "LEFTBRACKET")
            tick(0.4)
            assert(rendered("Ü"))
            nativeOptions.InputMonitor_keyboardLayout:SetValue("us")
            assert(rendered("[") and deviceCell("[", true))
            press("OnKeyUp", "LEFTBRACKET")
            assert(rendered("[") and not rendered("Ü"))
        """)

    def test_same_stick_direction_from_buttons_and_axis_is_one_press(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            C_GamePad.ButtonIndexToBinding = function() return "PADLSTICKRIGHT" end
            padState = {name="Xbox",buttonCount=1,buttons={true},stickCount=1,sticks={{x=0.6}}}
            tick(0.03)
            padState.sticks[1].x = 0.1
            tick(0.03)
            checkCaptions(1)
            assert(rendered("Stick L · Nach rechts"))
            padState.buttons[1] = false
            tick(1.1)
            padState.buttons[1] = true
            tick(0.03)
            assert(rendered("Stick L · Nach rechts"))
        """)

    def test_disabling_combinations_preserves_unreported_keys(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            press("OnKeyDown", "G")
            press("OnKeyDown", "H")
            nativeOptions.InputMonitor_combinations:SetValue(false)
            press("OnKeyUp", "G")
            press("OnKeyUp", "H")
            assert(rendered("G") and rendered("H"))
            checkCaptions(2)
        """)

    def test_fixed_and_unit_anchors_leave_room_for_caption_travel(self):
        self.lua.execute("""
            InputMonitorDB = {scrollPosition={mode="fixed", point="CENTER",
                relativePoint="BOTTOMLEFT", x=1, y=1079}}
            fire("ADDON_LOADED", "InputMonitor")
            local layer = InputMonitorScrollLayer
            local function check(direction)
                nativeOptions.InputMonitor_direction:SetValue(direction)
                press("OnKeyDown", "G")
                press("OnKeyUp", "G")
                tick(0.9)
                local text = rendered("G")
                local x, y = layer.point[4] + text.point[4], layer.point[5] + text.point[5]
                assert(x >= 12 and x <= 1908 and y >= 12 and y <= 1068)
                tick(0.2)
            end
            check("up")
            check("left")
            setPlate("target", 3838, 2, 1)
            nativeOptions.InputMonitor_scrollAnchor:SetValue("target")
            check("down")
            check("right")
            assert(InputMonitorDB.scrollPosition.x == 1 and InputMonitorDB.scrollPosition.y == 1079)
        """)

    def test_reset_restores_profile_visibility_without_cancelling_manual_pause(self):
        self.lua.execute("""
            InputMonitorDB={hidden=true}
            fire("ADDON_LOADED", "InputMonitor")
            SlashCmdList.INPUTMONITOR("reset")
            assert(InputMonitorOverlay:IsVisible() and not InputMonitorDB.hidden)
            SlashCmdList.INPUTMONITOR("hide")
            SlashCmdList.INPUTMONITOR("reset")
            assert(not InputMonitorOverlay:IsVisible())
            SlashCmdList.INPUTMONITOR("show")
            assert(InputMonitorOverlay:IsVisible() and not InputMonitorDB.hidden)
        """)

    def test_german_punctuation_names_use_layout_legends(self):
        self.lua.execute("""
            fire("ADDON_LOADED", "InputMonitor")
            for key, label in pairs({LEFTBRACKET="Ü", SEMICOLON="Ö", APOSTROPHE="Ä",
                                     GRAVE="^", EQUALS="´", BACKSLASH="#"}) do
                press("OnKeyDown", key)
                assert(deviceCell(label, true), key)
                press("OnKeyUp", key)
                assert(rendered(label), key)
                tick(1.1)
            end
            fire("MODIFIER_STATE_CHANGED", "RALT", 1)
            assert(deviceCell("AltGr", true))
            press("OnKeyDown", "LEFTBRACKET")
            press("OnKeyUp", "LEFTBRACKET")
            assert(rendered("AltGr + Ü"))
        """)

    def test_unused_device_sources_stop_listening_independently(self):
        self.lua.execute("""
            local polls = 0
            C_GamePad.GetDeviceMappedState = function() polls = polls + 1 end
            fire("ADDON_LOADED", "InputMonitor")
            chooseOutputs("devices")
            nativeOptions.InputMonitor_showControllerDiagram:SetValue(false)
            tick(0.1)
            assert(polls == 0)
            nativeOptions.InputMonitor_showKeyboardDiagram:SetValue(false)
            nativeOptions.InputMonitor_showMouseDiagram:SetValue(false)
            assert(not InputMonitorOverlay:IsVisible())
            nativeOptions.InputMonitor_showScrollingText:SetValue(true)
            tick(0.1)
            assert(polls == 1)
            press("OnKeyDown", "H")
            press("OnKeyUp", "H")
            assert(rendered("H"))
        """)


if __name__ == "__main__":
    unittest.main()
