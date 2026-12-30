local _, addon = ...
local L = addon.L

-- Filter and name inputs by their binding tokens, independently of translated
-- legends, active controller art and which part of the keyboard is drawn.
addon.FilterDefaults = { keyboard="W A S D", mouse="M1 M2", controller="STICKS" }
local aliases = {
    LCTRL="CTRL", RCTRL="CTRL", STRG="CTRL", CONTROL="CTRL",
    LSHIFT="SHIFT", RSHIFT="SHIFT", UMSCHALT="SHIFT", MAJ="SHIFT",
    LALT="ALT", RALT="ALT", LMETA="META", RMETA="META", WIN="META",
    LEERTASTE="SPACE", SPACEBAR="SPACE", ESC="ESCAPE",
    LEFTBUTTON="M1", RIGHTBUTTON="M2", MIDDLEBUTTON="M3",
    MOUSEWHEELUP="WHEELUP", MOUSEWHEELDOWN="WHEELDOWN",
    ["+"]="PLUS", [";"]="SEMICOLON", [","]="COMMA",
}
local order = { CTRL=1, SHIFT=2, ALT=3, META=4 }
local modifierNames = { CTRL=L.ctrl:upper(), SHIFT=L.shift, ALT="Alt", META="Win" }
local keyLabels = {
    LSHIFT = L.shift .. " L", RSHIFT = L.shift .. " R", SHIFT = L.shift,
    LCTRL = L.ctrl .. " L", RCTRL = L.ctrl .. " R", CTRL = L.ctrl,
    LALT = "Alt L", ALT = "Alt",
    LMETA = "Win L", RMETA = "Win R", META = "Win",
    SPACE = L.space, ESCAPE = "Esc", BACKSPACE = L.backspace,
    UP = L.up, DOWN = L.down, LEFT = L.left, RIGHT = L.right,
}
local mouseLabels = {
    M1=L.mouseLeft, M2=L.mouseRight, M3=L.mouseMiddle,
    WHEELUP=L.wheelUp, WHEELDOWN=L.wheelDown,
}

local function token(key)
    key = key:upper()
    if aliases[key] then return aliases[key] end
    local button = key:match("^BUTTON(%d+)$")
    if button then return "M"..button end
    return addon.GamepadBinding(key):upper()
end

addon.InputToken = token

local function tokenOrder(a, b)
    local x,y = order[a] or 5, order[b] or 5
    if x == y then return a < b end
    return x < y
end

local padKeys = {}
for key in ([[PADBACK PADFORWARD PADSYSTEM PADSOCIAL PADLSHOULDER PADRSHOULDER PADLTRIGGER PADRTRIGGER
    PADLSTICK PADRSTICK PADDUP PADDDOWN PADDLEFT PADDRIGHT LSTICKLEFT LSTICKRIGHT LSTICKUP LSTICKDOWN
    RSTICKLEFT RSTICKRIGHT RSTICKUP RSTICKDOWN]]):gmatch("%S+") do padKeys[key]=true end

local function validToken(key, device)
    if #key > 32 or key:find("[%c%s|+]") then return false end
    local mouse = mouseLabels[key] or key:match("^M[1-9]%d?$")
    local pad = padKeys[key] or key:match("^PAD[1-9]%d?$") or key:match("^PADBUTTON[1-9]%d?$")
        or key:match("^PADPADDLE[1-9]%d?$")
    if device == "mouse" then return mouse end
    if device == "controller" then return pad or key == "STICKS" end
    if device == "keyboard" and (mouse or pad) then return false end
    if key == "STICKS" then return false end
    return mouse or pad or addon.IsKeyboardKey(key)
end

function addon.ParseFilterKeys(device, text, repair)
    if type(text) ~= "string" or #text > 512 then return end
    local list, selected = {}, {}
    for word in text:gmatch("%S+") do
        local key = token(word)
        if not validToken(key, device) then
            if not repair then return end
        elseif not selected[key] then
            list[#list+1], selected[key] = key, true
        end
    end
    if #list == 0 then return end
    return table.concat(list, " "), selected
end

function addon.ParseShortcut(text)
    if type(text) ~= "string" or #text > 128 then return end
    local keys, seen = {}, {}
    for part in (text.."+"):gmatch("([^+]*)%+") do
        local key = token(part:match("^%s*(.-)%s*$"))
        if key == "" or seen[key] or not validToken(key) then return end
        keys[#keys+1], seen[key] = key, true
    end
    if #keys == 0 or #keys > 8 then return end
    table.sort(keys, tokenOrder)
    return table.concat(keys, "+")
end

function addon.PlainCaption(text)
    if type(text) ~= "string" or text:find("[%c|]") then return end
    text = text:match("^%s*(.-)%s*$")
    -- Count UTF-8 start bytes so localized labels get the same length limit.
    local _, letters = text:gsub("[^\128-\191]", "")
    if letters > 0 and letters <= 40 and #text <= 160 then return text end
end

function addon.InitCaptions(db)
    for device, default in pairs(addon.FilterDefaults) do
        local field = device.."FilterKeys"
        local keys = addon.ParseFilterKeys(device, db[field], true)
        local filter = device.."Filter"
        if not keys and db[field]~=nil and (db[filter]=="include" or db[filter]=="exclude") then
            db[filter]="none"
        end
        db[field] = keys or default
    end
    local labels = {}
    if type(db.captionLabels) == "table" then
        for key, name in pairs(db.captionLabels) do
            local normalized = addon.ParseShortcut(key)
            if normalized then labels[normalized] = addon.PlainCaption(name) end
        end
    end
    db.captionLabels = labels
end

local Stream = {}
Stream.__index = Stream

function addon.CreateCaptionStream(db, board, output, recycle)
    local self = setmetatable({
        db=db, board=board, output=output, recycle=recycle, filters={},
        held={keyboard={}, mouse={}, controller={}}, pending={},
    }, Stream)
    self:RefreshFilters()
    return self
end

function Stream:RefreshFilters()
    for device in pairs(addon.FilterDefaults) do
        local _, selected = addon.ParseFilterKeys(device, self.db[device.."FilterKeys"])
        self.filters[device] = selected
    end
end

local function displayLabel(board, device, id, key, fallback)
    if device == "mouse" then
        return mouseLabels[key] or key:gsub("^M(%d+)$", L.button.." %1")
    elseif device == "controller" then
        if id:find("Stick",1,true) then return fallback end
        return board:GetLabel(device, id) or fallback
    end
    if keyLabels[id] then return keyLabels[id] end
    if id:match("^%u[%u%d_]+$") and not id:match("^NUMPAD") then
        return board:GetLabel(device, id) or fallback
    end
    return fallback
end

function Stream:Format(keys, label)
    local mode = self.db.captionLabelMode
    local name = self.db.captionLabels[keys]
    if not name or mode == "keys" then return label end
    if mode == "name" then return name end
    return label.." · "..name
end

function Stream:RefreshLabel(input)
    local label = displayLabel(self.board, input.device, input.id, input.key, input.fallback)
    input.label = input.modifier and input.id ~= "RALT" and modifierNames[input.key] or label
    input.singleLabel = self:Format(input.key, label)
end

function Stream:DropPreview(input)
    if input.preview then
        self.recycle(input.preview)
        input.preview = nil
    end
end

local function chordOrder(a,b)
    if a.rank ~= b.rank then return a.rank < b.rank end
    return a.label < b.label
end

function Stream:Emit(members)
    table.sort(members, chordOrder)
    local labels, keys, identities, sources = {}, {}, {}, {}
    for i, member in ipairs(members) do
        self:DropPreview(member)
        sources[member.device] = true
        labels[i], keys[i], identities[i] = member.label, member.key, member.identity
    end
    table.sort(keys, tokenOrder)
    table.sort(identities)
    local label = self:Format(table.concat(keys,"+"), table.concat(labels," + "))
    self.output(members[1].device, label, table.concat(identities,"\031"), sources)
end

function Stream:AllowSingle(input)
    return self.db.captionMode ~= "chords" and not (self.db.captionMode == "modifiers" and input.modifier)
end

-- Return the reason for an immediate exclusion to the optional diagnostics.
function Stream:Press(device, id, fallback, momentary)
    local rule = self.db[device.."Filter"]
    if rule == "none" then return "none" end
    local key = token(id)
    local analog = device == "controller" and id:find("Stick",1,true) ~= nil
    if rule ~= "all" then
        local selected = self.filters[device]
        local match = selected[key] or (analog and selected.STICKS)
        if (rule == "include" and not match) or (rule == "exclude" and match) then return rule end
    end
    local modifier = device == "keyboard" and order[key]
    local input = {
        device=device, id=id, key=key, fallback=fallback or id, modifier=modifier,
        identity=device..":"..id, rank=modifier or (device=="keyboard" and 5 or device=="mouse" and 6 or 7),
    }
    self:RefreshLabel(input)
    if not momentary and not analog then
        input.started = GetTime()
        self.held[device][id] = input
    end
    if not self.db.combinations or analog then
        if not self:AllowSingle(input) then return "mode" end
        input.shownOnPress = true
        self.output(device, input.singleLabel, input.identity, nil, not analog and not momentary and input or nil)
        return
    end

    local members = {}
    if momentary or self.db.captionMode == "modifiers" then
        -- Movement held before a modifier cannot become its action key.
        if modifier then return end
        for _, held in pairs(self.held.keyboard) do
            if held.modifier then members[#members+1] = held end
        end
        members[#members+1] = input
    else
        for _, held in pairs(self.held) do
            for _, member in pairs(held) do members[#members+1] = member end
        end
    end
    if #members < 2 then
        if momentary then
            if not self:AllowSingle(input) then return "mode" end
            self.output(device, input.singleLabel, input.identity)
        end
        return
    end
    for _, member in ipairs(members) do member.combined = true end
    if momentary then
        self:Emit(members)
    elseif self.db.captionMode == "modifiers" then
        self.pending[#self.pending+1] = members
    else
        -- The original mode snapshots all held inputs until the first release.
        self.pending[1] = members
    end
end

function Stream:Release(device, id)
    local input = self.held[device][id]
    if not input then return end
    self.held[device][id] = nil
    local hadPreview = input.preview ~= nil
    self:DropPreview(input)
    local i = 1
    while i <= #self.pending do
        local members = self.pending[i]
        for _, member in ipairs(members) do
            if member == input then
                self:Emit(table.remove(self.pending, i))
                break
            end
        end
        if members == self.pending[i] then i = i+1 end
    end
    if not input.combined and (not input.shownOnPress or hadPreview) and self:AllowSingle(input) then
        self.output(device, input.singleLabel, input.identity)
    end
end

function Stream:CancelChords()
    for _, members in ipairs(self.pending) do
        for _, input in ipairs(members) do input.combined = nil end
    end
    self.pending = {}
end

function Stream:Clear(device)
    for i = #self.pending, 1, -1 do
        for _, member in ipairs(self.pending[i]) do
            if not device or member.device == device then
                table.remove(self.pending, i)
                break
            end
        end
    end
    for source, inputs in pairs(self.held) do
        if not device or source == device then
            for id, input in pairs(inputs) do
                self:DropPreview(input)
                inputs[id] = nil
            end
        end
    end
end
