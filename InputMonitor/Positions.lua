local _, addon = ...
local L = addon.L

local points = {
    TOPLEFT = true, TOP = true, TOPRIGHT = true,
    LEFT = true, CENTER = true, RIGHT = true,
    BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}
local choices = {
    fixed = { label = L.fixed },
    bottomright = { label = L.bottomright, point = "TOPLEFT", x = 18, y = -18 },
    bottomleft = { label = L.bottomleft, point = "TOPRIGHT", x = -18, y = -18 },
    topright = { label = L.topright, point = "BOTTOMLEFT", x = 18, y = 18 },
    topleft = { label = L.topleft, point = "BOTTOMRIGHT", x = -18, y = 18 },
    playerLeft = { label = L.playerLeft, unit = "player", x = -145, y = 0 },
    playerRight = { label = L.playerRight, unit = "player", x = 145, y = 0 },
    target = { label = L.target, unit = "target", x = 0, y = 40 },
}
addon.PositionChoices = choices
addon.DevicePositionOrder = { "fixed", "bottomright", "bottomleft", "topright", "topleft" }
addon.ScrollPositionOrder = { "fixed", "bottomright", "bottomleft", "topright", "topleft",
    "playerLeft", "playerRight", "target" }
local deviceOrder = { "keyboard", "mouse", "controller" }
local placementOrder = { "keyboard", "mouse", "controller", "text" }
local keys = { keyboard = "keyboardPosition", mouse = "mousePosition",
    controller = "controllerPosition", text = "scrollPosition" }

local function normalizePosition(saved, legacy, allowUnits)
    if type(saved) ~= "table" then saved = legacy end
    local mode = saved.mode or saved.cursorAnchor
    local choice = choices[mode]
    return {
        mode = choice and (allowUnits or not choice.unit) and mode or "fixed",
        point = points[saved.point] and saved.point or "BOTTOM",
        relativePoint = points[saved.relativePoint] and saved.relativePoint
            or points[saved.point] and saved.point or "BOTTOM",
        x = tonumber(saved.x) or 0,
        y = tonumber(saved.y) or (allowUnits and 490 or 210),
        cursorX = tonumber(saved.cursorX),
        cursorY = tonumber(saved.cursorY),
    }
end

local function offsets(point, width, height)
    local xFactor = point:find("LEFT") and 0 or point:find("RIGHT") and 1 or 0.5
    local yFactor = point:find("TOP") and 0 or point:find("BOTTOM") and 1 or 0.5
    return width * xFactor, height * yFactor
end

local function splitDevicePositions(db, legacy)
    local sizes = addon.DeviceDimensions
    local showKeyboard, showMouse, showPad = db.showKeyboard ~= false, db.showMouse ~= false, db.showController ~= false
    local rowWidth = (showKeyboard and sizes.keyboard[1] or 0) + (showMouse and sizes.mouse[1] or 0)
    if showKeyboard and showMouse then rowWidth = rowWidth + 7 end
    local width = math.max(240, rowWidth + 10, showPad and sizes.controller[1] + 10 or 0)
    local rowHeight = rowWidth > 0 and sizes.keyboard[2] + 10 or 0
    local height = rowHeight + (showPad and sizes.controller[2] + (rowHeight > 0 and 5 or 10) or 0)
    local rowX = (width - rowWidth) / 2
    local fixedX, fixedY = offsets(legacy.point, width, height)
    local cursor = choices[legacy.mode]
    local cursorX, cursorY = offsets(cursor.point or legacy.point, width, height)
    local children = {
        keyboard = { rowX - (not showKeyboard and showMouse and sizes.keyboard[1] + 7 or 0), 5 },
        mouse = { rowX + (showKeyboard and sizes.keyboard[1] + 7 or 0), 5 },
        controller = { (width - sizes.controller[1]) / 2, rowHeight + 5 },
    }
    local result = {}
    for _, kind in ipairs(deviceOrder) do
        local x, y = unpack(children[kind])
        result[kind] = {
            mode = legacy.mode, point = "TOPLEFT", relativePoint = legacy.relativePoint,
            x = legacy.x + x - fixedX, y = legacy.y + fixedY - y,
            cursorX = cursor.point and cursor.x + x - cursorX or nil,
            cursorY = cursor.point and cursor.y + cursorY - y or nil,
        }
    end
    return result
end

function addon.InitializePositions(db)
    local migrated = splitDevicePositions(db, normalizePosition(db.devicePosition, db, false))
    for _, kind in ipairs(deviceOrder) do
        local key = keys[kind]
        db[key] = normalizePosition(db[key], migrated[kind], false)
    end
    db.scrollPosition = normalizePosition(db.scrollPosition, db, true)
    db.point, db.relativePoint, db.x, db.y, db.cursorAnchor, db.devicePosition = nil, nil, nil, nil, nil, nil
end

local function cursorPosition()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    return x / scale, y / scale
end

local function readNameplate(unit)
    local plate = C_NamePlate.GetNamePlateForUnit(unit)
    if issecretvalue(plate) or not plate or plate:IsForbidden() then return end
    local visible = plate:IsVisible()
    if issecretvalue(visible) or not visible then return end
    local x, y = plate:GetCenter()
    local scale = plate:GetEffectiveScale()
    if issecretvalue(x) or issecretvalue(y) or issecretvalue(scale) or not x or not y then return end
    scale = scale / UIParent:GetEffectiveScale()
    return x * scale, y * scale
end

local function anchor(placement, point, relativePoint, x, y)
    if placement.point == point and placement.relativePoint == relativePoint
        and placement.x == x and placement.y == y then return end
    placement.point, placement.relativePoint, placement.x, placement.y = point, relativePoint, x, y
    placement.frame:ClearAllPoints()
    placement.frame:SetPoint(point, UIParent, relativePoint, x, y)
end

local function anchorFixed(placement)
    local config = placement.config
    anchor(placement, config.point, config.relativePoint, config.x, config.y)
end

local Positions = {}
Positions.__index = Positions

function Positions:IsEditing(kind)
    return self.editing ~= nil and (not kind or self.editing.kind == kind)
end

function Positions:SetVisible(kind, visible)
    self.placements[kind].visible = visible
end

-- Compute the two rows only when visibility, size or anchor settings change.
-- Offsets grow away from the cursor and never overwrite saved positions.
function Positions:Layout()
    self.scrollLayout.changed = false
    local groups = {}
    local gap = 8
    for _, placement in ipairs(self.ordered) do
        placement.group = nil
        local mode = placement.config.mode
        local choice = choices[mode]
        if placement.visible and placement ~= self.editing and choice.point then
            local group = groups[mode]
            if not group then
                group = { first = placement, width = 0, height = 0, rowWidth = 0, rowY = 0 }
                groups[mode] = group
            end
            local secondRow = placement.kind == "controller" or placement.kind == "text"
            if secondRow and not group.secondRow then
                group.secondRow = true
                group.rowY = group.height > 0 and group.height + gap or 0
                group.rowWidth = 0
            end
            local width, height = placement.frame:GetSize()
            local x, y = group.rowWidth, group.rowY
            if placement.kind == "text" then
                local bounds = self.scrollLayout
                x = x + (choice.x > 0 and bounds.left or bounds.right)
                y = y + (choice.y > 0 and bounds.bottom or bounds.top)
                width = width + bounds.left + bounds.right
                height = height + bounds.top + bounds.bottom
            end
            placement.group = group
            placement.groupX = choice.x > 0 and x or -x
            placement.groupY = choice.y > 0 and y or -y
            group.width = math.max(group.width, group.rowWidth + width)
            group.height = math.max(group.height, group.rowY + height)
            group.rowWidth = group.rowWidth + width + gap
            group.last = placement
        end
    end
    self:Update()
end

local function groupOrigin(cursor, offset, size, limit)
    local start = cursor + offset
    if offset < 0 then return math.max(size, math.min(limit, start)) end
    return math.max(0, math.min(limit - size, start))
end

function Positions:Update()
    local cursorX, cursorY
    for _, placement in ipairs(self.ordered) do
        local editing = self.editing == placement
        if placement.visible or editing then
            local choice = choices[placement.config.mode]
            if editing or choice.point then
                if cursorX == nil then cursorX, cursorY = cursorPosition() end
                local config = placement.config
                local group = placement.group
                if editing then
                    anchor(placement, "CENTER", "BOTTOMLEFT", cursorX, cursorY)
                elseif group and (group.first ~= group.last or placement.kind == "text") then
                    if placement == group.first then
                        local width, height = UIParent:GetSize()
                        -- A standalone caption retains its normal origin away from edges.
                        local single = group.first == group.last
                        local x = cursorX - (single and placement.groupX or 0)
                        local y = cursorY - (single and placement.groupY or 0)
                        group.x = groupOrigin(x, choice.x, group.width, width)
                        group.y = groupOrigin(y, choice.y, group.height, height)
                    end
                    anchor(placement, choice.point, "BOTTOMLEFT", group.x + placement.groupX, group.y + placement.groupY)
                elseif config.cursorX and config.cursorY then
                    anchor(placement, "TOPLEFT", "BOTTOMLEFT", cursorX + config.cursorX, cursorY + config.cursorY)
                else
                    anchor(placement, choice.point, "BOTTOMLEFT", cursorX + choice.x, cursorY + choice.y)
                end
            elseif choice.unit then
                local ok, x, y = pcall(readNameplate, choice.unit)
                if ok and x then
                    anchor(placement, "CENTER", "BOTTOMLEFT", x + choice.x, y + choice.y)
                elseif choice.unit == "player" then
                    anchor(placement, "CENTER", "CENTER", choice.x, -20)
                else
                    anchorFixed(placement)
                end
            else
                anchorFixed(placement)
            end
        end
    end
end

function Positions:SetMode(kind, mode)
    local config = self.placements[kind].config
    if config.mode ~= mode then
        config.cursorX, config.cursorY = nil, nil
        config.mode = mode
    end
    self:Layout()
end

function Positions:GetMode(kind)
    return self.placements[kind].config.mode
end

function Positions:Save(placement, point, relativePoint, x, y)
    local config = placement.config
    config.point, config.relativePoint, config.x, config.y = point, relativePoint, x, y
    self.onFixed(placement.kind)
end

function Positions:StopEditing()
    if not self.editing then return end
    local placement = self.editing
    self.editing = nil
    self.onPickFinished = nil
    self.picker:Hide()
    placement.background:Hide()
    self.onChanged()
end

function Positions:StartEditing(kind, onPickFinished)
    self:StopEditing()
    if SettingsPanel and SettingsPanel:IsVisible() then
        SettingsPanel:Close(true)
        if SettingsPanel:IsVisible() then return end
    end

    local placement = self.placements[kind]
    self.editing = placement
    self.onPickFinished = onPickFinished
    placement.background:Show()
    self.picker:Show()
    self.onChanged()
end

function Positions:Reset()
    self:StopEditing()
    local defaults = splitDevicePositions(self.db, { mode = "fixed", point = "BOTTOM",
        relativePoint = "BOTTOM", x = 0, y = 210 })
    for _, placement in ipairs(self.ordered) do
        local config = defaults[placement.kind]
        if config then self:Save(placement, config.point, config.relativePoint, config.x, config.y)
        else self:Save(placement, "BOTTOM", "BOTTOM", 0, 490) end
    end
    self:Update()
end

function Positions:SetDeviceTransparency(percent)
    for _, kind in ipairs(deviceOrder) do
        self.placements[kind].background:SetColorTexture(0.035, 0.055, 0.085, 1 - percent / 100)
    end
end

local function addPlacement(positions, kind, frame, config)
    local background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0.035, 0.055, 0.085, 0.8)
    local placement = { kind = kind, frame = frame, background = background, config = config }
    positions.placements[kind] = placement
    positions.ordered[#positions.ordered + 1] = placement
    frame:SetClampedToScreen(true)
    background:Hide()
end

function addon.CreatePositions(frames, db, scrollLayout, onChanged, onFixed, onWheel)
    local positions = setmetatable({ placements = {}, ordered = {}, onChanged = onChanged, onFixed = onFixed, db = db }, Positions)
    positions.scrollLayout = scrollLayout
    for _, kind in ipairs(placementOrder) do
        addPlacement(positions, kind, frames[kind], db[keys[kind]])
    end

    local picker = CreateFrame("Frame", "InputMonitorPositionPicker", UIParent)
    picker:SetAllPoints(UIParent)
    picker:SetFrameStrata("TOOLTIP")
    picker:SetFrameLevel(10100)
    picker:EnableMouse(true)
    picker:EnableMouseWheel(true)
    picker:SetScript("OnMouseWheel", function(_, delta) onWheel(delta) end)
    local hint = picker:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    hint:SetPoint("TOP", 0, -88)
    hint:SetText(L.pickHint)
    picker:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            local x, y = cursorPosition()
            positions:Save(positions.editing, "CENTER", "BOTTOMLEFT", x, y)
        elseif button ~= "RightButton" then
            return
        end
        local onPickFinished = positions.onPickFinished
        positions:StopEditing()
        if onPickFinished then onPickFinished() end
    end)
    picker:Hide()
    positions.picker = picker
    return positions
end
