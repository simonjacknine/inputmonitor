local _, addon = ...
local Sessions = {}
Sessions.__index = Sessions

local sources = {keyboard="showKeyboard", mouse="showMouse", controller="showController"}
local MAX_SAVES = 20

local function totals()
    local result = {chords=0}
    for device in pairs(sources) do
        result[device] = {count=0, completed=0, hold=0, seconds=0}
    end
    return result
end

-- This is the entire persistent format. Never serialize the working state,
-- which also contains key frequencies, unfinished presses and chord names.
local function summary(data)
    local result = totals()
    if type(data) ~= "table" or type(data.date) ~= "string" or #data.date > 24
        or not data.date:match("^[%d%-%s:]+$") then return end
    result.date = data.date
    local function valid(n)
        return type(n)=="number" and n>=0 and n<math.huge
    end
    if not valid(data.chords) then return end
    result.chords = data.chords
    for device in pairs(sources) do
        local row = data[device]
        if type(row) ~= "table" then return end
        for key in pairs(result[device]) do
            if not valid(row[key]) then return end
            result[device][key] = row[key]
        end
        if row.completed > row.count then return end
    end
    return result
end

local function persist(self)
    -- Older installations may have more than 20 valid saves. Only the
    -- first 20 participate in comparisons. Keep the rest until confirmed.
    local archive = self.saved
    if #self.overflow>0 then
        archive = {unpack(self.saved)}
        for _,item in ipairs(self.overflow) do archive[#archive+1]=item end
    end
    InputMonitorSessions = #archive > 0 and archive or nil
end

function addon.CreateSessions(db, board, changed)
    local self = setmetatable({
        db=db, board=board, changed=changed, saved={}, overflow={}, since={}, limit=MAX_SAVES,
        running=false, focused=false, connected=false, heat=false,
    }, Sessions)
    if type(InputMonitorSessions) == "table" then
        for _, entry in ipairs(InputMonitorSessions) do
            local item = summary(entry)
            if item then
                -- Entries are stored newest first. Invalid rows do not use a slot.
                local list = #self.saved < MAX_SAVES and self.saved or self.overflow
                list[#list+1] = item
            end
        end
    end
    persist(self)
    self:Reset()
    return self
end

function Sessions:Listening()
    return self.running or self.training ~= nil
end

-- Accumulate enabled time on transitions, including intervals with no events.
-- Controller time starts only when WoW reports an active mapped device.
function Sessions:Sync()
    local now = GetTime()
    for device, field in pairs(sources) do
        local enabled = self.running and not self.focused and self.db[field]
            and (device ~= "controller" or self.connected)
        local started = self.since[device]
        if started and not enabled then
            local row = self.live[device]
            row.seconds = row.seconds + now - started
            self.since[device] = nil
        elseif enabled and not started then
            self.since[device] = now
        end
    end
end

function Sessions:Report()
    local now, report = GetTime(), totals()
    report.chords = self.live.chords
    for device in pairs(sources) do
        local row = report[device]
        for field in pairs(row) do row[field] = self.live[device][field] end
        if self.since[device] then row.seconds = row.seconds + now - self.since[device] end
    end
    return report
end

function Sessions:CancelHeld()
    self.held = {keyboard={},mouse={},controller={}}
    self.pending = nil
end

function Sessions:Focus(focused)
    if self.focused == focused then return end
    self.focused = focused
    if focused then self:CancelHeld() end
    if self.training then self.training:ClearAttempt() end
    self:UpdateIndicator()
    self:Sync()
end

function Sessions:Forget(device)
    if next(self.held[device]) then
        self.held[device] = {}
        self.pending = nil
    end
    if self.training then self.training:Forget(device) end
    if device == "controller" then self.connected = false end
    self:Sync()
end

function Sessions:Connect()
    if self.connected then return end
    self.connected = true
    self:Sync()
end

function Sessions:SetRunning(on)
    if on == self.running or (on and self.db.hidden) then return end
    self.running = on
    self.focused = GetCurrentKeyBoardFocus() ~= nil
    self:CancelHeld()
    if not on and self.dirty then self:SetHeat(true) end
    self:Sync()
    self:UpdateIndicator()
    self.changed()
end

function Sessions:SetHeat(on)
    self.heat = on
    self.board:SetHeatmap(on and self.keys or nil)
    self.dirty = nil
end

function Sessions:UpdateHeat(now)
    if self.dirty and now >= (self.nextPaint or 0) then
        self.board:SetHeatmap(self.keys)
        self.nextPaint, self.dirty = now+.1, nil
    end
end

function Sessions:Reset()
    self:SetRunning(false)
    self:CancelHeld()
    self.live, self.keys, self.combos = totals(), {}, {}
    self.unsaved, self.top = false, nil
    self.previous = nil
    if self.heat then self:SetHeat(true) end
end

function Sessions:Save()
    if not self.unsaved or #self.saved >= MAX_SAVES then return false end
    self:SetRunning(false)
    local data = self:Report()
    data.date = date("%Y-%m-%d %H:%M")
    local snapshot = summary(data)
    if not snapshot then return false end
    table.insert(self.saved, 1, snapshot)
    self.unsaved = false
    persist(self)
    return true
end

function Sessions:Delete(index)
    if not (index and self.saved[index]) then return end
    table.remove(self.saved,index)
    if #self.overflow>0 then self.saved[MAX_SAVES]=table.remove(self.overflow,1) end
    persist(self)
end

function Sessions:TrimArchive()
    self.overflow = {}
    persist(self)
end

function Sessions:DeleteAll()
    self:Reset()
    self.saved = {}
    self:TrimArchive()
end

-- Resolve a shortcut only at the first release after a new press. This
-- counts Ctrl+Shift+Q once without also counting its Ctrl+Shift prefix.
local function chord(held)
    local first, keys, seen
    for _, inputs in pairs(held) do
        for _, press in pairs(inputs) do
            local key = press.token
            if not first then
                first = key
            elseif key ~= first then
                if not keys then keys, seen = {first}, {} end
                if not seen[key] then
                    keys[#keys+1] = key
                    seen[key] = true
                end
            end
        end
    end
    if keys then return addon.ParseShortcut(table.concat(keys,"+")) end
end

local function mouseOver(panel)
    return panel and panel:IsVisible() and panel.IsMouseOver and panel:IsMouseOver()
end

function Sessions:Press(device, id, momentary)
    if self.focused or momentary or (device=="controller" and id:find("Stick",1,true)) then return end
    if device=="mouse" and (id=="LeftButton" or id=="RightButton" or id=="Button1" or id=="Button2")
        and (mouseOver(self.panel) or mouseOver(self.trainer) or mouseOver(self.indicator)
        or mouseOver(SettingsPanel) or mouseOver(InputMonitorDiagnostics) or mouseOver(InputMonitorPreview)) then return end
    local token = addon.InputToken(id)
    if self.training then self.training:Press(device,id,token) end
    if not self.since[device] or self.held[device][id] then return end
    local row = self.live[device]
    row.count = row.count + 1
    self.unsaved = true
    self.held[device][id] = {started=GetTime(), token=token}
    self.pending = true
    if device=="keyboard" then
        self.keys[id] = (self.keys[id] or 0)+1
        self.dirty = self.heat
    end
end

function Sessions:Release(device, id)
    if self.focused then return end
    if self.training then self.training:Release(device,id) end
    local press = self.held[device][id]
    if not press then return end
    local shortcut = self.pending and chord(self.held)
    self.pending = nil
    self.held[device][id] = nil
    local row = self.live[device]
    row.completed = row.completed+1
    row.hold = row.hold + GetTime() - press.started
    if shortcut then
        self.combos[shortcut] = (self.combos[shortcut] or 0)+1
        self.live.chords = self.live.chords+1
        self.top = nil
    end
end

function Sessions:Top()
    if not self.top then
        local top = {}
        for key,count in pairs(self.combos) do
            local i = 1
            while top[i] and (top[i].count>count or (top[i].count==count and top[i].key<key)) do i=i+1 end
            if i<=3 then
                table.insert(top,i,{key=key,count=count})
                top[4] = nil
            end
        end
        self.top = top
    end
    return self.top
end

function Sessions:PauseTools()
    addon.CloseTool(self.panel)
    addon.CloseTool(self.trainer)
    self:SetRunning(false)
    if self.heat then self:SetHeat(false) end
end

function Sessions:LeaveProfile()
    self:PauseTools()
    -- Keep only unsaved totals for an explicit handover. Never carry key
    -- frequencies, names of shortcuts or partially pressed keys across.
    local previous = self.unsaved and self:Report() or self.previous
    self:Reset()
    self.previous = previous
end

function Sessions:UpdateIndicator()
    if self.running and not self.indicator then
        self.indicator = addon.CreateRecordingButton(self)
    end
    if self.indicator then self.indicator:SetShown(self.running and not self.focused) end
    if self.training then self.training.notice:SetShown(self.running) end
end
