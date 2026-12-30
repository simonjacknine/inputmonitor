local _, addon = ...
local L = addon.L

-- IM1 contains only presentation settings with bounded, typed values. This
-- schema is deliberately independent of SavedVariables and the local copier.
-- New settings stay private until explicitly added here.
local rules, order = {}, {}
local function allow(key, label, check, choices)
    rules[key] = {label=label, check=check, choices=choices}
    order[#order+1] = key
end
local function boolean(s)
    if s=="true" then return true end
    if s=="false" then return false end
end
local function number(low, high, decimals)
    return function(s)
        if not s:match("^%d+$") and not (decimals and s:match("^%d+%.%d$")) then return end
        local n = tonumber(s)
        if n and n>=low and n<=high then return n end
    end
end
local function color(s)
    if #s==8 and s:match("^%x+$") then return s:upper() end
end
local function choice(key,label,choices)
    allow(key,label,function(s)
        if choices[s] and not (key=="keyboardView" and s=="custom") then return s end
    end,choices)
end

local shared = {
    keyboardView=true, keyFontSize=true, keyBorder=true, roundedKeys=true, analogMotion=true,
    mouseButtonCount=true, showMouseExtraRows=true, keyboardScale=true, mouseScale=true,
    controllerScale=true, keyboardHighlight=true, mouseHighlight=true, controllerHighlight=true,
    keyboardTextColor=true, mouseTextColor=true, controllerTextColor=true,
    scrollFont=true, scrollFontSize=true, scrollOutline=true, scrollSpeed=true, scrollLanes=true,
    mergeRepeats=true, historyMode=true, historyBar=true, historyLines=true, historyTime=true,
}
for _,spec in ipairs(addon.DisplayOptions) do
    if shared[spec.key] then
        if spec.choices then choice(spec.key,spec.label,spec.choices)
        elseif spec.low then allow(spec.key,spec.label,number(spec.low,spec.high))
        elseif type(spec.default)=="boolean" then allow(spec.key,spec.label,boolean)
        else allow(spec.key,spec.label,color) end
    end
end
allow("keyboardTKL",L.keyboardTKL,boolean)
choice("keyboardTheme",L.keyboardTheme,addon.KeyboardThemes)
choice("mouseSkin",L.mouseSkin,addon.MouseSkins)
choice("controllerStyle",L.controller,{auto=true,xbox=true,playstation=true})
choice("controllerGraphic",L.controllerGraphic,{auto=true,xbox=true,playstation=true,diagram=true})
choice("keyboardEffect",L.effectsSection.." · "..L.showKeyboard,addon.DeviceEffects)
choice("mouseEffect",L.effectsSection.." · "..L.showMouse,addon.DeviceEffects)
choice("controllerEffect",L.effectsSection.." · Xbox",addon.DeviceEffects)
choice("playstationEffect",L.effectsSection.." · PlayStation",addon.DeviceEffects)
choice("direction",L.direction,{up=L.up,down=L.down,left=L.left,right=L.right})
allow("transparency",L.transparency,number(0,100))
allow("fadeDuration",L.fade,number(.3,3,true))
allow("useCustomScrollColor",L.useCustomScrollColor,boolean)
allow("scrollTextColor",L.scrollTextColor,color)
allow("scrollBackgroundColor",L.scrollBackgroundColor,color)
allow("scrollBackgroundTransparency",L.scrollBackgroundTransparency,number(0,100))

local LIMIT = 4096
addon.ProfileTextLimit = LIMIT

function addon.ExportDisplay(db)
    local result = {"IM1"}
    for _,key in ipairs(order) do
        local value = db[key]
        local encoded = tostring(value)
        -- Round trip the type too. A string cannot stand in for a checkbox.
        if value~=nil and rules[key].check(encoded)==value then
            result[#result+1] = key.."="..encoded
        end
    end
    return table.concat(result,";")
end

function addon.ReadDisplay(text)
    if type(text)~="string" or #text>LIMIT or text:sub(1,4)~="IM1;" then return end
    local settings, rows = {}, {}
    for pair in (text:sub(5)..";"):gmatch("([^;]*);") do
        local key,raw=pair:match("^(%a+)=(%w[%w_.%-]*)$")
        local rule=rules[key]
        if not rule or settings[key]~=nil or #raw>48 then return end
        local value=rule.check(raw)
        if value==nil then return end
        settings[key]=value
        local option=rule.choices and rule.choices[value]
        local title=type(option)=="table" and option.label or type(option)=="string" and option
        if type(value)=="boolean" then title=value and ON or OFF end
        rows[#rows+1]=(rule.label or key).."    ·    "..(title or tostring(value))
    end
    if #rows>0 then return settings,rows end
end
