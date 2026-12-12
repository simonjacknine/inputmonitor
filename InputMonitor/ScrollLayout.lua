local _, addon = ...

-- Five lanes across the direction of travel. Wide captions occupy adjacent
-- lanes. Reserve the backdrop and the full wobble of a held key as well.
local COUNT, COLUMN, ROW = 5, 48, 30
local WOBBLE_X, WOBBLE_Y = 4, 1.5
local SPEED = 7 * 2 * math.pi
local DISTANCE = 96
local MIDDLE = (COUNT + 1) / 2

local Layout = {}
Layout.__index = Layout

function addon.CreateScrollLayout(layer, direction)
    local self = setmetatable({ layer = layer, load = {}, edge = {} }, Layout)
    local width, height = layer:GetSize()
    self.halfWidth, self.halfHeight = width / 2, height / 2
    self:SetDirection(direction)
    return self
end

function Layout:SetDirection(direction)
    self.direction = direction
    self.vertical = direction.x == 0
    for i = 1, COUNT do self.load[i] = 0 end
    self:ResetBounds()
    self.changed = true
end

-- Keep the reserved area stable throughout a burst. Grow it only when a
-- caption would leave the normal five lanes and their travel area.
function Layout:ResetBounds()
    local padding = self.vertical and 0 or (MIDDLE - 1) * ROW
    self.left = self.direction.x < 0 and DISTANCE or 0
    self.right = self.direction.x > 0 and DISTANCE or 0
    self.bottom = self.direction.y < 0 and DISTANCE or padding
    self.top = self.direction.y > 0 and DISTANCE or padding
    if self.expanded then self.changed, self.expanded = true, false end
end

local function extend(self, side, needed)
    if needed > self[side] then
        self[side] = math.ceil(needed / ROW) * ROW
        self.changed, self.expanded = true, true
    end
end

function Layout:Assign(entry)
    local step = self.vertical and COLUMN or ROW
    local cross = self.vertical and entry.width or entry.height
    local span = math.min(COUNT, math.ceil(cross / step))
    local first, bestLoad, bestCenter
    for start = 1, COUNT - span + 1 do
        local load = 0
        for i = start, start + span - 1 do load = math.max(load, self.load[i]) end
        local center = math.abs(start + (span - 1) / 2 - MIDDLE)
        if not first or load < bestLoad or (load == bestLoad and center < bestCenter) then
            first, bestLoad, bestCenter = start, load, center
        end
    end
    entry.first, entry.last = first, first + span - 1
    entry.cross = ((entry.first + entry.last) / 2 - MIDDLE) * step
    entry.depth = self.vertical and entry.height or entry.width
    entry.distance = 0
    for i = entry.first, entry.last do self.load[i] = self.load[i] + entry.depth end
end

function Layout:Add(entry, held)
    entry.width = math.ceil(entry.font:GetStringWidth()) + 14 + 2 + (held and 2 * WOBBLE_X or 0)
    entry.height = math.ceil(entry.font:GetStringHeight()) + 6 + 2 + (held and 2 * WOBBLE_Y or 0)
    self:Assign(entry)
end

function Layout:Remove(entry)
    for i = entry.first, entry.last do self.load[i] = self.load[i] - entry.depth end
end

function Layout:BeginFrame()
    for i = 1, COUNT do self.edge[i] = nil end
end

-- Place held previews first, then moving captions newest to oldest. A faster
-- caption can push an older one forward, but neither can slide backwards.
function Layout:Place(entry, progress, heldFor)
    local half = entry.depth / 2
    local distance = math.max(entry.distance, progress * DISTANCE)
    for i = entry.first, entry.last do
        if self.edge[i] then distance = math.max(distance, self.edge[i] + half) end
    end
    entry.distance = distance
    for i = entry.first, entry.last do self.edge[i] = distance + half end

    local x = self.vertical and entry.cross or self.direction.x * distance
    local y = self.vertical and self.direction.y * distance or entry.cross
    local w, h = entry.width / 2 - self.halfWidth, entry.height / 2 - self.halfHeight
    extend(self, "left", w - x)
    extend(self, "right", w + x)
    extend(self, "bottom", h - y)
    extend(self, "top", h + y)
    if heldFor then
        local phase = heldFor * SPEED
        x, y = x + WOBBLE_X * math.sin(phase), y + WOBBLE_Y * math.sin(phase * 2)
    end
    if entry.x ~= x or entry.y ~= y then
        entry.x, entry.y = x, y
        entry.font:ClearAllPoints()
        entry.font:SetPoint("CENTER", self.layer, "CENTER", x, y)
    end
    if entry.progress ~= progress then
        entry.progress = progress
        entry.font:SetAlpha(1 - progress)
        entry.backdrop:SetAlpha(1 - progress)
    end
end
