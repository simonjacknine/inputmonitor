local _, addon = ...

local GAP, KEY, PITCH = 2, 19, 21
local GLOW_TIME = 0.16
local IDLE = { 0.12, 0.18, 0.26, 0.92 }
local ACTIVE = { 0.24, 0.82, 1, 1 }
local DEFAULT_LEGEND = { 0.77, 0.86, 0.95 }
local arrowAngles = { Up = 0, Down = math.pi, Left = math.pi / 2, Right = -math.pi / 2 }
local arrowLabels = { Up = "^", Down = "v", Left = "<", Right = ">" }
local dimensions = {
    keyboard = { 486, 141 }, mouse = { 117, 141 }, controller = { 284, 123 },
}
addon.DeviceDimensions = dimensions
local keyboardLayouts = {
    us = {
        first = "` 1 2 3 4 5 6 7 8 9 0 - =",
        top = "Q W E R T Y U I O P [ ]", home = "A S D F G H J K L ; '",
        bottom = "Z X C V B N M , . /", ansi = true, extra = "\\",
    },
    de = {
        physical = { ["`"]="^", ["-"]="ß", ["="]="´", ["["]="Ü", ["]"]="+", ["\\"]="#",
            [";"]="Ö", ["'"]="Ä", ["/"]="-" },
        first = "^ 1 2 3 4 5 6 7 8 9 0 ß ´",
        top = "Q W E R T Z U I O P Ü +", home = "A S D F G H J K L Ö Ä",
        bottom = "Y X C V B N M , . -", extra = "#",
        aliases = { ["ü"] = "Ü", ["ö"] = "Ö", ["ä"] = "Ä", ["ẞ"] = "ß" },
    },
    fr = {
        physical = { ["`"]="²", ["-"]=")", ["="]="=", ["["]="^", ["]"]="$", ["\\"]="*",
            [";"]="M", ["'"]="Ù", [","]=";", ["."]=":", ["/"]="!" },
        first = "² 1:&|1 2:É|2 3:\"|3 4:'|4 5:(|5 6:-|6 7:È|7 8:_|8 9:Ç|9 0:À|0 ) =",
        top = "A Z E R T Y U I O P ^ $", home = "Q S D F G H J K L M Ù",
        bottom = "W X C V B N , ; : !", extra = "*",
        aliases = { ["&"] = "1", ["é"] = "2", ["É"] = "2", ['"'] = "3", ["'"] = "4",
            ["("] = "5", ["-"] = "6", ["è"] = "7", ["È"] = "7", ["_"] = "8",
            ["ç"] = "9", ["Ç"] = "9", ["à"] = "0", ["À"] = "0", ["ù"] = "Ù", ["°"] = ")", ["+"] = "=" },
    },
    es = {
        physical = { ["`"]="º", ["-"]="'", ["="]="¡", ["["]="`", ["]"]="+", ["\\"]="Ç",
            [";"]="Ñ", ["'"]="´", ["/"]="-" },
        first = "º 1 2 3 4 5 6 7 8 9 0 ' ¡",
        top = "Q W E R T Y U I O P ` +", home = "A S D F G H J K L Ñ ´",
        bottom = "Z X C V B N M , . -", extra = "Ç",
        aliases = { ["ñ"] = "Ñ", ["ç"] = "Ç" },
    },
}
local translatedKeys = {
    us = { LCTRL = "Ctrl", RCTRL = "Ctrl", CAPSLOCK = "Caps", SPACE = "Space", ENTER = "Enter" },
    de = { LCTRL = "Strg", RCTRL = "Strg", CAPSLOCK = "Fest", SPACE = "Leer", ENTER = "Enter", DELETE = "Entf" },
    fr = { LCTRL = "Ctrl", RCTRL = "Ctrl", CAPSLOCK = "Verr", SPACE = "Espace", ENTER = "Entrée", DELETE = "Suppr" },
    es = { LCTRL = "Ctrl", RCTRL = "Ctrl", CAPSLOCK = "Bloq", SPACE = "Espacio", ENTER = "Intro", DELETE = "Supr" },
}
local keyAliases = {
    SHIFT = "LSHIFT", CTRL = "LCTRL", ALT = "LALT", META = "LMETA",
    LWIN = "LMETA", RWIN = "RMETA", COMMAND = "LMETA", ESC = "ESCAPE",
    RETURN = "ENTER", PGUP = "PAGEUP", PGDN = "PAGEDOWN",
    SNAPSHOT = "PRINTSCREEN", MENU = "APP", APPLICATION = "APP",
    MINUS = "-", EQUALS = "=", EQUAL = "=", COMMA = ",", PERIOD = ".",
    DOT = ".", SLASH = "/", SEMICOLON = ";", APOSTROPHE = "'", QUOTE = "'",
    LBRACKET = "[", RBRACKET = "]", LEFTBRACKET = "[", RIGHTBRACKET = "]",
    BACKSLASH = "\\", GRAVE = "`", TILDE = "`",
    OEM_102 = "<", NONUSBACKSLASH = "<",
    NUMPADDECIMAL = "NUMPADPERIOD", NUMPADDEL = "NUMPADPERIOD",
    NUMPADADD = "NUMPADPLUS", NUMPADSUBTRACT = "NUMPADMINUS",
}
-- Profile cleanup runs before any keyboard frames exist. Accept key names
-- across layouts, including local keycaps and the client's physical aliases.
local namedKeys={}
for key in ([[ESCAPE BACKSPACE TAB CAPSLOCK ENTER SPACE APP LCTRL RCTRL LSHIFT RSHIFT LALT RALT LMETA RMETA
    PRINTSCREEN SCROLLLOCK PAUSE INSERT HOME PAGEUP DELETE END PAGEDOWN UP LEFT DOWN RIGHT NUMLOCK
    NUMPADDIVIDE NUMPADMULTIPLY NUMPADMINUS NUMPADPLUS NUMPADENTER NUMPADPERIOD
    NONCONVERT CONVERT KANA HANGUL HANJA PLUS]]):gmatch("%S+") do namedKeys[key]=true end
for i=1,24 do namedKeys["F"..i]=true end

function addon.IsKeyboardKey(key)
    key=key:upper():gsub("^KEY_", ""):gsub("^VK_", "")
    return namedKeys[key] or keyAliases[key] or key:match("^NUMPAD%d$") or key:match("^OEM_[1-8]$")
        or (#key==1 and not key:find("[%s%c]"))
        or (#key<=4 and key:match("^[\194-\244][\128-\191]+$"))
end

function addon.CleanCustomKeys(text)
    if type(text)~="string" or #text>512 then return end
    local keys={}
    for key in text:gmatch("%S+") do
        if addon.IsKeyboardKey(key) then keys[#keys+1]=key end
    end
    if #keys>0 then return table.concat(keys," ") end
end

local mouseAliases = {
    LEFTBUTTON = "BUTTON1", RIGHTBUTTON = "BUTTON2", MIDDLEBUTTON = "BUTTON3",
    MOUSEWHEELUP = "WHEELUP", MOUSEWHEELDOWN = "WHEELDOWN",
}
local controllerAliases = {
    PADTOUCHPAD = "PAD6",
    PADLSTICKUP = "LStickUp", PADLSTICKDOWN = "LStickDown",
    PADLSTICKLEFT = "LStickLeft", PADLSTICKRIGHT = "LStickRight",
    PADRSTICKUP = "RStickUp", PADRSTICKDOWN = "RStickDown",
    PADRSTICKLEFT = "RStickLeft", PADRSTICKRIGHT = "RStickRight",
}
function addon.GamepadBinding(id)
    return controllerAliases[id] or id
end

local function anchor(frame, parent, x, y, width, height)
    frame:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    frame:SetSize(width, height)
end

local function plate(parent, x, y, width, height)
    local frame = CreateFrame("Frame", nil, parent)
    anchor(frame, parent, x, y, width, height)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(0.055, 0.08, 0.12, 0.9)
    frame.surface = texture
    return frame
end

local BLACK, WHITE = {0, 0, 0}, {1, 1, 1}
local function linear(channel)
    if channel <= 0.04045 then return channel / 12.92 end
    return ((channel + 0.055) / 1.055) ^ 2.4
end

local function contrastingLegend(r, g, b)
    -- Choose the higher contrast ratio against the highlight in linear sRGB.
    local luminance = 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    return (luminance + 0.05) ^ 2 > 0.0525 and BLACK or WHITE
end

local function paintCell(cell)
    local lit = cell.lit
    local legend = lit and (cell.activeLegend or BLACK) or cell.heatLegend or cell.legend or DEFAULT_LEGEND
    cell.fill:SetVertexColor(unpack(lit and (cell.highlight or ACTIVE) or cell.heat or cell.idle or IDLE))
    cell.label:SetTextColor(unpack(legend))
    if cell.secondary then cell.secondary:SetTextColor(unpack(legend)) end
    if cell.arrow then cell.arrow:SetVertexColor(unpack(legend)) end
end

local function setLit(cell, lit)
    if cell.lit == lit then return end
    cell.lit = lit
    paintCell(cell)
    if cell.art then cell.art:SetAtlas(cell.atlas .. (lit and "-pressed" or "-normal"), false) end
    if not lit and cell.effectTexture then cell.effectTexture:Hide() end
end

local function addCell(section, id, label, x, y, width, height)
    local cell = section.recycled and table.remove(section.recycled)
    if cell then
        cell.heat, cell.heatLegend, cell.frequency = nil, nil, nil
        cell.frame:ClearAllPoints()
        cell.label:ClearAllPoints()
        if cell.secondary then cell.secondary:Hide() end
        cell.frame:Show()
    else
        cell = { frame = CreateFrame("Frame", nil, section.frame) }
        cell.fill = cell.frame:CreateTexture(nil, "ARTWORK")
        cell.fill:SetAllPoints()
        cell.fill:SetColorTexture(1, 1, 1, 1)
        cell.label = cell.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    end
    cell.x, cell.y, cell.baseWidth, cell.baseHeight = x, y, width, height
    cell.text, cell.width, cell.height, cell.accent = label, width, height, nil
    anchor(cell.frame, section.frame, x, y, width, height)
    cell.label:SetPoint("CENTER")
    cell.label:SetWidth(width - 1)
    cell.label:SetWordWrap(false)
    local angle = arrowAngles[label]
    if angle and not addon.HasAtlas("editmode-up-arrow") then
        label = arrowLabels[label]
        angle = nil
    end
    cell.label:SetText(label)
    cell.label:SetAlpha(angle and 0 or 1)
    if angle then
        if not cell.arrow then
            cell.arrow = cell.frame:CreateTexture(nil, "OVERLAY", nil, 1)
            cell.arrow:SetPoint("CENTER")
            cell.arrow:SetSize(12, 9)
            cell.arrow:SetAtlas("editmode-up-arrow", false)
        end
        cell.arrow:SetRotation(angle)
        cell.arrow:Show()
    elseif cell.arrow then
        cell.arrow:Hide()
    end
    setLit(cell, false)
    section.cells[id] = cell
    return cell
end

local function newSection(parent, x, y, width, height)
    return { frame = plate(parent, x, y, width, height), width = width, height = height, cells = {}, active = {} }
end

local function countryRows(section, layout)
    local function split(row)
        local keys = {}
        for key in row:gmatch("%S+") do keys[#keys + 1] = key end
        return keys
    end

    for key, alias in pairs(layout.aliases or {}) do section.aliases[key] = alias end
    local physicalAliases = {}
    local ansi = layout.form == "ansi" or layout.form == "hangul"
    local jis = layout.form == "jis"
    local dual = layout.form == "dual" or layout.form == "hangul"
    local rows = {
        split("ESCAPE F1 F2 F3 F4 F5 F6 F7 F8 F9 F10 F11 F12"),
        split(layout.first), split(layout.top), split(layout.home), split(layout.bottom),
    }
    local fallbackRows = {
        "", "` 1 2 3 4 5 6 7 8 9 0 - =", "Q W E R T Y U I O P [ ]", "A S D F G H J K L ; '",
        "Z X C V B N M , . /",
    }
    local defaultLabels = { ESCAPE = "Esc", CAPSLOCK = "Caps", TAB = "Tab", BACKSPACE = "Bksp", ENTER = "Ent",
        LSHIFT = "Shift", RSHIFT = "Shift", LCTRL = "Ctrl", RCTRL = "Ctrl", LMETA = "Win", RMETA = "Win",
        LALT = "Alt", RALT = "AltGr", APP = "Menu", SPACE = "Space" }
    local function rowAt(row, y, fallback)
        local x = 8
        for i, key in ipairs(row) do
            local id, label, units, height
            if type(key) == "table" then
                id, label, units, height = unpack(key)
            else
                id, label, units = key, defaultLabels[key] or key, 1
            end
            local w = units * PITCH
            local cell = addCell(section, id, label, x, y, w - GAP, height or KEY)
            cell.accent = y == 8 or defaultLabels[id] ~= nil
            if fallback and fallback[i] and fallback[i] ~= id then
                local alias = fallback[i]
                if dual or (#alias == 1 and not alias:match("%w")) then
                    if physicalAliases[alias] == nil then physicalAliases[alias] = id end
                end
                if dual and alias:match("^%a$") then
                    if not cell.secondary then
                        cell.secondary = cell.frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                        cell.secondary:SetPoint("BOTTOMRIGHT", -1, 0)
                        cell.secondary:SetAlpha(0.65)
                    end
                    cell.secondary:SetText(alias)
                    cell.secondary:Show()
                    cell.label:ClearAllPoints()
                    cell.label:SetPoint("TOPLEFT", 1, 0)
                end
            end
            x = x + w
        end
    end

    for i, row in ipairs(rows) do
        local fallback = split(fallbackRows[i])
        if i == 2 then
            if layout.form == "czech" then
                for j = 2, 11 do
                    local symbol, digit = row[j], tostring((j - 1) % 10)
                    row[j] = { symbol, symbol .. " " .. digit, 1 }
                    section.aliases[digit] = symbol
                end
            end
            row[#row + 1] = { "BACKSPACE", jis and "BS" or "Bksp", jis and 1 or 2 }
        elseif i == 3 then
            table.insert(row, 1, { "TAB", "Tab", 1.5 })
            table.insert(fallback, 1, "TAB")
            row[#row + 1] = ansi and { layout.extra, layout.extra, 1.5 } or { "ENTER", "Ent", 1.5, 40 }
        elseif i == 4 then
            table.insert(row, 1, { "CAPSLOCK", "Caps", 1.75 })
            table.insert(fallback, 1, "CAPSLOCK")
            row[#row + 1] = ansi and { "ENTER", "Enter", 2.25 } or { layout.extra, layout.extra, 0.75 }
        elseif i == 5 then
            local iso = layout.isoKey ~= nil
            local rightShift = 12.75 - #row
            if iso then
                table.insert(row, 1, { "OEM_102", layout.isoKey, 1 })
                table.insert(fallback, 1, "OEM_102")
                if not section.aliases[layout.isoKey] then section.aliases[layout.isoKey] = "OEM_102" end
            end
            table.insert(row, 1, { "LSHIFT", "Shift", iso and 1.25 or 2.25 })
            table.insert(fallback, 1, "LSHIFT")
            row[#row + 1] = { "RSHIFT", "Shift", rightShift }
        end
        rowAt(row, 8 + (i - 1) * PITCH, fallback)
    end

    local bottom = {
        { "LCTRL", "Ctrl", 1.25 }, { "LMETA", "Win", 1.25 }, { "LALT", "Alt", 1.25 },
        { "SPACE", "Space", jis and 4 or 6.25 }, { "RALT", "AltGr", 1.25 },
        { "RMETA", "Win", 1.25 }, { "APP", "Menu", 1.25 }, { "RCTRL", "Ctrl", 1.25 },
    }
    if jis then
        table.insert(bottom, 4, { "NONCONVERT", "無変換", 0.75 })
        table.insert(bottom, 6, { "CONVERT", "変換", 0.75 })
        table.insert(bottom, 7, { "KANA", "かな", 0.75 })
    elseif layout.form == "hangul" then
        bottom[5], bottom[8] = { "HANGUL", "한/영", 1.25 }, { "HANJA", "한자", 1.25 }
    end
    rowAt(bottom, 8 + 5 * PITCH)
    for physical, id in pairs(physicalAliases) do
        if not section.cells[physical] and not section.aliases[physical] then section.aliases[physical] = id end
    end
end

local function keyboardSection(parent, layoutId, previous)
    local section = previous or newSection(parent, 0, 0, unpack(dimensions.keyboard))
    section.recycled = section.recycled or {}
    for key, cell in pairs(section.cells) do
        cell.frame:Hide()
        section.recycled[#section.recycled + 1] = cell
        section.cells[key] = nil
    end
    local layout = keyboardLayouts[layoutId]
    section.physical = layout and layout.physical
    local labels = translatedKeys[layoutId] or {}
    section.aliases = {}
    if not layout then
        countryRows(section, addon.CountryKeyboards[layoutId])
    else
        local rows = {
            "ESCAPE:Esc F1 F2 F3 F4 F5 F6 F7 F8 F9 F10 F11 F12",
            layout.first .. " BACKSPACE:Bksp:2",
            "TAB:Tab:1.5 " .. layout.top .. (layout.ansi and " \\:~:1.5" or " ENTER:Ent:1.5"),
            "CAPSLOCK:Caps:1.75 " .. layout.home .. " " .. (layout.ansi and "ENTER:Enter:2.25" or layout.extra .. ":~:0.75"),
            "LSHIFT:Shift:" .. (layout.ansi and "2.25 " or "1.25 <:~ ") .. layout.bottom .. " RSHIFT:Shift:2.75",
            "LCTRL:Ctrl:1.25 LMETA:Win:1.25 LALT:Alt:1.25 SPACE:Space:6.25 RALT:"
                .. (layout.ansi and "Alt" or "AltGr") .. ":1.25 RMETA:Win:1.25 APP:Menu:1.25 RCTRL:Ctrl:1.25",
        }
        for row, tokens in ipairs(rows) do
            local x, y = 8, 8 + (row - 1) * PITCH
            for token in tokens:gmatch("%S+") do
                local id, label, width
                if token == ":" then
                    id = token
                else
                    id, label, width = token:match("^([^:]+):?([^:]*):?(.*)$")
                end
                width = (tonumber(width) or 1) * PITCH - GAP
                if label == nil or label == "" or label == "~" then label = id end
                label = (labels[id] or label):gsub("|", " ")
                local height = id == "ENTER" and not layout.ansi and 40 or KEY
                local cell = addCell(section, id, label, x, y, width, height)
                cell.accent = row == 1 or label ~= id
                x = x + width + GAP
            end
        end
        section.aliases = layout.aliases or {}
    end
    local auxiliary = {
        { "PRINTSCREEN", "Prt", 0, 0 }, { "SCROLLLOCK", "Scr", 1, 0 }, { "PAUSE", "Pse", 2, 0 },
        { "INSERT", "Ins", 0, 1 }, { "HOME", "Hom", 1, 1 }, { "PAGEUP", "PgU", 2, 1 },
        { "DELETE", "Del", 0, 2 }, { "END", "End", 1, 2 }, { "PAGEDOWN", "PgD", 2, 2 },
        { "UP", "Up", 1, 4 }, { "LEFT", "Left", 0, 5 }, { "DOWN", "Down", 1, 5 }, { "RIGHT", "Right", 2, 5 },
        { "NUMLOCK", "Num", 3, 1 }, { "NUMPADDIVIDE", "÷", 4, 1 },
        { "NUMPADMULTIPLY", "×", 5, 1 }, { "NUMPADMINUS", "−", 6, 1 },
        { "NUMPADPLUS", "+", 6, 2, 1, 2 }, { "NUMPADENTER", "Ent", 6, 4, 1, 2 },
        { "NUMPAD0", "0", 3, 5, 2 }, { "NUMPADPERIOD", ".", 5, 5 },
    }
    for n = 1, 9 do
        auxiliary[#auxiliary + 1] = { "NUMPAD" .. n, tostring(n), 3 + (n - 1) % 3, 4 - math.floor((n - 1) / 3) }
    end
    for _, key in ipairs(auxiliary) do
        addCell(section, key[1], labels[key[1]] or key[2], 330 + key[3] * PITCH, 8 + key[4] * PITCH,
            (key[5] or 1) * PITCH - GAP, (key[6] or 1) * PITCH - GAP)
    end
    return section
end

local function mouseDiagram(parent)
    local section = newSection(parent, 0, 0, unpack(dimensions.mouse))
    addCell(section, "BUTTON1", "L", 8, 8, 34, 41)
    addCell(section, "BUTTON2", "R", 75, 8, 34, 41)
    addCell(section, "BUTTON3", "M3", 45, 22, 27, 16)
    addCell(section, "WHEELUP", "Up", 45, 8, 27, 12)
    addCell(section, "WHEELDOWN", "Down", 45, 40, 27, 12)
    for i = 4, 17 do
        local col, row = (i - 4) % 4, math.floor((i - 4) / 4)
        addCell(section, "BUTTON" .. i, "M" .. i, 8 + col * 26, 56 + row * 19, 24, 17)
    end
    return section
end

local mouseButtons = {
    { "BUTTON1", "L" }, { "BUTTON2", "R" }, { "BUTTON3", "M3" },
    { "WHEELUP", "Up" }, { "WHEELDOWN", "Down" },
}
local mouseArt = "Interface/AddOns/InputMonitor/Art/Mouse/"
local MOUSE_BODY_HEIGHT = 149

local function mouseSection(parent, id)
    if id == "diagram" then return mouseDiagram(parent) end
    local skin = addon.MouseSkins[id]
    local section = newSection(parent, 0, 0, 156, 190)
    section.bodyButtons = #skin.buttons - 2 -- The two wheel directions are not buttons.
    -- The artwork includes empty keycaps below the shell. Crop them out and
    -- draw the extra rows with the existing button textures at their own size.
    local surface = section.frame.surface
    surface:SetTexture(mouseArt .. id .. ".tga")
    surface:ClearAllPoints()
    anchor(surface, section.frame, 0, 0, section.width, MOUSE_BODY_HEIGHT)
    surface:SetTexCoord(0, 1, 0, MOUSE_BODY_HEIGHT / section.height)
    local function key(button, label, x, y, width, height)
        local cell = addCell(section, button, label, x, y, width, height)
        cell.fill:SetTexture(mouseArt .. "button.tga")
        cell.idle = skin.idle
        cell.lit = nil
        setLit(cell, false)
    end
    for i, button in ipairs(mouseButtons) do
        key(button[1], button[2], unpack(skin.buttons[i]))
    end
    local extra = 0
    for i = 4, 17 do
        local button, label = "BUTTON" .. i, "M" .. i
        local position = skin.buttons[i + 2]
        if position then
            key(button, label, unpack(position))
        else
            key(button, label, 2 + extra % 7 * 22, 151 + math.floor(extra / 7) * 19, 20, 17)
            extra = extra + 1
        end
    end
    return section
end

local function controllerSection(parent, style, graphic)
    local ps = style == "playstation"
    local section = newSection(parent, 0, 0, unpack(dimensions.controller))
    local faceNames = ps and { "cross", "circle", "square", "triangle" } or { "a", "b", "x", "y" }
    local faceFallback = { "X", "O", "Sq", "Tri" }
    if graphic then
        section.frame.surface:SetTexture(ps and "Interface/AddOns/InputMonitor/Art/PlayStation.tga"
            or "Interface/AddOns/InputMonitor/Art/Xbox.tga")
        section.frame.surface:SetVertexColor(1, 1, 1, 1)
    end
    local function key(id, label, x, y, w, h)
        local face = tonumber(id:match("^PAD([1-4])$"))
        local atlas
        if face and graphic then
            local candidate = "gamepad-actionbar-" .. (ps and "ps-" or "xbox-") .. faceNames[face]
            if addon.HasAtlas(candidate .. "-normal") and addon.HasAtlas(candidate .. "-pressed") then
                atlas = candidate
            end
        end
        if ps and face and not atlas then label = faceFallback[face] end
        local cell = addCell(section, id, label, x, y, w or 22, h or 20)
        if atlas then
            cell.atlas = atlas
            cell.art = cell.frame:CreateTexture(nil, "OVERLAY")
            cell.art:SetAllPoints()
            cell.art:SetAtlas(atlas .. "-normal", false)
            cell.label:SetAlpha(0)
        end
    end
    key("PADLTRIGGER", ps and "L2" or "LT", 8, 6, 45, 17)
    key("PADRTRIGGER", ps and "R2" or "RT", 231, 6, 45, 17)
    key("PADLSHOULDER", ps and "L1" or "LB", 8, 25, 45, 17)
    key("PADRSHOULDER", ps and "R1" or "RB", 231, 25, 45, 17)
    key("PADBACK", ps and "Touch L" or "View", 85, 6, 43, 17)
    key("PADFORWARD", ps and "Options" or "Menu", 156, 6, 43, 17)
    key("PADSYSTEM", ps and "PS" or "Xbox", 130, 6, 24, 17)
    key("PADSOCIAL", ps and "Create" or "Share", 119, 26, 46, 16)
    if ps then
        key("PAD6", "Touch R", 71, 26, 46, 16)
        key("PAD5", "Mute", 167, 26, 38, 16)
    end
    for i = 1, 4 do
        key("PADPADDLE" .. i, "P" .. i, 95 + (i - 1) * 24, 105, 22, 14)
    end
    local dx, dy = ps and 33 or 90, ps and 58 or 67
    key("PADDUP", "Up", dx, dy - 14, 17, 15)
    key("PADDDOWN", "Down", dx, dy + 17, 17, 15)
    key("PADDLEFT", "Left", dx - 18, dy + 1, 17, 15)
    key("PADDRIGHT", "Right", dx + 18, dy + 1, 17, 15)
    key("PAD4", ps and "△" or "Y", 231, 45)
    key("PAD3", ps and "□" or "X", 207, 63)
    key("PAD2", ps and "○" or "B", 255, 63)
    key("PAD1", ps and "✕" or "A", 231, 81)
    local function stick(side, x, y)
        key("PAD" .. side .. "STICK", ps and side .. "3" or side .. "S", x, y, 22, 18)
        key(side .. "StickUp", "Up", x + 3, y - 15, 16, 14)
        key(side .. "StickDown", "Down", x + 3, y + 19, 16, 14)
        key(side .. "StickLeft", "Left", x - 17, y + 2, 16, 14)
        key(side .. "StickRight", "Right", x + 23, y + 2, 16, 14)
    end
    stick("L", ps and 95 or 32, ps and 62 or 59)
    stick("R", 164, 63)
    return section
end

local Board = {}
Board.__index = Board

local function applyKeyboardTheme(section, theme)
    local r, g, b = unpack(theme.body)
    section.frame.surface:SetColorTexture(r, g, b, 0.9)
    local hasTrim = theme.trim and addon.HasAtlas(theme.trim)
    for _, cell in pairs(section.cells) do
        local palette = cell.accent and theme.accent or theme.key
        cell.idle, cell.legend = { palette[1], palette[2], palette[3], 0.92 }, theme.legend
        if hasTrim then
            if not cell.trim then
                cell.trim = cell.frame:CreateTexture(nil, "ARTWORK", nil, 1)
                cell.trim:SetAllPoints()
            end
            cell.trim:SetAtlas(theme.trim, false)
            cell.trim:SetAlpha(0.68)
            cell.trim:Show()
        elseif cell.trim then
            cell.trim:Hide()
        end
        paintCell(cell)
    end
end

function Board:Select(device, id, graphic)
    local previous = self.sections[device]
    local section
    if device == "keyboard" then
        if self.keyboardId == id then return end
        if previous then self:Clear(device) end
        section = keyboardSection(self.parents.keyboard, id, previous)
        self.keyboardId = id
        applyKeyboardTheme(section, self.theme)
    else
        local key = device .. ":" .. id .. (graphic and ":graphic" or "")
        section = self.layouts[key]
        if previous and previous == section then return end
        if previous then
            previous.frame:Hide()
            self:Clear(device)
        end
        if not section then
            if device == "mouse" then
                section = mouseSection(self.parents.mouse, id)
            else
                section = controllerSection(self.parents.controller, id, graphic)
            end
            self.layouts[key] = section
        end
    end
    section.frame.surface:SetAlpha(self.opacity or 1)
    section.frame:SetShown(self.visibility[device] ~= false)
    self.sections[device] = section
    self:Style(device)
    if device == "keyboard" and self.heatCounts then self:SetHeatmap(self.heatCounts) end
end

function Board:SetKeyboardTheme(id)
    self.theme = addon.KeyboardThemes[id]
    applyKeyboardTheme(self.sections.keyboard, self.theme)
end

function Board:SetEffect(device, id)
    self.effects[device] = id
    local now = GetTime()
    for cell in pairs(self.sections[device].active) do addon.RenderDeviceEffect(cell, id, now) end
end

function Board:SetVisible(device, visible)
    self.visibility[device] = visible
    self.sections[device].frame:SetShown(visible)
end

function Board:GetSize(device)
    local section = self.sections[device]
    return section.width * (section.scale or 1), section.height * (section.scale or 1)
end

function Board:SetTenkeyless(enabled)
    self.tenkeyless = enabled
    self:Style("keyboard")
end

function Board:SetTransparency(percent)
    self.opacity = 1 - percent / 100
    self.sections.keyboard.frame.surface:SetAlpha(self.opacity)
    for _, section in pairs(self.layouts) do
        section.frame.surface:SetAlpha(self.opacity)
    end
end

local function cellFor(section, device, key)
    if device == "keyboard" then
        local id = key:upper():gsub("^KEY_", ""):gsub("^VK_", "")
        -- Named punctuation refers to the physical key. Literal symbols
        -- already describe the client's local layout.
        local physical = section.physical and section.physical[keyAliases[id]]
        if physical then return section.cells[physical] end
        local localId = section.aliases and (section.aliases[key] or section.aliases[id])
        key = localId or (section.cells[id] and id) or keyAliases[id] or id
        if section.aliases and not section.cells[key] then key = section.aliases[key] or key end
    elseif device == "mouse" then
        key = key:upper()
        key = mouseAliases[key] or key
    else
        key = addon.GamepadBinding(key)
    end
    return section.cells[key]
end

-- Bucket the counts by physical cell so aliases share their color. The
-- normal highlight takes priority until the key's release effect ends.
addon.HeatColors = {
    {.11,.33,.56}, {.13,.60,.71}, {.96,.77,.32}, {.97,.48,.18}, {.90,.21,.15},
}
local heatLegends = {}
for i, color in ipairs(addon.HeatColors) do heatLegends[i] = contrastingLegend(unpack(color)) end

function Board:SetHeatmap(counts)
    local section = self.sections.keyboard
    self.heatCounts = counts
    local peak = 0
    for _, cell in pairs(section.cells) do cell.frequency = 0 end
    if counts then
        for id, count in pairs(counts) do
            local cell = cellFor(section, "keyboard", id)
            if cell then
                cell.frequency = cell.frequency + count
                peak = math.max(peak, cell.frequency)
            end
        end
    end
    for _, cell in pairs(section.cells) do
        local level = cell.frequency > 0 and math.ceil(#addon.HeatColors * cell.frequency / peak) or 0
        if cell.heat ~= addon.HeatColors[level] then
            cell.heat, cell.heatLegend = addon.HeatColors[level], heatLegends[level]
            paintCell(cell)
        end
    end
end

local navigation = {
    DELETE={323,8}, HOME={323,29}, PAGEUP={323,50}, PAGEDOWN={323,71},
    LEFT={281,-28}, UP={302,-49}, DOWN={302,-28}, RIGHT={323,-28},
}

local function positionCell(section, cell, x, y, width, height)
    cell.frame:ClearAllPoints()
    cell.width, cell.height = width, height
    anchor(cell.frame, section.frame, x, y, width, height)
    cell.label:SetWidth(width - 1)
    cell.frame:Show()
end

local function arrangeMouse(section, db)
    local count = tonumber(db.mouseButtonCount) or 17
    local body = section.bodyButtons or 3
    if not db.showMouseExtraRows then count = math.min(count, body) end
    local columns = section.bodyButtons and 7 or 4
    local extra = math.max(0, count - body)
    local rows = math.ceil(extra / columns)
    for i = 4, 17 do
        local cell = section.cells["BUTTON" .. i]
        if i > count then
            cell.frame:Hide()
        elseif i <= body then
            cell.frame:Show()
        else
            -- Center a partial row without moving buttons on the shell.
            local col = (i - body - 1) % columns
            local rowCount = math.min(columns, count - i + 1 + col)
            local x = math.ceil((section.width - rowCount * (cell.width + GAP) + GAP) / 2)
            positionCell(section, cell, x + col * (cell.width + GAP), cell.y, cell.width, cell.height)
        end
    end
    if section.bodyButtons then
        section.height = MOUSE_BODY_HEIGHT + (rows > 0 and 3 + rows * 19 or 0)
    else
        section.height = 65 + rows * 19
    end
    section.frame:SetSize(section.width, section.height)
end

local function customCells(section, keys)
    local list, seen = {}, {}
    for key in keys:gmatch("%S+") do
        local cell = cellFor(section, "keyboard", key)
        if cell and not seen[cell] then
            list[#list+1], seen[cell] = cell, true
        end
    end
    return list
end

function Board:HasCustomKeys(keys)
    for key in keys:gmatch("%S+") do
        if not cellFor(self.sections.keyboard, "keyboard", key) then return false end
    end
    return keys:match("%S") ~= nil
end

local function arrangeKeyboard(section, db, tkl)
    local view = db.keyboardView
    local full = view == "standard"
    local small = view == "wasd" or view == "custom"
    local shift = (view == "60" or view == "65") and PITCH or 0
    local width = full and (tkl and 399 or dimensions.keyboard[1]) or view == "60" and 329 or 350
    local height = dimensions.keyboard[2] - shift
    for id, c in pairs(section.cells) do
        local nav = navigation[id]
        if small then
            c.frame:Hide()
        elseif full then
            positionCell(section, c, c.x, c.y, c.baseWidth, c.baseHeight)
            if tkl and (id == "NUMLOCK" or id:match("^NUMPAD")) then c.frame:Hide() end
        elseif view ~= "60" and (id == "APP" or id == "RMETA") then
            c.frame:Hide()
        elseif c.x < 330 and c.y >= shift then
            -- Make room for an inverted T beside the right modifiers.
            local x, w = c.x, c.baseWidth
            if view ~= "60" then
                if id == "RSHIFT" then w = 300 - x end
                if id == "RCTRL" or id == "HANJA" then x = 279 - w end
            end
            positionCell(section, c, x, c.y - shift, w, c.baseHeight)
        elseif nav and view ~= "60" then
            positionCell(section, c, nav[1], nav[2] < 0 and height+nav[2] or nav[2], KEY, KEY)
        else
            c.frame:Hide()
        end
    end
    if small then
        local wasd = view == "wasd"
        local list = customCells(section, wasd and "W A S D" or db.customKeys)
        if #list == 0 then list = customCells(section, "W A S D SPACE") end
        local cols = wasd and 3 or math.min(10, #list)
        width = 12 + cols * 38
        height = 12 + (wasd and 2 or math.ceil(#list / cols)) * 30
        for i, cell in ipairs(list) do
            local index = wasd and (i == 1 and 1 or i+1) or i-1
            positionCell(section, cell, 7+index%cols*38, 7+math.floor(index/cols)*30, 36, 28)
        end
    end
    section.width, section.height = width, height
    section.frame:SetSize(width, height)
end

local function keySurface(texture, rounded)
    if rounded then texture:SetTexture("Interface/AddOns/InputMonitor/Art/Rounded.tga")
    else texture:SetColorTexture(1,1,1,1) end
end

function Board:Style(device)
    local section, db = self.sections[device], self.db
    if not db then return end
    section.scale = db[device.."Scale"] / 100
    section.frame:SetScale(section.scale)
    local highlight = {CreateColorFromHexString(db[device.."Highlight"]):GetRGB()}
    local activeLegend = contrastingLegend(unpack(highlight))
    if device == "keyboard" then arrangeKeyboard(section, db, self.tenkeyless) end
    if device == "mouse" then arrangeMouse(section, db) end
    for _, c in pairs(section.cells) do
        c.highlight, c.activeLegend = highlight, activeLegend
        if device == "keyboard" then
            local border = db.keyBorder
            if border > 0 and not c.border then
                c.border = c.frame:CreateTexture(nil, "BACKGROUND")
                c.border:SetAllPoints()
                c.border:SetVertexColor(.56,.66,.78,.85)
            end
            if c.border then
                keySurface(c.border, db.roundedKeys)
                c.border:SetShown(border > 0)
            end
            keySurface(c.fill, db.roundedKeys)
            c.fill:ClearAllPoints()
            c.fill:SetPoint("TOPLEFT", c.frame, "TOPLEFT", border, -border)
            c.fill:SetPoint("BOTTOMRIGHT", c.frame, "BOTTOMRIGHT", -border, border)
            addon.ApplyFont(c.label, db.keyFontSize)
        end
        paintCell(c)
    end
end

function Board:Configure(db)
    self.db = db
    for device in pairs(self.sections) do self:Style(device) end
    if not db.analogMotion then self:ResetAxes() end
end

local function axisIndicator(cell, key)
    if not cell[key] then
        local t = cell.frame:CreateTexture(nil, "OVERLAY", nil, 3)
        t:SetColorTexture(1, .84, .32, 1)
        cell[key] = t
    end
    return cell[key]
end

function Board:Stick(side, x, y)
    local cell = self.sections.controller.cells["PAD"..side.."STICK"]
    if not cell then return end
    if not x or not y then
        if cell.dot then cell.dot:Hide() end
        return
    end
    local dot = axisIndicator(cell, "dot")
    dot:ClearAllPoints()
    dot:SetSize(5,5)
    dot:SetPoint("CENTER", cell.frame, "CENTER", math.max(-1, math.min(1,x))*8, math.max(-1, math.min(1,y))*6)
    dot:Show()
end

function Board:Trigger(side, value)
    local cell = self.sections.controller.cells["PAD"..side.."TRIGGER"]
    if not value or value <= 0 then
        if cell.meter then cell.meter:Hide() end
        return
    end
    local bar = axisIndicator(cell, "meter")
    bar:SetPoint("BOTTOMLEFT", cell.frame, "BOTTOMLEFT")
    bar:SetSize(math.min(1,value) * cell.width, 3)
    bar:Show()
end

function Board:ResetAxes()
    for _, side in ipairs({"L","R"}) do
        self:Stick(side)
        self:Trigger(side)
    end
end

function Board:GetLabel(device, key)
    local cell = cellFor(self.sections[device], device, key)
    return cell and cell.text
end

function Board:Press(device, key, momentary)
    local section = self.sections[device]
    local cell = cellFor(section, device, key)
    if not cell then return false end
    cell.down = not momentary
    cell.started = GetTime()
    cell.expires = cell.started + (self.effects[device] == "classic" and GLOW_TIME or 0.34)
    section.active[cell] = true
    setLit(cell, true)
    addon.RenderDeviceEffect(cell, self.effects[device], cell.started)
    return true
end

function Board:Release(device, key)
    local section = self.sections[device]
    local cell = cellFor(section, device, key)
    if cell then cell.down = false end
end

function Board:Clear(device)
    if device == "controller" then self:ResetAxes() end
    local section = self.sections[device]
    for cell in pairs(section.active) do
        setLit(cell, false)
        cell.down, section.active[cell] = false, nil
    end
end

function Board:Update(now)
    for device, section in pairs(self.sections) do
        local effect = addon.DeviceEffects[self.effects[device]] or addon.DeviceEffects.classic
        for cell in pairs(section.active) do
            if not cell.down and now >= cell.expires then
                setLit(cell, false)
                section.active[cell] = nil
            elseif effect.motion and effect.motion ~= "steady" and effect.motion ~= "corner" then
                addon.RenderDeviceEffect(cell, self.effects[device], now)
            end
        end
    end
end

function addon.CreateDeviceBoard(parents, keyboard, controller, graphic, mouseSkin)
    local board = setmetatable({
        parents = parents, layouts = {}, sections = {}, visibility = {},
        theme = addon.KeyboardThemes.midnight, effects = { keyboard = "classic", mouse = "classic", controller = "classic" },
    }, Board)
    board:Select("mouse", mouseSkin)
    board:Select("keyboard", keyboard)
    board:Select("controller", controller, graphic)
    return board
end
