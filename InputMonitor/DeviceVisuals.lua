local _, addon = ...

local atlasAvailability = {}
function addon.HasAtlas(atlas)
    if atlasAvailability[atlas] == nil then
        atlasAvailability[atlas] = C_Texture.GetAtlasInfo(atlas) ~= nil
    end
    return atlasAvailability[atlas]
end

local function catalogue(rows)
    local entries, order = {}, {}
    for _, row in ipairs(rows) do
        local id = row[1]
        row.label = row[2]
        entries[id], order[#order + 1] = row, id
    end
    return entries, order
end

local function rgb(hex)
    return {
        math.floor(hex / 65536) / 255,
        math.floor(hex / 256) % 256 / 255,
        hex % 256 / 255,
    }
end

local themes, themeOrder = catalogue({
    { "midnight", "Midnight", 0x0E141F, 0x1F2E42, 0x1F2E42, 0xC4DBF2 },
    { "parchment", "Parchment", 0x61482E, 0xCAB18C, 0xEADDAD, 0x241709, "ui-hud-actionbar-iconframe-c60" },
    { "alliance", "Alliance", 0x132A52, 0x204777, 0x73541B, 0xFAE49E, "ui-hud-actionbar-iconframe-border" },
    { "horde", "Horde", 0x251014, 0x4B1921, 0x71333D, 0xFFE0D7, "ui-hud-actionbar-iconframe-c60" },
    { "arcane", "Arcane", 0x241633, 0x3E2855, 0x583568, 0xF5D6FF, "ui-hud-actionbar-iconframe-border" },
    { "emerald", "Emerald Dream", 0x102B24, 0x234B38, 0x346744, 0xCFF6CF },
    { "frost", "Froststeel", 0x294351, 0x86A5B6, 0xBDD7DC, 0x102733, "ui-hud-actionbar-iconframe-border" },
    { "ember", "Emberforge", 0x361A10, 0x573218, 0x7C4C24, 0xFFE4B1, "ui-hud-actionbar-iconframe-c60" },
    { "terminal", "Terminal", 0x03110B, 0x0A2216, 0x10371F, 0x99FFB3 },
    { "contrast", "High Contrast", 0x000000, 0x212121, 0x7A600B, 0xFFFFFF, "ui-hud-actionbar-iconframe-border" },
})

for _, theme in pairs(themes) do
    theme.body, theme.key, theme.accent, theme.legend = rgb(theme[3]), rgb(theme[4]), rgb(theme[5]), rgb(theme[6])
    theme.trim = theme[7]
end
addon.KeyboardThemes, addon.KeyboardThemeOrder = themes, themeOrder

-- Effects keep their motion, tint and size on clients without the preferred atlas.
local effects, effectOrder = catalogue({
    { "classic", "Classic Highlight" },
    { "silver", "Silver Rim", "bags-glow-white", "steady", 0xFFFFFF, 1.16 },
    { "frost", "Frost Pulse", "bags-glow-blue", "pulse", 0xB6EEFF, 1.25 },
    { "venom", "Venom Bloom", "bags-glow-green", "bloom", 0x9EFFB2, 1.3 },
    { "ember", "Ember Flare", "bags-glow-orange", "flash", 0xFFD398, 1.45 },
    { "arcane", "Arcane Pulse", "bags-glow-purple", "pulse", 0xF1BBFF, 1.38 },
    { "oath", "Artifact Oath", "bags-glow-artifact", "steady", 0xFFF9C1, 1.22 },
    { "heirloom", "Heirloom Gleam", "bags-glow-heirloom", "bloom", 0xCDFFFF, 1.32 },
    { "flash", "Impact Flash", "bags-glow-flash", "flash", 0xFFFFFF, 1.54 },
    { "surge", "Objective Surge", "OBJFX_Glow", "bloom", 0x8DE4FF, 1.48 },
    { "orbit", "Arcane Orbit", "spinner_ring", "spin", 0xAC9FFF, 1.48 },
    { "stardust", "Stardust", "spinner_sparks", "spin", 0xD4EEFF, 1.5 },
    { "sparkle", "Gold Sparkle", "shop-toast-sparkle", "rise", 0xFFF5BA, 1.25 },
    { "forged", "Forged Frame", "ui-hud-actionbar-iconframe-c60", "steady", 0xFFFFFF, 1.25 },
    { "outline", "Bright Outline", "ui-hud-actionbar-iconframe-border", "steady", 0x7DFFEE, 1.22 },
    { "press", "Action Bar Press", "ui-hud-actionbar-iconframe-down", "steady", 0xFFFFFF, 1.05 },
    { "alarm", "Action Bar Flash", "ui-hud-actionbar-iconframe-flash", "blink", 0xFF9073, 1.16 },
    { "mark", "Golden Check", "common-icon-checkmark-yellow", "corner", 0xFFE082, 0.65 },
    { "stars", "Starlight Sweep", "ui-stars-highlight-middle", "sweep", 0xC1CEFF, 1.25 },
    { "dice", "Critical Spark", "roll100-sparkfx-1", "rise", 0xFFFAAC, 1.45 },
    { "cosmic", "Cosmic Scan", "cosmic-bar-spark", "scan", 0xC9E2FF, 1.0 },
    { "reverse", "Reverse Orbit", "spinner_ring", "reverse", 0xFF9ADA, 1.28 },
    { "twinkle", "White Twinkle", "spinner_sparks", "blink", 0xF4FFFF, 1.14 },
})

for _, effect in pairs(effects) do
    effect.atlas, effect.motion, effect.size = effect[3], effect[4], effect[6]
    effect.tint = effect[5] and rgb(effect[5])
end
for _, id in ipairs({ "forged", "press", "mark" }) do effects[id].blend = "BLEND" end
addon.DeviceEffects, addon.DeviceEffectOrder = effects, effectOrder

function addon.RenderDeviceEffect(cell, id, now)
    local effect = effects[id] or effects.classic
    local texture = cell.effectTexture
    if not effect.atlas then
        if texture then texture:Hide() end
        return
    end
    if not texture then
        texture = cell.frame:CreateTexture(nil, "OVERLAY", nil, 2)
        cell.effectTexture = texture
    end
    if cell.effectId ~= id then
        cell.effectId = id
        texture:SetBlendMode(effect.blend or "ADD")
        if addon.HasAtlas(effect.atlas) then
            texture:SetAtlas(effect.atlas, false)
        else
            texture:SetTexture("Interface/Buttons/UI-ActionButton-Border")
            texture:SetTexCoord(0, 1, 0, 1)
        end
        texture:SetVertexColor(unpack(effect.tint))
    end

    local elapsed = now - cell.started
    local phase = elapsed * 8
    local pulse = (1 + math.sin(phase)) / 2
    local opacity, size, rotation, x, y = 0.9, effect.size, 0, 0, 0
    local w, h = cell.width, cell.height
    if effect.motion == "pulse" then
        opacity, size = 0.48 + 0.52 * pulse, size * (0.9 + 0.18 * pulse)
    elseif effect.motion == "flash" then
        opacity = 0.32 + 0.68 * math.exp(-elapsed * 5)
    elseif effect.motion == "bloom" then
        local progress = math.min(1, elapsed * 3)
        size, opacity = size * (0.72 + 0.4 * progress), 1 - 0.38 * progress
    elseif effect.motion == "spin" or effect.motion == "reverse" then
        rotation = elapsed * (effect.motion == "spin" and 3.2 or -4.8)
        w, h = math.min(w, h) + 4, math.min(w, h) + 4
    elseif effect.motion == "rise" then
        y, opacity = h * 0.32 * pulse, 0.45 + 0.55 * pulse
        w = math.min(w, h)
    elseif effect.motion == "blink" then
        opacity = 0.2 + 0.8 * pulse ^ 4
    elseif effect.motion == "corner" then
        x, y, w = w * 0.28, h * 0.22, h
    elseif effect.motion == "sweep" or effect.motion == "scan" then
        x, w = w * (pulse - 0.5) * 0.8, w * (effect.motion == "scan" and 0.22 or 0.68)
    end
    texture:SetSize(w * size, h * size)
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", cell.frame, "CENTER", x, y)
    texture:SetRotation(rotation)
    texture:SetAlpha(opacity)
    texture:Show()
end
