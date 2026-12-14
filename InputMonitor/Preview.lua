local _, addon = ...
local L = addon.L

local function button(parent, text, x, y, w, click)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(w, 23)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    b:SetText(text)
    b:SetScript("OnClick", click)
    return b
end

local function panel(name)
    local frame = CreateFrame("Frame", name, UIParent)
    frame:Hide()
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.025, .04, .065, .96)
    local rule = frame:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("TOPLEFT")
    rule:SetPoint("TOPRIGHT")
    rule:SetHeight(2)
    rule:SetColorTexture(.34, .78, 1, 1)
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:SetScript("OnEvent", function() frame:Hide() end)
    table.insert(UISpecialFrames, name)
    return frame
end

local editor
function addon.EditValue(title, hint, value, accept)
    if InCombatLockdown() then return end
    if not editor then
        local f = panel("InputMonitorEditor")
        f:SetSize(420, 144)
        f:SetPoint("CENTER")
        f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        f.title:SetPoint("TOP", 0, -12)
        f.hint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.hint:SetPoint("TOP", 0, -38)
        f.box = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
        f.box:SetSize(370, 28)
        f.box:SetPoint("TOP", 0, -60)
        f.box:SetAutoFocus(false)
        f.box:SetMaxLetters(512)
        local function save()
            if InCombatLockdown() then f:Hide(); return end
            if f.accept(f.box:GetText()) then f:Hide() else f.hint:SetText(L.invalidInput) end
        end
        local function cancel() f:Hide() end
        f.box:SetScript("OnEnterPressed", save)
        f.box:SetScript("OnEscapePressed", cancel)
        button(f, L.apply, 84, -102, 120, save)
        button(f, CANCEL, 216, -102, 120, cancel)
        editor = f
    end
    editor.title:SetText(title)
    editor.hint:SetText(hint)
    editor.accept = accept
    editor.box:SetText(value)
    editor:Show()
    editor.box:SetFocus()
    editor.box:HighlightText()
end

-- The preview has its own cells and font strings. No fake input events,
-- bindings or history entries reach the real display.
local preview
function addon.CloseDisplayTools()
    if editor then editor:Hide() end
    if preview then preview:Hide() end
end

function addon.RefreshPreview()
    if preview and preview:IsVisible() then preview.dirty = true end
end

local function createPreview(db, live, directions, applyStyle)
    local f = panel("InputMonitorPreview")
    f:SetPoint("TOP", UIParent, "TOP", 0, -36)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function() f:StartMoving() end)
    f:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    f:SetScript("OnHide", function() f:StopMovingOrSizing() end)
    local stage = CreateFrame("Frame", nil, f)
    stage:SetPoint("TOP", 0, -48)
    local devices = {keyboard=stage, mouse=stage, controller=stage}
    local demo = addon.CreateDeviceBoard(devices, live.keyboardId, live.controllerStyle, live.controllerGraphic, db.mouseSkin)
    local tabs = {}
    local underline = f:CreateTexture(nil, "ARTWORK")
    underline:SetHeight(2)
    underline:SetColorTexture(.34, .78, 1, 1)
    local function tab(key, label, x, w)
        tabs[key] = button(f, label, x, -10, w, function() f.kind, f.dirty = key, true end)
    end
    tab("keyboard", L.showKeyboard, 10, 112)
    tab("mouse", L.showMouse, 126, 112)
    tab("controller", L.showController, 242, 112)
    tab("text", L.previewText, 358, 112)
    button(f, "×", 480, -10, 28, function() f:Hide() end)
    local samples = {}
    local function sample(device)
        local font = stage:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        local bg = stage:CreateTexture(nil, "BACKGROUND")
        bg:SetPoint("TOPLEFT", font, "TOPLEFT", -7, 3)
        bg:SetPoint("BOTTOMRIGHT", font, "BOTTOMRIGHT", 7, -3)
        samples[#samples+1] = {device=device, font=font, backdrop=bg}
    end
    sample("keyboard")
    sample("mouse")
    sample("controller")
    local layout, started, pulse
    local function refresh(now)
        local kind = f.kind
        underline:ClearAllPoints()
        underline:SetPoint("TOPLEFT", tabs[kind], "BOTTOMLEFT", 5, -2)
        underline:SetPoint("TOPRIGHT", tabs[kind], "BOTTOMRIGHT", -5, -2)
        demo:Select("keyboard", live.keyboardId)
        demo:Select("mouse", db.mouseSkin)
        demo:Select("controller", live.controllerStyle, live.controllerGraphic)
        demo:SetTenkeyless(db.keyboardTKL)
        demo:SetKeyboardTheme(db.keyboardTheme)
        demo:Configure(db)
        demo:SetTransparency(db.transparency)
        for key in pairs(devices) do
            demo:SetVisible(key, key == kind)
            demo:SetEffect(key, live.effects[key])
        end
        local text = kind == "text"
        if text then
            stage:SetSize(240,38)
            layout = addon.CreateScrollLayout(stage, directions[db.direction], db)
        else
            local w,h = demo:GetSize(kind)
            stage:SetSize(w,h)
        end
        local labels = {L.ctrl:upper().." + G", L.mouseLeft, demo:GetLabel("controller","PAD1")}
        for i, entry in ipairs(samples) do
            local visible = text and (not db.historyMode or i <= db.historyLines)
            entry.font:SetShown(visible)
            entry.backdrop:SetShown(visible)
            if visible then
                local stamp = db.historyMode and db.historyTime and date("%H:%M:%S").."  " or ""
                entry.font:SetText(stamp..labels[i]..(db.mergeRepeats and i==1 and " × 3" or ""))
                applyStyle(entry)
                layout:Add(entry)
            end
        end
        local w,h = stage:GetSize()
        local x,y = 0,0
        if text then
            -- Reserve a full cycle, including all lanes and the text backdrop.
            layout:BeginFrame()
            for i, entry in ipairs(samples) do
                if not db.historyMode or i <= db.historyLines then
                    layout:Place(entry, db.historyMode and 0 or 1)
                    entry.distance = 0
                end
            end
            w,h = w + layout.left + layout.right, h + layout.top + layout.bottom
            x,y = (layout.left-layout.right)/2, (layout.bottom-layout.top)/2
        end
        local screenW,screenH = UIParent:GetSize()
        local scale = math.min(1, (screenW-32)/w, (screenH-82)/h)
        stage:SetScale(scale)
        f:SetSize(math.max(520,w*scale+28),h*scale+64)
        stage:ClearAllPoints()
        stage:SetPoint("CENTER", f, "CENTER", x, y-16/scale)
        started, pulse, f.dirty = now, -1, false
    end
    f:SetScript("OnUpdate", function()
        local now = GetTime()
        if f.dirty then refresh(now) end
        local elapsed = now-started
        if f.kind == "text" then
            layout:BeginFrame()
            for i, entry in ipairs(samples) do
                if not db.historyMode or i <= db.historyLines then
                    local progress = db.historyMode and 0 or (elapsed/db.fadeDuration + (i-1)/3)%1
                    if progress < entry.progress then entry.distance = 0 end
                    layout:Place(entry, progress)
                end
            end
        else
            local step = math.floor(elapsed*2)
            if pulse ~= step then
                pulse = step
                local key = "PAD1"
                if f.kind == "keyboard" then
                    local keys = db.keyboardView == "custom" and db.customKeys or "W A S D"
                    local list = {}
                    for token in keys:gmatch("%S+") do list[#list+1] = token end
                    key = list[1+step%#list]
                elseif f.kind == "mouse" then
                    key = step%2==0 and "LeftButton" or "RightButton"
                end
                demo:Press(f.kind, key, true)
            end
            if f.kind == "controller" and db.analogMotion then
                local x, y = math.cos(3*elapsed), math.sin(3*elapsed)
                demo:Stick("L",x,y)
                demo:Stick("R",-x,-y)
                demo:Trigger("L",(1+x)/2)
                demo:Trigger("R",(1-x)/2)
            end
            demo:Update(now)
        end
    end)
    f.refresh = refresh
    return f
end

function addon.TogglePreview(db, live, directions, applyStyle, kind)
    if InCombatLockdown() then return end
    if preview and preview:IsVisible() and (not kind or preview.kind == kind) then
        preview:Hide()
        return
    end
    preview = preview or createPreview(db, live, directions, applyStyle)
    preview.kind = kind or "keyboard"
    preview.refresh(GetTime())
    preview:Show()
end
