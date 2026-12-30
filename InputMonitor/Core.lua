local addonName, addon = ...
local L = addon.L
local SAMPLE_INTERVAL = 0.025
local STICK_ENGAGE_THRESHOLD = 0.25
local STICK_RELEASE_THRESHOLD = 0.20
local MAX_SCROLL_TEXTS = 36
local DEFAULT_TRANSPARENCY = 30
local DEFAULT_SCROLL_TEXT_COLOR = "FFFFFFFF"
local DEFAULT_SCROLL_BACKGROUND_COLOR = "FF090E16"
local DEFAULT_DIRECTION = "up"
local DEFAULT_FADE = 1
local MIN_FADE, MAX_FADE = 0.3, 3
local HOLD_DELAY = 0.3

local modifiers = {
    LSHIFT = true, RSHIFT = true, SHIFT = true,
    LCTRL = true, RCTRL = true, CTRL = true,
    LALT = true, RALT = true, ALT = true,
    LMETA = true, RMETA = true, META = true,
}
local modifierReaders = {
    LSHIFT = IsLeftShiftKeyDown, RSHIFT = IsRightShiftKeyDown, SHIFT = IsShiftKeyDown,
    LCTRL = IsLeftControlKeyDown, RCTRL = IsRightControlKeyDown, CTRL = IsControlKeyDown,
    LALT = IsLeftAltKeyDown, RALT = IsRightAltKeyDown, ALT = IsAltKeyDown,
    LMETA = IsLeftMetaKeyDown, RMETA = IsRightMetaKeyDown, META = IsMetaKeyDown,
}
local cursorAliases = {
    fest = "fixed", untenrechts = "bottomright", untenlinks = "bottomleft",
    obenrechts = "topright", obenlinks = "topleft",
}
local directionOrder = { "up", "down", "left", "right" }
local directions = {
    up = { label = L.up, x = 0, y = 1 },
    down = { label = L.down, x = 0, y = -1 },
    left = { label = L.left, x = -1, y = 0 },
    right = { label = L.right, x = 1, y = 0 },
}
local layoutOrder = { "auto", "us", "fr", "de", "es" }
local layouts = { auto = { label = L.auto }, us = { label = "US · QWERTY" }, fr = { label = "FR · AZERTY" },
    de = { label = "DE · QWERTZ" }, es = { label = "ES · QWERTY" } }
for _, id in ipairs(addon.CountryKeyboardOrder) do
    layouts[id] = addon.CountryKeyboards[id]
    layoutOrder[#layoutOrder + 1] = id
end
local styleOrder = { "auto", "xbox", "playstation" }
local styles = { auto = { label = L.auto }, xbox = { label = "Xbox" }, playstation = { label = "PlayStation" } }
local graphicOrder = { "auto", "xbox", "playstation", "diagram" }
local graphics = { auto = { label = L.auto }, xbox = styles.xbox, playstation = styles.playstation,
    diagram = { label = L.controllerDiagram } }
local effectOptions = { keyboard = "keyboardEffect", mouse = "mouseEffect" }
local padEffectOptions = { xbox = "controllerEffect", playstation = "playstationEffect" }
local defaultDeviceColors = {
    keyboard = { 1, 0.88, 0.52 },
    mouse = { 0.55, 0.85, 1 },
    controller = { 0.73, 1, 0.70 },
}

local keyboard, mouse, controller, padSample = {}, {}, {}, {}
local trackedInputs = { keyboard = keyboard, mouse = mouse, controller = controller }
local deviceOptions = { keyboard = "showKeyboard", mouse = "showMouse", controller = "showController" }
local diagramOptions = { keyboard = "showKeyboardDiagram", mouse = "showMouseDiagram", controller = "showControllerDiagram" }
local filterOptions = { keyboard = "keyboardFilter", mouse = "mouseFilter", controller = "controllerFilter" }
local anchorOptions = { keyboard = "keyboardAnchor", mouse = "mouseAnchor", controller = "controllerAnchor", text = "scrollAnchor" }
local captions, heldInputs, filterCategory
local profiles, profileCategory, visibility, visibilityCategory, diagnostics, sessions
local activeTexts, freeTexts = {}, {}
local db, overlay, scrollLayer, category, board, positions
local displayFrames = {}
local settings = {}
local optionPages = {}
local scrollLayout, updateOverlayLayout
local deviceColors = {}
local previews = {}
local detectedStyle, lastPadID, lastPadName, lastPadLabels = "xbox"
local scrollFontColor, scrollBackgroundColor
local inputFrame = CreateFrame("Frame")
inputFrame:RegisterEvent("ADDON_LOADED")

-- A manual pause belongs to the account, independent of the loaded profile.
function addon.IsHidden(db)
    return db.hidden or db.profileStore.paused
end

local function usesDevice(device)
    return not addon.IsHidden(db) and db[deviceOptions[device]]
        and (diagnostics.open or sessions:Listening() or (db.showScrollingText and db[filterOptions[device]] ~= "none")
            or (db.showDeviceOverlay and db[diagramOptions[device]]))
end

local function hasOutput()
    return usesDevice("keyboard") or usesDevice("mouse") or usesDevice("controller")
end

local function updateInputListeners()
    local mouseListener = usesDevice("mouse") and inputFrame.RegisterEvent or inputFrame.UnregisterEvent
    mouseListener(inputFrame, "GLOBAL_MOUSE_DOWN")
    mouseListener(inputFrame, "GLOBAL_MOUSE_UP")
    local keyboardEnabled = usesDevice("keyboard")
    if keyboardEnabled then
        inputFrame:RegisterEvent("MODIFIER_STATE_CHANGED")
    else
        inputFrame:UnregisterEvent("MODIFIER_STATE_CHANGED")
    end
    if InCombatLockdown() then
        inputFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
        inputFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
        if keyboardEnabled then inputFrame:SetPropagateKeyboardInput(true) end
        inputFrame:EnableKeyboard(keyboardEnabled)
    end
end

local function normalizeColor(value, default)
    if type(value) == "string" and #value == 8 and value:match("^%x+$") then return value:upper() end
    return default
end

local function applyScrollStyle(entry)
    addon.ApplyFont(entry.font, db.scrollFontSize, db.scrollFont, db.scrollOutline)
    if scrollFontColor then
        entry.font:SetTextColor(scrollFontColor:GetRGB())
    else
        entry.font:SetTextColor(unpack(deviceColors[entry.device]))
    end
    local r, g, b = scrollBackgroundColor:GetRGB()
    entry.backdrop:SetColorTexture(r, g, b, 1 - db.scrollBackgroundTransparency / 100)
end

local function refreshScrollStyle()
    for kind, original in pairs(defaultDeviceColors) do
        local hex = db[kind.."TextColor"]
        deviceColors[kind] = hex == addon.DefaultTextColors[kind] and original or {CreateColorFromHexString(hex):GetRGB()}
    end
    scrollFontColor = db.useCustomScrollColor and CreateColorFromHexString(db.scrollTextColor) or nil
    scrollBackgroundColor = CreateColorFromHexString(db.scrollBackgroundColor)
    for _, entry in ipairs(activeTexts) do applyScrollStyle(entry) end
    for _, entry in ipairs(previews) do applyScrollStyle(entry) end
end

local function recycleText(entry)
    scrollLayout:Remove(entry)
    if entry.held then
        for i, preview in ipairs(previews) do
            if preview == entry then
                table.remove(previews, i)
                break
            end
        end
    end
    entry.font:Hide()
    entry.font:SetText("")
    entry.backdrop:Hide()
    entry.label, entry.stamp, entry.count = nil, nil, nil
    entry.identity, entry.sources, entry.pendingHold = nil, nil, nil
    freeTexts[#freeTexts + 1] = entry
    if #previews == 0 and #activeTexts == 0 then scrollLayout:ResetBounds() end
    if db.historyMode then scrollLayout.dirty = true end
end

local function releaseText(index)
    recycleText(table.remove(activeTexts, index))
end

local function acquireText(device, label, held)
    local entry = table.remove(freeTexts)
    if not entry then
        local font = scrollLayer:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        local backdrop = scrollLayer:CreateTexture(nil, "BACKGROUND")
        backdrop:SetPoint("TOPLEFT", font, "TOPLEFT", -7, 3)
        backdrop:SetPoint("BOTTOMRIGHT", font, "BOTTOMRIGHT", 7, -3)
        entry = { font = font, backdrop = backdrop }
    end
    entry.device, entry.held = device, held
    entry.font:SetText(label)
    applyScrollStyle(entry)
    entry.font:Show()
    entry.backdrop:Show()
    if held then
        scrollLayout:Add(entry, true)
        previews[#previews + 1] = entry
    end
    return entry
end

local function caption(entry)
    local stamp = db.historyMode and not scrollLayout.bar and db.historyTime and entry.stamp.."  " or ""
    return stamp .. entry.label .. (entry.count > 1 and " × " .. entry.count or "")
end

local function updateScroll(now, focused, reassign)
    scrollLayout.dirty = false
    scrollLayout:BeginFrame()
    for _, entry in ipairs(previews) do
        if reassign then scrollLayout:Add(entry, true) end
        scrollLayout:Place(entry, 0, now - entry.started - HOLD_DELAY)
    end
    for i = #activeTexts, 1, -1 do
        local entry = activeTexts[i]
        if reassign then
            entry.font:SetText(caption(entry))
            scrollLayout:Add(entry, false)
        end
        local progress = db.historyMode and 0 or (now - entry.started) / entry.duration
        if progress >= 1 or (focused and entry.device == "keyboard") then
            releaseText(i)
        else
            scrollLayout:Place(entry, progress)
        end
    end
    if scrollLayout.changed then positions:Layout() end
end

local function scrollText(device, label, identity, sources, pendingHold)
    if not scrollLayer:IsVisible() then return end
    local now = GetTime()
    local duplicate = scrollLayout:Duplicate(activeTexts,identity)
    if duplicate then releaseText(duplicate) end
    local prior = activeTexts[#activeTexts]
    local entry
    if db.mergeRepeats and prior and prior.identity == identity
        and now - prior.started <= 0.65 then
        entry = prior
        scrollLayout:Remove(entry)
        entry.count = entry.count + 1
        if pendingHold then pendingHold.merged = true end
    else
        local limit = db.historyMode and addon.HistoryLimit(db) or MAX_SCROLL_TEXTS
        if #activeTexts >= limit then releaseText(1) end
        entry = acquireText(device, label)
        entry.count = 1
        activeTexts[#activeTexts + 1] = entry
    end
    entry.identity, entry.label = identity, label
    entry.stamp = db.historyMode and not scrollLayout.bar and date("%H:%M:%S") or ""
    entry.font:SetText(caption(entry))
    scrollLayout:Add(entry, false)
    entry.started, entry.duration = now, db.fadeDuration
    entry.sources, entry.pendingHold = sources, pendingHold
    updateScroll(entry.started)
end

local function clearInputs(inputs)
    for id in pairs(inputs) do
        inputs[id] = nil
    end
end

local function clearUnusedInputs()
    for device, inputs in pairs(trackedInputs) do
        if not usesDevice(device) then
            clearInputs(inputs)
            if device == "controller" and sessions.connected then sessions:Forget(device) end
            visibility:Forget(device)
            board:Clear(device)
        end
    end
end

local function clearHeldInputs(device)
    captions:Clear(device)
end

local function removeDeviceTexts(device)
    for i = #activeTexts, 1, -1 do
        local entry = activeTexts[i]
        if entry.device == device or (entry.sources and entry.sources[device]) then releaseText(i) end
    end
end

-- A release or mouse click can arrive before the next polling interval.
local wasFocused = false
local function checkKeyboardFocus()
    local focus = GetCurrentKeyBoardFocus()
    local focused = focus ~= nil
    if diagnostics.open then diagnostics:Focus(focused) end
    if sessions:Listening() then sessions:Focus(focused) end
    local private = focused and db.chatRule == "hide"
    addon.SetPrivateFocus(private,focus)
    if private and positions:IsEditing() then positions:StopEditing() end
    if focused ~= wasFocused and visibility:Update(GetTime(),focused) then updateOverlayLayout() end
    if focused and not wasFocused then
        clearInputs(keyboard)
        board:Clear("keyboard")
        if scrollLayout.bar then
            clearHeldInputs()
            for i = #activeTexts, 1, -1 do releaseText(i) end
        else
            clearHeldInputs("keyboard")
            removeDeviceTexts("keyboard")
        end
    end
    wasFocused = focused
    return focused
end
addon.CheckFocus=checkKeyboardFocus

local function checkVisibility(now, focused, pressed)
    if visibility:Update(now, focused, pressed) then updateOverlayLayout() end
end

local function releaseInput(device, id)
    if sessions:Listening() then sessions:Release(device, id) end
    if diagnostics.open then
        local input = heldInputs[device][id]
        local suppressed = input and not input.combined and not captions:AllowSingle(input)
        diagnostics:Release(device, id, suppressed and "mode" or nil)
    end
    visibility:Released(device)
    if visibility.dynamic then checkVisibility(GetTime(), wasFocused) end
    board:Release(device, id)
    captions:Release(device, id)
end

local function updateHeld(now, focused)
    if db.historyMode then return end
    for device, inputs in pairs(heldInputs) do
        if not focused or device ~= "keyboard" then
            for _, input in pairs(inputs) do
                if not input.combined and not input.merged and not input.preview
                    and now - input.started >= HOLD_DELAY and captions:AllowSingle(input) then
                    for i = #activeTexts, 1, -1 do
                        if activeTexts[i].pendingHold == input then
                            releaseText(i)
                            break
                        end
                    end
                    input.preview = acquireText(device, input.singleLabel, true)
                    input.preview.started = input.started
                end
            end
        end
    end
end

local function displayInput(device, id, label, momentary)
    if not overlay:IsVisible() then return end
    if sessions:Listening() then sessions:Press(device, id, momentary) end
    if visibility.dynamic then checkVisibility(GetTime(), wasFocused, device) end
    local reason
    if not visibility.allowed then
        reason = "hidden"
    else
        if db.showDeviceOverlay and db[diagramOptions[device]] then board:Press(device, id, momentary) end
        if scrollLayout.bar and wasFocused then reason = "hidden"
        elseif db.showScrollingText then reason = captions:Press(device, id, label, momentary)
        else reason = "textOff" end
    end
    if diagnostics.open then diagnostics:Press(device, id, reason, momentary) end
end

local function controllerAppearance()
    local style = db.controllerStyle == "auto" and detectedStyle or db.controllerStyle
    if db.controllerGraphic == "xbox" or db.controllerGraphic == "playstation" then style = db.controllerGraphic end
    return style, db.controllerGraphic ~= "diagram"
end

local function refreshHeldLabels(device)
    local changed = false
    for _, input in pairs(heldInputs[device]) do
        local previous = input.singleLabel
        captions:RefreshLabel(input)
        local label = input.singleLabel
        if label ~= previous then
            local entry = input.preview
            if not entry and input.shownOnPress then
                for _, text in ipairs(activeTexts) do
                    if text.pendingHold == input then entry = text; break end
                end
            end
            if entry then
                -- Re-measure the legend without restarting the hold or fade.
                scrollLayout:Remove(entry)
                if entry.held then entry.font:SetText(label)
                else
                    entry.label = label
                    entry.font:SetText(caption(entry))
                end
                scrollLayout:Add(entry, entry.held)
                changed = true
            end
        end
    end
    if changed then updateScroll(GetTime()) end
end

local function applyControllerStyle()
    local style, graphic = controllerAppearance()
    if style == board.controllerStyle and graphic == board.controllerGraphic then return end
    board.controllerStyle, board.controllerGraphic = style, graphic
    board:Select("controller", style, graphic)
    board:SetEffect("controller", db[padEffectOptions[style]])
    for id in pairs(controller) do board:Press("controller", id) end
    refreshHeldLabels("controller")
end

local function setControllerStyle(style)
    db.controllerStyle = style
    applyControllerStyle()
end

local function setKeyboardLayout(layout)
    db.keyboardLayout = layout
    board:Select("keyboard", layout == "auto" and addon.DefaultKeyboard or layout)
    for id in pairs(keyboard) do board:Press("keyboard", id) end
    refreshHeldLabels("keyboard")
    updateOverlayLayout()
end

local stickLabels = {}
for _, side in ipairs({"L", "R"}) do
    for name, label in pairs({Up = L.up, Down = L.down, Left = L.left, Right = L.right}) do
        stickLabels[side .. "Stick" .. name] = "Stick " .. side .. " · " .. label
    end
end

local function sampleStickAxis(side, value, positive, negative, positiveLabel, negativeLabel)
    local id = side .. (value > 0 and positive or negative)
    local threshold = controller[id] and STICK_RELEASE_THRESHOLD or STICK_ENGAGE_THRESHOLD
    if math.abs(value) >= threshold then
        padSample[id] = stickLabels[id] or "Stick " .. side .. " · " .. (value > 0 and positiveLabel or negativeLabel)
    end
end

local function clearController()
    clearInputs(controller)
    sessions:Forget("controller")
    visibility:Forget("controller")
    if diagnostics.open then diagnostics:Forget("controller") end
    board:Clear("controller")
    clearHeldInputs("controller")
    lastPadID, lastPadName, lastPadLabels = nil, nil, nil
end

local function sampleController()
    clearInputs(padSample)
    local padID = C_GamePad and C_GamePad.GetActiveDeviceID and C_GamePad.GetActiveDeviceID()
    local pad = type(padID) == "number" and padID > 0 and C_GamePad.GetDeviceMappedState
        and C_GamePad.GetDeviceMappedState(padID)
    visibility:Connected(pad)
    if pad then
        if padID ~= lastPadID or pad.name ~= lastPadName or pad.labelStyle ~= lastPadLabels then
            clearController()
            lastPadID, lastPadName, lastPadLabels = padID, pad.name, pad.labelStyle
            local name = (pad.name or ""):lower()
            local playstation = pad.labelStyle == "Shapes" or name:find("dualshock", 1, true)
                or name:find("dualsense", 1, true) or name:find("playstation", 1, true)
            detectedStyle = playstation and "playstation" or "xbox"
            applyControllerStyle()
        end
        sessions:Connect()
        if diagnostics.open then diagnostics:ReadPad(padID, pad) end
        for i = 1, pad.buttons and (pad.buttonCount or 0) or 0 do
            if pad.buttons[i] then
                local binding = C_GamePad.ButtonIndexToBinding and C_GamePad.ButtonIndexToBinding(i - 1)
                local id = addon.GamepadBinding(binding) or "PADBUTTON" .. i
                padSample[id] = stickLabels[id] or binding or L.button .. " " .. i
            end
        end
        local left, right
        for i = 1, pad.sticks and (pad.stickCount or 0) or 0 do
            local stick = pad.sticks[i]
            if stick then
                local name = C_GamePad.StickIndexToConfigName and C_GamePad.StickIndexToConfigName(i - 1)
                local side = name == "Movement" and "L" or name == "Camera" and "R" or tostring(i)
                if side == "L" then left = stick elseif side == "R" then right = stick end
                sampleStickAxis(side, stick.x or 0, "StickRight", "StickLeft", L.right, L.left)
                sampleStickAxis(side, stick.y or 0, "StickUp", "StickDown", L.up, L.down)
            end
        end
        if db.analogMotion and db.showDeviceOverlay and db.showControllerDiagram and visibility.allowed then
            board:Stick("L", left and left.x, left and left.y)
            board:Stick("R", right and right.x, right and right.y)
            local lt, rt
            if pad.axes and C_GamePad.AxisIndexToConfigName then
                for i = 1, pad.axisCount or 0 do
                    local axis = C_GamePad.AxisIndexToConfigName(i - 1)
                    if axis == "LTrigger" or axis == "LeftTrigger" then lt = pad.axes[i] end
                    if axis == "RTrigger" or axis == "RightTrigger" then rt = pad.axes[i] end
                end
            end
            board:Trigger("L", lt)
            board:Trigger("R", rt)
        end
    else
        -- Losing a device cancels its pending inputs without emitting releases.
        if lastPadID then clearController() end
        return
    end

    -- A button swap between two samples is not a simultaneous press.
    for id in pairs(controller) do
        if not padSample[id] then
            controller[id] = nil
            releaseInput("controller", id)
        end
    end
    for id, label in pairs(padSample) do
        if not controller[id] then
            controller[id] = label
            displayInput("controller", id, label)
        end
    end
end

local function readKeyDown(key)
    local readModifier = modifierReaders[key]
    if readModifier then return readModifier() end
    if IsKeyDown then return IsKeyDown(key, true) end
end

local function pressKey(key)
    -- Some clients report localized keys via events but cannot poll them.
    keyboard[key] = readKeyDown(key) and "poll" or "event"
    displayInput("keyboard", key, key)
end

local function sampleInput(now, focused)
    if not focused then
        for key, source in pairs(keyboard) do
            -- A menu may take keyboard focus before delivering the release.
            if source == "poll" and not readKeyDown(key) then
                keyboard[key] = nil
                releaseInput("keyboard", key)
            end
        end
    end
    for button in pairs(mouse) do
        if not IsMouseButtonDown(button) then
            mouse[button] = nil
            releaseInput("mouse", button)
        end
    end
    if usesDevice("controller") then sampleController() end
    board:Update(now)
end

local function displayWheel(delta)
    if not usesDevice("mouse") or delta == 0 then return end
    local id = delta > 0 and "WHEELUP" or "WHEELDOWN"
    local label = delta > 0 and L.wheelUp or L.wheelDown
    checkKeyboardFocus()
    displayInput("mouse", id, label, true)
end

local function onCameraZoom(action, steps)
    if type(steps) ~= "number" or steps <= 0 or not usesDevice("mouse") then return end
    local prefix = (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "")
        .. (IsShiftKeyDown() and "SHIFT-" or "") .. (IsMetaKeyDown and IsMetaKeyDown() and "META-" or "")
    local function matchesAction(key)
        local binding = GetBindingAction(prefix .. key, true)
        if prefix ~= "" and binding == "" then binding = GetBindingAction(key, true) end
        return binding == action
    end
    local up, down = matchesAction("MOUSEWHEELUP"), matchesAction("MOUSEWHEELDOWN")
    if up == down then return end
    for _, binding in ipairs({ GetBindingKey(action) }) do
        local key = binding:match("^.+%-(.+)$") or binding
        if key ~= "MOUSEWHEELUP" and key ~= "MOUSEWHEELDOWN"
            and (keyboard[key] or readKeyDown(key)) and matchesAction(key) then return end
    end
    displayWheel(up and 1 or -1)
end

local function observeCameraWheel()
    -- The world has no global wheel event. Observe the stock zoom bindings
    -- after they run, leaving the bindings and the camera itself untouched.
    hooksecurefunc("CameraZoomIn", function(steps) onCameraZoom("CAMERAZOOMIN", steps) end)
    hooksecurefunc("CameraZoomOut", function(steps) onCameraZoom("CAMERAZOOMOUT", steps) end)
end

local function refreshBackground()
    positions:SetDeviceTransparency(db.transparency)
    board:SetTransparency(db.transparency)
end

updateOverlayLayout = function()
    overlay:SetShown(hasOutput() or positions:IsEditing())
    if not visibility.allowed then
        clearHeldInputs()
        for i = #activeTexts, 1, -1 do releaseText(i) end
    end
    for device, key in pairs(deviceOptions) do
        local frame = displayFrames[device]
        local editing = positions:IsEditing(device)
        local visible = editing or (visibility.allowed and visibility.visible[device]
            and db.showDeviceOverlay and db[key] and db[diagramOptions[device]])
        if not visibility.allowed then board:Clear(device) end
        frame:SetSize(board:GetSize(device))
        board:SetVisible(device, visible)
        -- The keyboard frame drives input updates even while its diagram is hidden.
        local rendered = not addon.IsHidden(db) and visible
        if device ~= "keyboard" then frame:SetShown(rendered) end
        positions:SetVisible(device, rendered)
    end
    local editingText = positions:IsEditing("text")
    local textVisible = not addon.IsHidden(db) and (db.showScrollingText and visibility.allowed or editingText)
    scrollLayer:SetShown(textVisible)
    positions:SetVisible("text", textVisible)
    positions:Layout()
end

local function setTenkeyless(enabled)
    db.keyboardTKL = enabled
    board:SetTenkeyless(enabled)
    updateOverlayLayout()
end

local function syncDeviceLights(device, enabled)
    if enabled then
        for id in pairs(trackedInputs[device]) do board:Press(device, id) end
    else
        board:Clear(device)
    end
end

local function setMouseSkin(id)
    db.mouseSkin = id
    board:Select("mouse", id)
    syncDeviceLights("mouse", db.showMouse and db.showDeviceOverlay and db.showMouseDiagram)
    updateOverlayLayout()
end

local function setDiagramEnabled(device, enabled)
    db[diagramOptions[device]] = enabled
    updateInputListeners()
    clearUnusedInputs()
    syncDeviceLights(device, enabled and db.showDeviceOverlay)
    updateOverlayLayout()
end

local function setDeviceOverlay(enabled)
    db.showDeviceOverlay = enabled
    updateInputListeners()
    clearUnusedInputs()
    for device, key in pairs(diagramOptions) do
        syncDeviceLights(device, enabled and db[key])
    end
    updateOverlayLayout()
end

local function setScrollingText(enabled)
    db.showScrollingText = enabled
    updateInputListeners()
    if not enabled then
        clearHeldInputs()
        clearUnusedInputs()
        for i = #activeTexts, 1, -1 do releaseText(i) end
    end
    updateOverlayLayout()
end

local function setDeviceEnabled(device, enabled)
    db[deviceOptions[device]] = enabled
    if enabled then
        sessions:Sync()
        if sessions.training then sessions.training:ClearAttempt() end
    else
        sessions:Forget(device)
        clearHeldInputs(device)
        visibility:Forget(device)
        if diagnostics.open then diagnostics:Forget(device) end
        clearInputs(trackedInputs[device])
        board:Clear(device)
        removeDeviceTexts(device)
    end
    if device ~= "controller" then updateInputListeners() end
    updateOverlayLayout()
end

local function setCombinations(enabled)
    if db.combinations == enabled then return end
    db.combinations = enabled
    captions:CancelChords()
    if not enabled then
        if db.captionMode ~= "all" then settings.captionMode:SetValue("all") end
        for i = #activeTexts, 1, -1 do
            if activeTexts[i].sources then releaseText(i) end
        end
        if scrollLayout.changed then positions:Layout() end
    end
end

local function refreshEnabled()
    if addon.IsHidden(db) then
        profiles:Close()
        sessions:PauseTools()
        diagnostics:Close()
        positions:StopEditing()
        addon.CloseDisplayTools()
    end
    updateInputListeners()
    updateOverlayLayout()
end

local function setEnabled(enabled)
    if enabled then
        db.hidden,db.profileStore.paused=false,nil
    else
        db.profileStore.paused=true
    end
    refreshEnabled()
end

local function createDisplayFrame(name, level)
    local frame = CreateFrame("Frame", name, UIParent)
    frame:SetFrameStrata("TOOLTIP")
    frame:SetFrameLevel(level)
    return frame
end

local function clearLiveInputs()
    positions:StopEditing()
    for device, inputs in pairs(trackedInputs) do
        clearInputs(inputs)
        sessions:Forget(device)
        visibility:Forget(device)
        board:Clear(device)
    end
    lastPadID, lastPadName, lastPadLabels = nil, nil, nil
    clearHeldInputs()
    for i = #activeTexts, 1, -1 do releaseText(i) end
end

local function createOverlay()
    overlay = createDisplayFrame("InputMonitorOverlay", 10000)
    displayFrames.keyboard = overlay
    displayFrames.mouse = createDisplayFrame("InputMonitorMouseOverlay", 10001)
    displayFrames.controller = createDisplayFrame("InputMonitorControllerOverlay", 10002)
    local keyboardLayout = db.keyboardLayout == "auto" and addon.DefaultKeyboard or db.keyboardLayout
    local controllerStyle, controllerGraphic = controllerAppearance()
    board = addon.CreateDeviceBoard(displayFrames, keyboardLayout, controllerStyle, controllerGraphic, db.mouseSkin)
    sessions = addon.CreateSessions(db, board, function()
        updateInputListeners()
        clearUnusedInputs()
        updateOverlayLayout()
    end)
    addon.BindProfileTools(profiles,db,sessions)
    board.controllerStyle, board.controllerGraphic = controllerStyle, controllerGraphic
    board:SetKeyboardTheme(db.keyboardTheme)
    board:SetTenkeyless(db.keyboardTKL)
    board:Configure(db)
    captions = addon.CreateCaptionStream(db, board, scrollText, recycleText)
    heldInputs = captions.held
    for device, key in pairs(effectOptions) do board:SetEffect(device, db[key]) end
    board:SetEffect("controller", db[padEffectOptions[controllerStyle]])
    scrollLayer = createDisplayFrame("InputMonitorScrollLayer", 10010)
    displayFrames.text = scrollLayer
    scrollLayer:SetSize(240, 38)
    scrollLayout = addon.CreateScrollLayout(scrollLayer, directions[db.direction], db)
    positions = addon.CreatePositions(displayFrames, db, board, scrollLayout, updateOverlayLayout, function(kind)
        settings[anchorOptions[kind]]:SetValue("fixed")
    end, displayWheel)
    overlay:SetScript("OnHide", clearLiveInputs)
    -- Tools can be open even with every input source disabled.
    inputFrame:SetScript("OnUpdate",function()
        if not overlay:IsVisible() and (sessions:Listening() or addon.HasOpenTools()) then
            checkKeyboardFocus()
        end
    end)
    local menuVisible = false
    local function refreshMenuLayers()
        local showingMenu = (SettingsPanel and SettingsPanel:IsVisible())
            or (GameMenuFrame and GameMenuFrame:IsVisible()) or false
        if showingMenu == menuVisible then return end
        menuVisible = showingMenu
        -- Forever's options use HIGH and the ESC menu uses DIALOG.
        local strata = showingMenu and "MEDIUM" or "TOOLTIP"
        for _, frame in pairs(displayFrames) do
            frame:SetFrameStrata(strata)
        end
    end
    local function watchMenu(frame)
        frame:HookScript("OnShow", refreshMenuLayers)
        frame:HookScript("OnHide", refreshMenuLayers)
        refreshMenuLayers()
        return frame
    end
    local settingsPanel, gameMenu
    local elapsed = 0
    overlay:SetScript("OnUpdate", function(_, delta)
        -- Blizzard can load either panel after the addon.
        if SettingsPanel and settingsPanel ~= SettingsPanel then
            settingsPanel = watchMenu(SettingsPanel)
        end
        if GameMenuFrame and gameMenu ~= GameMenuFrame then
            gameMenu = watchMenu(GameMenuFrame)
        end
        local now, focused = GetTime(), checkKeyboardFocus()
        positions:Update()
        if not hasOutput() then return end
        if sessions.dirty then sessions:UpdateHeat(now) end
        elapsed = elapsed + delta
        if elapsed >= SAMPLE_INTERVAL then
            elapsed = elapsed % SAMPLE_INTERVAL
            sampleInput(now, focused)
        elseif (db.controllerEveryFrame or (diagnostics.open and not diagnostics.frozen and not focused))
            and usesDevice("controller") then
            sampleController()
        end
        checkVisibility(now, focused)
        if next(heldInputs.keyboard) or next(heldInputs.mouse) or next(heldInputs.controller) then
            updateHeld(now, focused)
        end
        if (not db.historyMode and #activeTexts > 0) or #previews > 0 or scrollLayout.changed or scrollLayout.dirty then
            updateScroll(now, focused)
        end
    end)

    refreshBackground()
    refreshEnabled()
end

local function createOptionsPage(parent, title, resetPage)
    -- Keep addon rows off the shared Settings list and search layout.
    local page = CreateFrame("Frame", nil, nil, "SettingsListTemplate")
    page:Hide()
    local pageCategory
    if parent then
        pageCategory = Settings.RegisterCanvasLayoutSubcategory(parent, page, title)
    else
        pageCategory = Settings.RegisterCanvasLayoutCategory(page, title)
    end
    local layout = CreateVerticalLayout()
    local pageSettings = {}
    optionPages[pageCategory] = { layout = layout, settings = pageSettings, page = page }
    page.Header.DefaultsButton.Text:SetText(SETTINGS_DEFAULTS)
    page.Header.DefaultsButton:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        local dialog = "INPUTMONITOR_RESTORE_PAGE_DEFAULTS"
        StaticPopupDialogs[dialog] = {
            text = L.restorePageDefaults, button1 = SETTINGS_DEFAULTS, button2 = CANCEL,
            timeout = 0, whileDead = true, hideOnEscape = true,
            OnAccept = function()
                if InCombatLockdown() then return end
                if resetPage then
                    resetPage()
                else
                    for _, setting in ipairs(pageSettings) do
                        if setting ~= settings.enabled or not db.profileStore.paused then
                            setting:SetValue(setting:GetDefaultValue())
                        end
                    end
                end
                if page:IsVisible() then page:RepairDisplay(layout) end
            end,
        }
        StaticPopup_Show(dialog)
    end)
    page:SetScript("OnShow", function()
        page.Header.Title:SetText(title)
        page:Display(layout:GetInitializers())
    end)
    return pageCategory, layout, page
end

local function registerSetting(parent, key, kind, label, default, getter, setter)
    local apply = setter or function(value) db[key] = value end
    local setting = Settings.RegisterProxySetting(parent, "InputMonitor_" .. key,
        kind, label, default, getter or function() return db[key] end,
        function(value)
            apply(value)
            addon.RefreshPreview()
        end)
    settings[key] = setting
    local pageSettings = optionPages[parent].settings
    pageSettings[#pageSettings + 1] = setting
    return setting
end

local function registerDropdown(parent, key, label, default, order, choices, tooltip, setter, getter)
    local setting = registerSetting(parent, key, Settings.VarType.String, label, default, getter, setter)
    local initializer = Settings.CreateDropdownInitializer(setting, function()
        local options = Settings.CreateControlTextContainer()
        for _, value in ipairs(order) do
            options:Add(value, choices[value].label)
        end
        return options:GetData()
    end, tooltip)
    optionPages[parent].layout:AddInitializer(initializer)
end

local function registerSlider(parent, key, label, default, min, max, step, formatter, tooltip, setter)
    local setting = registerSetting(parent, key, Settings.VarType.Number, label, default, nil, setter)
    local options = Settings.CreateSliderOptions(min, max, step)
    options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, formatter)
    optionPages[parent].layout:AddInitializer(Settings.CreateSliderInitializer(setting, options, tooltip))
end

local function registerScrollColor(parent, key, label, default, tooltip)
    local setting = registerSetting(parent, key, Settings.VarType.String, label, default, nil, function(value)
        db[key] = normalizeColor(value, default)
        refreshScrollStyle()
    end)
    local initializer = Settings.CreateColorSwatchInitializer(setting, nil, tooltip)
    optionPages[parent].layout:AddInitializer(initializer)
    return initializer
end

local function formatPercent(value)
    return ("%d %%"):format(value)
end

local function startPlacement(kind, onPickFinished)
    if InCombatLockdown() or db.profileStore.paused then return end
    addon.CloseDisplayTools()
    if db.hidden then settings.enabled:SetValue(true) end
    positions:StartEditing(kind, onPickFinished)
end

local function registerCheckbox(parent, key, label, default, tooltip, setter, getter)
    local setting = registerSetting(parent, key, Settings.VarType.Boolean, label, default, getter, setter)
    local initializer = Settings.CreateCheckboxInitializer(setting, nil, tooltip)
    optionPages[parent].layout:AddInitializer(initializer)
    return initializer
end

local function setKeys(value)
    value = value:upper():match("^%s*(.-)%s*$")
    if #value > 512 or not board:HasCustomKeys(value) then return false end
    db.customKeys = value
    settings.keyboardView:SetValue("custom")
    board:Style("keyboard")
    updateOverlayLayout()
    addon.RefreshPreview()
    return true
end

local function setCoordinates(kind, value)
    local x,y = value:match("^%s*(%d+)%s+(%d+)%s*$")
    x, y = tonumber(x), tonumber(y)
    local w,h = UIParent:GetSize()
    if not x or x > w or y > h or InCombatLockdown() then return false end
    positions:SetCoordinates(kind,x,y)
    return true
end

-- A snapshot or a visible row may contain inputs that just became private.
-- Discard these without releasing real keys or clearing the device lights.
local function refreshCaptions()
    clearHeldInputs()
    for i = #activeTexts, 1, -1 do releaseText(i) end
    captions:RefreshFilters()
    if scrollLayout.changed then positions:Layout() end
    addon.RefreshPreview()
end

local function editFilter(spec)
    local device = spec.device
    local field = device.."FilterKeys"
    addon.EditValue(spec.label, spec.hint, db[field], function(text)
        local value = addon.ParseFilterKeys(device, text)
        if not value then return false end
        if value ~= db[field] then
            db[field] = value
            refreshCaptions()
        end
        return true
    end)
end

local function resetFilters()
    addon.CloseEditors()
    db.captionLabels = {}
    for device, keys in pairs(addon.FilterDefaults) do db[device.."FilterKeys"] = keys end
    for _, setting in ipairs(optionPages[filterCategory].settings) do
        setting:SetValue(setting:GetDefaultValue())
    end
    refreshCaptions()
end

local function changeDisplayOption(spec, value)
    local key = spec.key
    value = addon.DisplayValue(spec, value)
    if db[key] == value then return end
    db[key] = value
    if spec.page == "scroll" then
        if key == "historyMode" or (key=="historyBar" and db.historyMode) then
            clearHeldInputs()
            for i = #activeTexts, 1, -1 do releaseText(i) end
        end
        if db.historyMode then
            while #activeTexts > addon.HistoryLimit(db) do releaseText(1) end
        end
        refreshScrollStyle()
        scrollLayout:Configure(db, directions[db.direction])
        updateScroll(GetTime(), checkKeyboardFocus(), true)
    elseif spec.page == "filters" then
        if key == "captionMode" and value ~= "all" and not db.combinations then
            settings.combinations:SetValue(true)
        end
        refreshCaptions()
        if spec.device then
            updateInputListeners()
            clearUnusedInputs()
            updateOverlayLayout()
        end
    elseif spec.page == "visibility" then
        visibility:Configure()
        checkKeyboardFocus()
        updateOverlayLayout()
    elseif spec.page == "mouse" then
        board:Style("mouse")
        updateOverlayLayout()
    elseif spec.page == "devices" then
        board:Configure(db)
        updateOverlayLayout()
    else
        positions:Layout()
    end
end

local function addDisplayControls(page, parent, layout)
    local function add(spec)
        local function set(value) changeDisplayOption(spec, value) end
        local key, label, default = spec.key, spec.label, spec.default
        if spec.heading then layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(spec.heading)) end
        if spec.low then
            local function format(value)
                if key:find("Scale") or key == "scrollSpeed" then return formatPercent(value) end
                if key == "activityDelay" or key == "idleSeconds" then
                    return value == 0 and OFF or addon.FormatSeconds(value)
                end
                if key:find("FontSize") then return value == 0 and L.auto or tostring(math.max(6, value)) end
                return tostring(value)
            end
            registerSlider(parent, key, label, default, spec.low, spec.high, spec.step, format, label, set)
        elseif spec.choices then
            registerDropdown(parent, key, label, default, spec.order, spec.choices, spec.tooltip or label, set)
            if spec.device then
                layout:AddInitializer(CreateSettingsButtonInitializer(label, L.editList,
                    function() editFilter(spec) end, spec.hint, false))
            end
        elseif type(default) == "boolean" then
            registerCheckbox(parent, key, label, default, spec.tooltip or label, set)
        else
            local setting = registerSetting(parent, key, Settings.VarType.String, label, default, nil, set)
            layout:AddInitializer(Settings.CreateColorSwatchInitializer(setting, nil, label))
        end
    end
    for _, spec in ipairs(addon.DisplayOptions) do
        if spec.page == page then add(spec) end
    end
end

local function previewButton(layout, kind)
    layout:AddInitializer(CreateSettingsButtonInitializer("InputMonitor", L.preview, function()
        addon.TogglePreview(db, board, directions, applyScrollStyle, kind)
    end, L.previewHint, false))
end

local function registerOptions()
    local layout
    category, layout = createOptionsPage(nil, "InputMonitor")
    previewButton(layout)
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.outputsSection))
    registerCheckbox(category, "enabled", L.enabled, true, L.enabledTip, setEnabled, function() return not addon.IsHidden(db) end)
    registerCheckbox(category, "showDeviceOverlay", L.deviceOverlay, true, L.deviceOverlayTip, setDeviceOverlay)
    registerCheckbox(category, "showScrollingText", L.scrollingText, true, L.scrollingTextTip, setScrollingText)

    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.sourcesSection))
    registerCheckbox(category, "showKeyboard", L.showKeyboard, true, L.showKeyboardTip,
        function(value) setDeviceEnabled("keyboard", value) end)
    registerCheckbox(category, "showMouse", L.showMouse, true, L.showMouseTip,
        function(value) setDeviceEnabled("mouse", value) end)
    registerCheckbox(category, "showController", L.showController, true, L.showControllerTip,
        function(value) setDeviceEnabled("controller", value) end)

    local deviceCategory, deviceLayout = createOptionsPage(category, L.deviceOverlay)
    previewButton(deviceLayout, "keyboard")
    deviceLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.diagramSection))
    local function diagramOption(device, label)
        registerCheckbox(deviceCategory, diagramOptions[device], label, true, L.diagramTip,
            function(value) setDiagramEnabled(device, value) end)
    end
    diagramOption("keyboard", L.showKeyboard)
    diagramOption("mouse", L.showMouse)
    diagramOption("controller", L.showController)
    deviceLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.keyboardSection))
    registerDropdown(deviceCategory, "keyboardLayout", L.keyboard, "auto", layoutOrder, layouts,
        L.keyboardTip, setKeyboardLayout)
    registerCheckbox(deviceCategory, "keyboardTKL", L.keyboardTKL, false, L.keyboardTKLTip, setTenkeyless)
    registerDropdown(deviceCategory, "keyboardTheme", L.keyboardTheme, "midnight",
        addon.KeyboardThemeOrder, addon.KeyboardThemes, L.keyboardThemeTip, function(value)
            db.keyboardTheme = value
            board:SetKeyboardTheme(value)
        end)

    deviceLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.showMouse))
    registerDropdown(deviceCategory, "mouseSkin", L.mouseSkin, "diagram",
        addon.MouseSkinOrder, addon.MouseSkins, L.mouseSkinTip, setMouseSkin)
    addDisplayControls("mouse", deviceCategory, deviceLayout)

    deviceLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.controllerSection))
    registerDropdown(deviceCategory, "controllerStyle", L.controller, "auto", styleOrder, styles,
        L.controllerTip, setControllerStyle)
    registerDropdown(deviceCategory, "controllerGraphic", L.controllerGraphic, "auto", graphicOrder, graphics,
        L.controllerGraphicTip, function(value)
            db.controllerGraphic = value
            applyControllerStyle()
        end)

    deviceLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.effectsSection))
    local function effectOption(device, label)
        local key = effectOptions[device]
        registerDropdown(deviceCategory, key, label, "classic", addon.DeviceEffectOrder, addon.DeviceEffects,
            L.effectTip, function(value)
                db[key] = value
                board:SetEffect(device, value)
            end)
    end
    effectOption("keyboard", L.showKeyboard)
    effectOption("mouse", L.showMouse)
    local function padEffectOption(style)
        local key = padEffectOptions[style]
        registerDropdown(deviceCategory, key, styles[style].label, "classic", addon.DeviceEffectOrder,
            addon.DeviceEffects, L.effectTip, function(value)
                db[key] = value
                if board.controllerStyle == style then board:SetEffect("controller", value) end
            end)
    end
    padEffectOption("xbox")
    padEffectOption("playstation")
    deviceLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.appearanceSection))
    registerSlider(deviceCategory, "transparency", L.transparency, DEFAULT_TRANSPARENCY, 0, 100, 1,
        formatPercent, L.transparencyTip, function(value)
            db.transparency = value
            refreshBackground()
        end)

    addDisplayControls("devices", deviceCategory, deviceLayout)
    deviceLayout:AddInitializer(CreateSettingsButtonInitializer(L.keyboardSection, L.customKeys, function()
        addon.EditValue(L.customKeys, L.keyHint, db.customKeys, setKeys)
    end, L.keyHint, false))

    local scrollCategory, scrollOptionsLayout = createOptionsPage(category, L.scrollingText)
    previewButton(scrollOptionsLayout, "text")
    registerDropdown(scrollCategory, "direction", L.direction, DEFAULT_DIRECTION, directionOrder, directions, L.directionTip,
        function(value)
            db.direction = value
            scrollLayout:SetDirection(directions[value])
            updateScroll(GetTime(), GetCurrentKeyBoardFocus(), true)
        end)
    registerSlider(scrollCategory, "fadeDuration", L.fade, DEFAULT_FADE, MIN_FADE, MAX_FADE, 0.1, addon.FormatSeconds, L.fadeTip)
    scrollOptionsLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.appearanceSection))
    local customColorRow = registerCheckbox(scrollCategory, "useCustomScrollColor",
        L.useCustomScrollColor, false, L.useCustomScrollColorTip, function(value)
            db.useCustomScrollColor = value
            refreshScrollStyle()
        end)
    local textColorRow = registerScrollColor(scrollCategory, "scrollTextColor", L.scrollTextColor,
        DEFAULT_SCROLL_TEXT_COLOR, L.scrollTextColorTip)
    textColorRow:SetParentInitializer(customColorRow)
    -- Both rows belong to this page's private layout.
    textColorRow.IsParentInitializerInLayout = function() return true end
    textColorRow:AddModifyPredicate(function() return db.useCustomScrollColor end)
    registerScrollColor(scrollCategory, "scrollBackgroundColor", L.scrollBackgroundColor,
        DEFAULT_SCROLL_BACKGROUND_COLOR, L.scrollBackgroundColorTip)
    registerSlider(scrollCategory, "scrollBackgroundTransparency", L.scrollBackgroundTransparency,
        DEFAULT_TRANSPARENCY, 0, 100, 1, formatPercent, L.scrollBackgroundTransparencyTip, function(value)
            db.scrollBackgroundTransparency = value
            refreshScrollStyle()
        end)

    addDisplayControls("scroll", scrollCategory, scrollOptionsLayout)

    local filterLayout
    filterCategory, filterLayout = createOptionsPage(category, L.captionFilters, resetFilters)
    previewButton(filterLayout, "text")
    filterLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.captionScope))
    registerCheckbox(filterCategory, "combinations", L.combinations, true, L.combinationsTip, setCombinations)
    addDisplayControls("filters", filterCategory, filterLayout)
    filterLayout:AddInitializer(CreateSettingsButtonInitializer(L.captionNames, L.editNames,
        function() addon.EditCaptionLabels(db, refreshCaptions) end, L.shortcutHint, false))

    local positionCategory, positionLayout, positionPage = createOptionsPage(category, L.position,
        function() positions:Reset() end)
    local function pickFromOptions(kind)
        local scrollBox = positionPage.ScrollBox
        local offset = scrollBox:GetDerivedScrollOffset()
        startPlacement(kind, function()
            if InCombatLockdown() then return end
            Settings.OpenToCategory(positionCategory:GetID())
            if positionPage:IsVisible() then
                scrollBox:ScrollToOffset(offset, ScrollBoxConstants.NoScrollInterpolation)
            end
        end)
    end
    local function addPositionOptions(kind, key, heading, order, tooltip)
        positionLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(heading))
        registerDropdown(positionCategory, key, L.anchor, "fixed", order, addon.PositionChoices, tooltip,
            function(value) positions:SetMode(kind, value) end,
            function() return positions:GetMode(kind) end)
        positionLayout:AddInitializer(CreateSettingsButtonInitializer(heading, L.pickPoint,
            function() pickFromOptions(kind) end, L.pickHint, false))
        positionLayout:AddInitializer(CreateSettingsButtonInitializer(heading, L.coordinates, function()
            local x, y = positions:GetCoordinates(kind)
            addon.EditValue(heading, L.coordinateHint, ("%.0f %.0f"):format(x,y),
                function(value) return setCoordinates(kind, value) end)
        end, L.coordinateHint, false))
        positionLayout:AddInitializer(CreateSettingsButtonInitializer(heading, L.resetOne,
            function() if not InCombatLockdown() then positions:Reset(kind) end end, L.resetOne, false))
    end
    addPositionOptions("keyboard", "keyboardAnchor", L.keyboardSection, addon.DevicePositionOrder, L.positionTip)
    addPositionOptions("mouse", "mouseAnchor", L.showMouse, addon.DevicePositionOrder, L.positionTip)
    addPositionOptions("controller", "controllerAnchor", L.controllerSection, addon.DevicePositionOrder, L.positionTip)
    addPositionOptions("text", "scrollAnchor", L.scrollingText, addon.ScrollPositionOrder, L.scrollPositionTip)
    positionLayout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.position))
    addDisplayControls("position", positionCategory, positionLayout)
    local profileLayout
    profileCategory, profileLayout = createOptionsPage(category, L.profiles, function()
        settings.profileSpec:SetValue("*")
        settings.profileCharacter:SetValue("*")
        settings.profileCurrent:SetValue("Default")
    end)
    addon.AddProfileOptions(profiles, profileCategory, profileLayout, registerSetting)
    local visibilityLayout
    visibilityCategory, visibilityLayout = createOptionsPage(category, L.visibility)
    addDisplayControls("visibility", visibilityCategory, visibilityLayout)
    layout:AddInitializer(CreateSettingsButtonInitializer("InputMonitor", L.diagnostics,
        function() diagnostics:Toggle() end, L.diagnosticHint, false))
    layout:AddInitializer(CreateSettingsButtonInitializer("InputMonitor", L.statistics,
        function() addon.ToggleStatistics(sessions) end, L.statisticsHint, false))
    layout:AddInitializer(CreateSettingsButtonInitializer("InputMonitor", L.training,
        function() addon.ToggleTraining(sessions) end, L.trainingHint, false))
    Settings.RegisterAddOnCategory(category)
end

-- All profiles, including inactive ones, use the same validated settings.
function addon.NormalizeProfile(db)
    db.hidden = db.hidden == true
    addon.InitDisplayOptions(db)
    addon.InitCaptions(db)
    db.transparency = math.max(0, math.min(100, tonumber(db.transparency) or DEFAULT_TRANSPARENCY))
    db.scrollBackgroundTransparency = math.max(0, math.min(100,
        tonumber(db.scrollBackgroundTransparency) or db.transparency))
    db.useCustomScrollColor = db.useCustomScrollColor == true
    db.scrollTextColor = normalizeColor(db.scrollTextColor, DEFAULT_SCROLL_TEXT_COLOR)
    db.scrollBackgroundColor = normalizeColor(db.scrollBackgroundColor, DEFAULT_SCROLL_BACKGROUND_COLOR)
    db.direction = directions[db.direction] and db.direction or DEFAULT_DIRECTION
    db.fadeDuration = math.max(MIN_FADE, math.min(MAX_FADE, tonumber(db.fadeDuration) or DEFAULT_FADE))
    if type(db.showDeviceOverlay) ~= "boolean" then db.showDeviceOverlay = db.display ~= "text" end
    if type(db.showScrollingText) ~= "boolean" then db.showScrollingText = db.display ~= "devices" end
    db.display = nil
    db.keyboardLayout = layouts[db.keyboardLayout] and db.keyboardLayout or "auto"
    db.keyboardTKL = db.keyboardTKL == true
    db.keyboardTheme = addon.KeyboardThemes[db.keyboardTheme] and db.keyboardTheme or "midnight"
    db.mouseSkin = addon.MouseSkins[db.mouseSkin] and db.mouseSkin or "diagram"
    db.controllerStyle = styles[db.controllerStyle] and db.controllerStyle or "auto"
    db.controllerGraphic = graphics[db.controllerGraphic] and db.controllerGraphic or "auto"
    for _, key in pairs(effectOptions) do
        if not addon.DeviceEffects[db[key]] then db[key] = "classic" end
    end
    if not addon.DeviceEffects[db.controllerEffect] then db.controllerEffect = "classic" end
    if not addon.DeviceEffects[db.playstationEffect] then db.playstationEffect = db.controllerEffect end
    db.showKeyboard = db.showKeyboard ~= false
    db.showMouse = db.showMouse ~= false
    db.showController = db.showController ~= false
    for _, key in pairs(diagramOptions) do db[key] = db[key] ~= false end
    db.combinations = db.combinations ~= false
    if not db.combinations then db.captionMode = "all" end
end

local function configureVisibility()
    visibility = addon.CreateVisibility(db, trackedInputs)
    visibility:Configure()
end

local function leaveProfile()
    profiles:Close()
    addon.CloseDisplayTools()
    sessions:LeaveProfile()
    diagnostics:Close()
    clearLiveInputs()
end

local function loadProfile()
    configureVisibility()
    refreshScrollStyle()
    scrollLayout:Configure(db, directions[db.direction])
    captions:RefreshFilters()
    board:Select("keyboard", db.keyboardLayout == "auto" and addon.DefaultKeyboard or db.keyboardLayout)
    board:Select("mouse", db.mouseSkin)
    board:SetKeyboardTheme(db.keyboardTheme)
    board:SetTenkeyless(db.keyboardTKL)
    applyControllerStyle()
    board:Configure(db)
    for device, key in pairs(effectOptions) do board:SetEffect(device,db[key]) end
    board:SetEffect("controller",db[padEffectOptions[board.controllerStyle]])
    positions:LoadProfile()
    refreshBackground()
    refreshEnabled()
    for _, options in pairs(optionPages) do
        if options.page:IsVisible() then options.page:RepairDisplay(options.layout) end
    end
end

inputFrame:SetScript("OnKeyDown", function(_, key)
    if usesDevice("keyboard") and not checkKeyboardFocus() and not modifiers[key] and not keyboard[key] then
        pressKey(key)
    end
end)
inputFrame:SetScript("OnKeyUp", function(_, key)
    if not modifiers[key] and keyboard[key] and not checkKeyboardFocus() then
        keyboard[key] = nil
        releaseInput("keyboard", key)
    end
end)
inputFrame:SetScript("OnEvent", function(_, event, value, down)
    if event == "ADDON_LOADED" then
        if value ~= addonName then return end
        inputFrame:UnregisterEvent(event)
        InputMonitorDB = type(InputMonitorDB) == "table" and InputMonitorDB
            or type(NextHelperDB) == "table" and NextHelperDB or {}
        NextHelperDB = nil
        db = InputMonitorDB
        diagnostics = addon.CreateDiagnostics(db, function()
            updateInputListeners()
            clearUnusedInputs()
            updateOverlayLayout()
        end)
        profiles = addon.CreateProfiles(db, leaveProfile, loadProfile)
        configureVisibility()
        refreshScrollStyle()
        createOverlay()
        registerOptions()
        observeCameraWheel()
    elseif event == "PLAYER_REGEN_ENABLED" then
        updateInputListeners()
    elseif not addon.IsHidden(db) then
        local focused = checkKeyboardFocus()
        if event == "MODIFIER_STATE_CHANGED" then
            if not db.showKeyboard then return end
            if down == 0 then
                keyboard[value] = nil
                releaseInput("keyboard", value)
            elseif not focused and not keyboard[value] then
                pressKey(value)
            end
        elseif db.showMouse and value then
            if event == "GLOBAL_MOUSE_DOWN" then
                -- Exclude UI actions before they reach captions, diagnostics or statistics.
                if not mouse[value] and not addon.IsToolClick(value) then
                    mouse[value] = true
                    displayInput("mouse", value)
                end
            elseif mouse[value] then
                mouse[value] = nil
                releaseInput("mouse", value)
            end
        end
    end
end)

SLASH_INPUTMONITOR1 = "/inputmonitor"
SlashCmdList.INPUTMONITOR = function(message)
    if not db then return end
    local command, argument = (message or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if command == "" or command == "options" then
        if not InCombatLockdown() then Settings.OpenToCategory(category:GetID()) end
    elseif command == "profiles" then
        if not InCombatLockdown() then Settings.OpenToCategory(profileCategory:GetID()) end
    elseif command == "privacy" then
        profiles:Open("privacy")
    elseif command == "export" or command == "import" then
        profiles:Open(command.."Profile")
    elseif command == "visibility" then
        if not InCombatLockdown() then Settings.OpenToCategory(visibilityCategory:GetID()) end
    elseif command == "debug" then
        diagnostics:Toggle()
    elseif command == "stats" then
        if argument == "stop" or argument == "pause" then
            sessions:SetRunning(false)
        elseif argument == "" then
            addon.ToggleStatistics(sessions)
        end
    elseif command == "train" then
        addon.ToggleTraining(sessions)
    elseif command == "filters" then
        if not InCombatLockdown() then Settings.OpenToCategory(filterCategory:GetID()) end
    elseif command == "preview" then
        addon.TogglePreview(db, board, directions, applyScrollStyle, anchorOptions[argument] and argument or nil)
    elseif command == "keys" then
        if not setKeys(argument) then print(L.keyHint .. " · Q W E R SPACE") end
    elseif command == "pos" then
        local kind, value = argument:match("^(%a+)%s+(.+)$")
        if not anchorOptions[kind] or not setCoordinates(kind, value) then print(L.coordinateHint .. " · /inputmonitor pos mouse 400 300") end
    elseif command == "place" then
        local kind = anchorOptions[argument] and argument
            or not db.showDeviceOverlay and db.showScrollingText and "text" or "keyboard"
        startPlacement(kind)
    elseif command == "lock" then
        positions:StopEditing()
    elseif command == "show" then
        settings.enabled:SetValue(true)
    elseif command == "hide" then
        setEnabled(false)
    elseif command == "reset" and argument ~= "" then
        if anchorOptions[argument] and not InCombatLockdown() then positions:Reset(argument) end
    elseif command == "reset" then
        db.customKeys = "Q W E R A S D F"
        resetFilters()
        for _, spec in ipairs(addon.DisplayOptions) do
            if spec.page ~= "filters" then settings[spec.key]:SetValue(spec.default) end
        end
        if not db.profileStore.paused then settings.enabled:SetValue(true) end
        settings.transparency:SetValue(DEFAULT_TRANSPARENCY)
        settings.direction:SetValue(DEFAULT_DIRECTION)
        settings.fadeDuration:SetValue(DEFAULT_FADE)
        settings.useCustomScrollColor:SetValue(false)
        settings.scrollTextColor:SetValue(DEFAULT_SCROLL_TEXT_COLOR)
        settings.scrollBackgroundColor:SetValue(DEFAULT_SCROLL_BACKGROUND_COLOR)
        settings.scrollBackgroundTransparency:SetValue(DEFAULT_TRANSPARENCY)
        settings.showDeviceOverlay:SetValue(true)
        settings.showScrollingText:SetValue(true)
        settings.keyboardLayout:SetValue("auto")
        settings.keyboardTKL:SetValue(false)
        settings.keyboardTheme:SetValue("midnight")
        settings.mouseSkin:SetValue("diagram")
        settings.controllerStyle:SetValue("auto")
        settings.controllerGraphic:SetValue("auto")
        for _, key in pairs(effectOptions) do settings[key]:SetValue("classic") end
        for _, key in pairs(padEffectOptions) do settings[key]:SetValue("classic") end
        settings.showKeyboard:SetValue(true)
        settings.showMouse:SetValue(true)
        settings.showController:SetValue(true)
        for _, key in pairs(diagramOptions) do settings[key]:SetValue(true) end
        positions:Reset()
    elseif command == "alpha" and tonumber(argument) and tonumber(argument) >= 0 and tonumber(argument) <= 100 then
        local percent = math.floor(tonumber(argument) + 0.5)
        settings.transparency:SetValue(percent)
        settings.scrollBackgroundTransparency:SetValue(percent)
    elseif command == "cursor" then
        local mode = argument:gsub("%s+", "")
        mode = cursorAliases[mode] or mode
        local choice = addon.PositionChoices[mode]
        if choice and not choice.unit then
            local setting = not db.showDeviceOverlay and db.showScrollingText and "scrollAnchor" or "keyboardAnchor"
            settings[setting]:SetValue(mode)
        else
            print("|cffffd100InputMonitor|r  /inputmonitor cursor fixed · bottomright · bottomleft · topright · topleft")
        end
    else
        print("|cffffd100InputMonitor|r  /inputmonitor · profiles · privacy · export · import · visibility · stats · train · debug · filters · preview · keys Q W E · pos mouse 400 300 · place [keyboard|mouse|controller|text] · lock · show · hide · alpha 0–100 · cursor · reset")
    end
end
