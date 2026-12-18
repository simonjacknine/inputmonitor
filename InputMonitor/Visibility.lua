local _, addon = ...
local Visibility = {}
Visibility.__index = Visibility

local function allows(rule, condition)
    if rule == "any" then return true end
    if issecretvalue and issecretvalue(condition) then return false end
    if rule == "hide" then return not condition end
    return not not condition
end

local function contextAllowed(db, focused)
    if not allows(db.chatRule, focused) then return false end
    if db.combatRule ~= "any" and not allows(db.combatRule, InCombatLockdown()) then return false end
    if db.afkRule ~= "any" and not allows(db.afkRule, UnitIsAFK and UnitIsAFK("player")) then return false end
    if db.instanceRule ~= "any" or db.battlegroundRule ~= "any" then
        local inside, zone
        if IsInInstance then inside, zone = IsInInstance() end
        if issecretvalue and issecretvalue(zone) then return false end
        if not allows(db.instanceRule, inside) or not allows(db.battlegroundRule, zone == "pvp") then return false end
    end
    return true
end

function addon.CreateVisibility(db, tracked)
    return setmetatable({db=db, tracked=tracked, times={}, visible={}, allowed=true, started=GetTime()}, Visibility)
end

function Visibility:Configure()
    local db = self.db
    self.dynamic = db.idleSeconds > 0 or db.combatRule ~= "any" or db.chatRule ~= "any"
        or db.instanceRule ~= "any" or db.battlegroundRule ~= "any" or db.afkRule ~= "any"
        or db.keyboardVisibility ~= "always" or db.mouseVisibility ~= "always" or db.controllerVisibility ~= "always"
    self:Update(GetTime(), GetCurrentKeyBoardFocus() ~= nil, nil, true)
end

function Visibility:Forget(device)
    self.times[device] = nil
    if self.last == device then self.last = nil end
end

function Visibility:Released(device)
    if self.times[device] then self.times[device] = GetTime() end
end

function Visibility:Connected(active)
    if self.db.controllerVisibility ~= "connected" then return end
    if active then
        self.connected, self.checkAt = true, nil
    elseif not self.checkAt or GetTime() >= self.checkAt then
        local ids = C_GamePad and C_GamePad.GetAllDeviceIDs and C_GamePad.GetAllDeviceIDs()
        self.connected = ids and #ids > 0 or false
        self.checkAt = GetTime() + .25
    end
end

-- Keep listening while the diagrams sleep. An input may arrive before the
-- next OnUpdate, so wake both the diagram and the caption layer synchronously.
function Visibility:Update(now, focused, pressed, force)
    if not self.dynamic and not force then return false end
    local db = self.db
    local allowed = contextAllowed(db, focused)
    if allowed and pressed then
        self.last, self.times[pressed] = pressed, now
    end
    local changed = false
    local newest = self.started
    for device, inputs in pairs(self.tracked) do
        if not allowed then self:Forget(device) end
        local rule = db[device.."Visibility"]
        local time = self.times[device]
        local held = time and next(inputs)
        if time then newest = math.max(newest, held and now or time) end
        local active = time and (held or now-time < db.activityDelay)
        local visible = rule == "always" or (rule == "connected" and self.connected)
            or (rule == "active" and active) or (rule == "last" and self.last == device and active)
        visible = not not visible
        if self.visible[device] ~= visible then
            self.visible[device], changed = visible, true
        end
    end
    if db.idleSeconds > 0 and now-newest >= db.idleSeconds then allowed = false end
    if allowed ~= self.allowed then self.allowed, changed = allowed, true end
    return changed
end
