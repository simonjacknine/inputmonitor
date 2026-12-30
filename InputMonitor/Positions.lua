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

function addon.Coordinate(value)
    local n=tonumber(value)
    if n and n>-math.huge and n<math.huge then return n end
end

-- Inactive profiles do not have a board for layout-dependent defaults.
-- Validate the stored fields now and fill missing positions on activation.
function addon.PositionValues(saved, allowUnits)
    local mode = saved.mode or saved.cursorAnchor
    local choice = choices[mode]
    return {
        mode = choice and (allowUnits or not choice.unit) and mode or nil,
        point = points[saved.point] and saved.point or nil,
        relativePoint = points[saved.relativePoint] and saved.relativePoint or nil,
        x = addon.Coordinate(saved.x), y = addon.Coordinate(saved.y),
        cursorX = addon.Coordinate(saved.cursorX), cursorY = addon.Coordinate(saved.cursorY),
    }
end

local function normalizePosition(saved, legacy, allowUnits)
    local p=addon.PositionValues(type(saved)=="table" and saved or legacy,allowUnits)
    p.mode,p.point=p.mode or "fixed",p.point or "BOTTOM"
    p.relativePoint=p.relativePoint or p.point
    p.x,p.y=p.x or 0,p.y or (allowUnits and 490 or 210)
    return p
end

local function offsets(point, width, height)
    local xFactor = point:find("LEFT") and 0 or point:find("RIGHT") and 1 or 0.5
    local yFactor = point:find("TOP") and 0 or point:find("BOTTOM") and 1 or 0.5
    return width * xFactor, height * yFactor
end

local function splitDevicePositions(db, legacy, board)
    local sizes = {}
    for _, kind in ipairs(deviceOrder) do sizes[kind] = {board:GetSize(kind)} end
    local showKeyboard, showMouse, showPad = db.showKeyboard ~= false, db.showMouse ~= false, db.showController ~= false
    local rowWidth = (showKeyboard and sizes.keyboard[1] or 0) + (showMouse and sizes.mouse[1] or 0)
    if showKeyboard and showMouse then rowWidth = rowWidth + 7 end
    local width = math.max(240, rowWidth + 10, showPad and sizes.controller[1] + 10 or 0)
    local rowHeight = math.max(showKeyboard and sizes.keyboard[2] or 0, showMouse and sizes.mouse[2] or 0)
    if rowHeight > 0 then rowHeight = rowHeight + 10 end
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
    return result, math.max(490, 210 + height + 1)
end

local function initializePositions(db, board)
    local migrated, scrollY = splitDevicePositions(db, normalizePosition(db.devicePosition, db, false), board)
    for _, kind in ipairs(deviceOrder) do
        local key = keys[kind]
        db[key] = normalizePosition(db[key], migrated[kind], false)
    end
    local scroll = normalizePosition(db.scrollPosition, db, true)
    if not db.scrollPosition and not db.y then scroll.y = scrollY end
    db.scrollPosition = scroll
    db.point, db.relativePoint, db.x, db.y, db.cursorAnchor, db.devicePosition = nil, nil, nil, nil, nil, nil
    db.mode, db.cursorX, db.cursorY = nil, nil, nil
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

-- Clamp the complete travel area, including wider captions. Only adjust
-- the displayed offset so a saved point survives direction and scale changes.
local function anchorText(placement, bounds, point, relativePoint, x, y, fixed)
    local width, height = UIParent:GetSize()
    if fixed then
        if placement.fixedWidth == width and placement.fixedHeight == height then return end
        placement.fixedWidth, placement.fixedHeight = width, height
    end
    local w, h = 2 * bounds.halfWidth, 2 * bounds.halfHeight
    local rx, ry = offsets(relativePoint, width, height)
    local px, py = offsets(point, w, h)
    local left, top = rx + x - px, ry - y - py
    local safeLeft = math.max(bounds.left, math.min(left, width - w - bounds.right))
    local safeTop = math.max(bounds.top, math.min(top, height - h - bounds.bottom))
    anchor(placement, point, relativePoint, x + (safeLeft - left), y + (top - safeTop))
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
    local gap = self.db.groupGap
    for _, placement in ipairs(self.ordered) do
        placement.group = nil
        placement.fixedWidth = nil
        local mode = placement.config.mode
        local fixedGroup = self.db[placement.kind.."Grouped"]
        -- Use one shared origin for linked displays. Their own positions
        -- (including cursor and nameplate modes) remain untouched.
        if fixedGroup then mode = "group" end
        local choice = fixedGroup and choices.bottomright or choices[mode]
        if placement.visible and (fixedGroup or placement ~= self.editing) and choice.point then
            local group = groups[mode]
            if not group then
                group = { first = placement, width = 0, height = 0, rowWidth = 0, rowY = 0, fixed = fixedGroup }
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

local function magnet(value, target)
    if math.abs(target-value) <= 6 then return target end
    return value
end

local function clampCenter(value, size, limit)
    if size >= limit then return limit / 2 end
    return math.max(size/2, math.min(limit-size/2, value))
end

function Positions:PickerPoint(x, y)
    if not x then x, y = cursorPosition() end
    local item, db = self.editing, self.db
    if not db.snap then return x, y end
    local w,h = item.frame:GetSize()
    if item.group then w,h = item.group.width, item.group.height end
    local step = db.gridSize
    x, y = math.floor(x/step+.5)*step, math.floor(y/step+.5)*step
    local width, height = UIParent:GetSize()
    x, y = magnet(x, width/2), magnet(y, height/2)
    for _, other in ipairs(self.ordered) do
        local f = other.frame
        if other.visible and other ~= item and (not item.group or item.group ~= other.group)
            and f.GetLeft and f:GetLeft() and not choices[other.config.mode].unit then
            x = magnet(magnet(x, f:GetLeft()-w/2-db.groupGap), f:GetRight()+w/2+db.groupGap)
            y = magnet(magnet(y, f:GetBottom()-h/2-db.groupGap), f:GetTop()+h/2+db.groupGap)
        end
    end
    return clampCenter(x,w,width), clampCenter(y,h,height)
end

function Positions:Update()
    local cursorX, cursorY
    for _, placement in ipairs(self.ordered) do
        local editing = self.editing == placement
        if placement.visible or editing then
            local choice = choices[placement.config.mode]
            local fixed = placement.group and placement.group.fixed
            if fixed then
                local group = placement.group
                if placement == group.first then
                    local width, height = UIParent:GetSize()
                    local x, y = self.db.groupX or width/2, self.db.groupY or height/2
                    if self.editing and self.editing.group == group then
                        if not cursorX then cursorX, cursorY = cursorPosition() end
                        x, y = self:PickerPoint(cursorX, cursorY)
                    end
                    group.x = clampCenter(x,group.width,width) - group.width/2
                    group.y = clampCenter(y,group.height,height) + group.height/2
                end
                anchor(placement, "TOPLEFT", "BOTTOMLEFT", group.x + placement.groupX, group.y + placement.groupY)
            elseif editing then
                if not cursorX then cursorX, cursorY = cursorPosition() end
                anchor(placement, "CENTER", "BOTTOMLEFT", self:PickerPoint(cursorX, cursorY))
            elseif choice.point then
                if cursorX == nil then cursorX, cursorY = cursorPosition() end
                local config = placement.config
                local group = placement.group
                if group and (group.first ~= group.last or placement.kind == "text") then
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
            elseif placement.kind == "text" then
                local config = placement.config
                local point, relative, x, y = config.point, config.relativePoint, config.x, config.y
                if choice.unit then
                    local ok, unitX, unitY = pcall(readNameplate, choice.unit)
                    if ok and unitX then
                        point, relative, x, y = "CENTER", "BOTTOMLEFT", unitX + choice.x, unitY + choice.y
                    elseif choice.unit == "player" then
                        point, relative, x, y = "CENTER", "CENTER", choice.x, -20
                    end
                end
                anchorText(placement, self.scrollLayout, point, relative, x, y, not choice.unit)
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

function Positions:LoadProfile()
    initializePositions(self.db, self.board)
    for kind, placement in pairs(self.placements) do
        placement.config = self.db[keys[kind]]
    end
end

function Positions:GetMode(kind)
    return self.placements[kind].config.mode
end

function Positions:Save(placement, point, relativePoint, x, y)
    local config = placement.config
    placement.fixedWidth = nil
    config.point, config.relativePoint, config.x, config.y = point, relativePoint, x, y
    self.onFixed(placement.kind)
end

function Positions:SetCoordinates(kind, x, y)
    if self.db[kind.."Grouped"] then
        self.db.groupX, self.db.groupY = x, y
    else
        self:Save(self.placements[kind], "CENTER", "BOTTOMLEFT", x, y)
    end
    self:Layout()
end

function Positions:GetCoordinates(kind)
    local width, height = UIParent:GetSize()
    if self.db[kind.."Grouped"] then return self.db.groupX or width/2, self.db.groupY or height/2 end
    local item = self.placements[kind]
    local c = item.config
    local rx, ry = offsets(c.relativePoint, width, height)
    local w, h = item.frame:GetSize()
    local px, py = offsets(c.point, w, h)
    return rx + c.x - px + w/2, height - ry + c.y + py - h/2
end

function Positions:DrawGrid()
    local width, height = UIParent:GetSize()
    local step = self.db.gridSize
    local n = 0
    local function line(x, y, w, h)
        n = n + 1
        local texture = self.grid[n] or self.picker:CreateTexture(nil, "BACKGROUND")
        self.grid[n] = texture
        texture:ClearAllPoints()
        texture:SetPoint("BOTTOMLEFT", self.picker, "BOTTOMLEFT", x, y)
        texture:SetSize(w,h)
        texture:SetColorTexture(.55, .82, 1, .2)
        texture:Show()
    end
    if self.db.showGrid then
        for x = step, width, step do line(x, 0, 1, height) end
        for y = step, height, step do line(0, y, width, 1) end
        line(width/2, 0, 2, height)
        line(0, height/2, width, 2)
    end
    for i = n+1, #self.grid do self.grid[i]:Hide() end
end

function Positions:StopEditing()
    if not self.editing then return end
    local placement = self.editing
    self.editing = nil
    self.onPickFinished = nil
    self.picker:UnregisterEvent("PLAYER_REGEN_DISABLED")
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
    self.picker:RegisterEvent("PLAYER_REGEN_DISABLED")
    self:DrawGrid()
    self.picker:Show()
    self.onChanged()
end

function Positions:Reset(only)
    self:StopEditing()
    if not only then
        self.db.groupX, self.db.groupY = nil, nil
        for _, spec in ipairs(addon.DisplayOptions) do
            if spec.page == "position" then self.db[spec.key] = spec.default end
        end
    end
    local defaults, scrollY = splitDevicePositions(self.db, { mode = "fixed", point = "BOTTOM",
        relativePoint = "BOTTOM", x = 0, y = 210 }, self.board)
    for _, placement in ipairs(self.ordered) do
        if not only or only == placement.kind then
            self.db[placement.kind.."Grouped"] = false
            local config = defaults[placement.kind]
            if config then self:Save(placement, config.point, config.relativePoint, config.x, config.y)
            else self:Save(placement, "BOTTOM", "BOTTOM", 0, scrollY) end
        end
    end
    self:Layout()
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

function addon.CreatePositions(frames, db, board, scrollLayout, onChanged, onFixed, onWheel)
    initializePositions(db, board)
    local positions = setmetatable({ placements = {}, ordered = {}, onChanged = onChanged, onFixed = onFixed, db = db }, Positions)
    positions.scrollLayout = scrollLayout
    positions.board = board
    for _, kind in ipairs(placementOrder) do
        addPlacement(positions, kind, frames[kind], db[keys[kind]])
    end

    local picker = CreateFrame("Frame", "InputMonitorPositionPicker", UIParent)
    positions.grid = {}
    table.insert(UISpecialFrames, "InputMonitorPositionPicker")
    picker:SetScript("OnHide", function()
        if positions.editing then positions:StopEditing() end
    end)
    picker:SetAllPoints(UIParent)
    picker:SetFrameStrata("TOOLTIP")
    picker:SetFrameLevel(10100)
    picker:EnableMouse(true)
    picker:EnableMouseWheel(true)
    picker:SetScript("OnEvent", function() positions:StopEditing() end)
    picker:SetScript("OnMouseWheel", function(_, delta) onWheel(delta) end)
    local hint = picker:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    hint:SetPoint("TOP", 0, -88)
    hint:SetText(L.pickHint)
    picker:SetScript("OnMouseDown", function(_, button)
        if not positions.editing or InCombatLockdown() then
            positions:StopEditing()
            return
        end
        if button == "LeftButton" then
            positions:SetCoordinates(positions.editing.kind, positions:PickerPoint())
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
