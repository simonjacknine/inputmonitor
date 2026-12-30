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

-- A private tool can be temporarily hidden by text focus. Closing it during
-- that interval (combat, profile change, /hide) must cancel the restoration.
local tools, editors, private = {}, {}, false
function addon.GuardEditor(frame,...)
    editors[frame]={...}
end
local function mouseOver(frame)
    return frame and frame.IsMouseOver and frame:IsVisible() and frame:IsMouseOver()
end
function addon.IsToolClick(button)
    if button~="LeftButton" and button~="RightButton" and button~="Button1" and button~="Button2" then
        return false
    end
    for _,frame in ipairs(tools) do
        if mouseOver(frame) then return true end
    end
    for frame in pairs(editors) do
        if mouseOver(frame) then return true end
    end
    return mouseOver(InputMonitorRecording) or mouseOver(InputMonitorPositionPicker)
        or mouseOver(addon.ConfirmationFrame()) or mouseOver(SettingsPanel)
end
function addon.HasOpenTools()
    for _,frame in ipairs(tools) do
        if frame.suspended or frame:IsVisible() then return true end
    end
    for frame in pairs(editors) do
        if frame:IsVisible() then return true end
    end
    return false
end
function addon.CloseTool(frame)
    if not frame then return end
    if frame.suspended then
        frame.suspended = nil
        if frame.finish then frame:finish() end
    else
        frame:Hide()
    end
end

function addon.SetPrivateFocus(active,focus)
    if active then
        -- Allow editing our own field. Switching to chat or a different
        -- editor discards any unsubmitted text instead of displaying it.
        for frame,boxes in pairs(editors) do
            if frame:IsVisible() and focus~=boxes[1] and focus~=boxes[2] then frame:Hide() end
        end
    end
    if private == active then return end
    private = active
    for _, frame in ipairs(tools) do
        if active and frame:IsVisible() then
            frame.suspended = true
            frame:Hide()
        elseif not active and frame.suspended then
            frame.suspended = nil
            frame:Show()
        end
    end
end

local function panel(name, protect)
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
    frame:SetScript("OnEvent", function() addon.CloseTool(frame) end)
    if protect then
        tools[#tools+1] = frame
        frame:HookScript("OnShow", function()
            addon.CheckFocus()
            if private then
                frame.suspended = true
                frame:Hide()
            end
        end)
    end
    table.insert(UISpecialFrames, name)
    return frame
end

addon.CreateToolPanel, addon.CreateToolButton = panel, button

local editor, labelEditor
function addon.CloseEditors()
    if editor then editor:Hide() end
    if labelEditor then labelEditor:Hide() end
end

function addon.EditValue(title, hint, value, accept)
    if InCombatLockdown() then return end
    addon.CloseEditors()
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
        addon.GuardEditor(f,f.box)
        f:SetScript("OnHide", function()
            f.box:SetText("")
            f.accept = nil
        end)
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

local function createLabelEditor()
    local f = panel("InputMonitorLabelEditor")
    f:SetSize(464, 224)
    f:SetPoint("CENTER")
    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -14)
    title:SetText(L.captionNames)
    local counter = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    counter:SetPoint("TOP", -48, -51)
    f.hint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.hint:SetPoint("TOP", 0, -153)
    local function close() f:Hide() end
    local function field(label, y, limit)
        local text = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        text:SetPoint("TOPLEFT", 18, y-7)
        text:SetWidth(168)
        text:SetJustifyH("LEFT")
        local box = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
        box:SetSize(242, 26)
        box:SetPoint("TOPLEFT", 196, y)
        box:SetAutoFocus(false)
        box:SetMaxLetters(limit)
        box:SetScript("OnEscapePressed", close)
        text:SetText(label)
        return box
    end
    f.shortcut = field(L.shortcut, -79, 128)
    f.nameBox = field(L.actionName, -114, 40)
    addon.GuardEditor(f,f.shortcut,f.nameBox)
    f:SetScript("OnHide", function()
        f.shortcut:SetText("")
        f.nameBox:SetText("")
        f.names, f.changed, f.keys, f.original = nil, nil, nil, nil
    end)
    local function selectName(index)
        f.index = index
        f.original = f.keys[index]
        counter:SetText((f.original and tostring(index) or L.newName).." / "..#f.keys)
        f.shortcut:SetText(f.original or "")
        f.nameBox:SetText(f.names[f.original] or "")
        f.hint:SetText(L.shortcutHint)
        f.remove:SetShown(f.original ~= nil)
        local focus = f.original and f.nameBox or f.shortcut
        focus:SetFocus()
        focus:HighlightText()
    end
    local function save()
        if InCombatLockdown() then close(); return end
        local key = addon.ParseShortcut(f.shortcut:GetText())
        local name = addon.PlainCaption(f.nameBox:GetText())
        if not key or not name then f.hint:SetText(L.invalidInput); return end
        if key ~= f.original and f.names[key] then f.hint:SetText(L.duplicateKey); return end
        if f.original then f.names[f.original] = nil end
        f.names[key] = name
        f.changed()
        close()
    end
    f.shortcut:SetScript("OnTabPressed", function() f.nameBox:SetFocus() end)
    f.shortcut:SetScript("OnEnterPressed", function() f.nameBox:SetFocus() end)
    f.nameBox:SetScript("OnTabPressed", function() f.shortcut:SetFocus() end)
    f.nameBox:SetScript("OnEnterPressed", save)
    f.previous = button(f, "<", 96, -45, 32, function()
        selectName(f.index > 1 and f.index-1 or #f.keys)
    end)
    f.next = button(f, ">", 240, -45, 32, function()
        selectName(f.index % #f.keys + 1)
    end)
    f.new = button(f, L.newName, 280, -45, 88, function() selectName(0) end)
    f.remove = button(f, L.removeName, 18, -184, 116, function()
        if InCombatLockdown() or not f.original then close(); return end
        f.names[f.original] = nil
        f.changed()
        close()
    end)
    button(f, L.apply, 196, -184, 120, save)
    button(f, CANCEL, 324, -184, 120, close)
    function f:Open(names, changed)
        self.names, self.changed, self.keys = names, changed, {}
        for key in pairs(names) do self.keys[#self.keys+1] = key end
        table.sort(self.keys)
        self.previous:SetShown(#self.keys > 0)
        self.next:SetShown(#self.keys > 0)
        self:Show()
        selectName(#self.keys > 0 and 1 or 0)
    end
    return f
end

function addon.EditCaptionLabels(db, changed)
    if InCombatLockdown() then return end
    addon.CloseEditors()
    labelEditor = labelEditor or createLabelEditor()
    labelEditor:Open(db.captionLabels, changed)
end

-- The preview has its own cells and font strings. No fake input events,
-- bindings or history entries reach the real display.
local preview
function addon.CloseDisplayTools()
    addon.CloseEditors()
    addon.CloseTool(preview)
end

function addon.RefreshPreview()
    if preview and preview:IsVisible() then preview.dirty = true end
end

-- Feed the same rules as live input, with private held keys and a private sink.
local function exampleInputs(db, board, scenario, layout)
    local rows = {}
    local function collect(device, label, identity)
        local duplicate=layout:Duplicate(rows,identity)
        if duplicate then table.remove(rows,duplicate) end
        local last = rows[#rows]
        if db.mergeRepeats and last and last.identity == identity then
            last.count = last.count+1
        else
            rows[#rows+1] = {device=device, label=label, identity=identity, count=1}
        end
    end
    local stream = addon.CreateCaptionStream(db, board, collect)
    local enabled = {keyboard=db.showKeyboard, mouse=db.showMouse, controller=db.showController}
    local function down(id, device)
        device = device or "keyboard"
        if enabled[device] then stream:Press(device, id) end
    end
    local function up(id, device) stream:Release(device or "keyboard", id) end
    local function tap(id, device)
        down(id, device)
        up(id, device)
    end
    if scenario == "move" then
        down("W")
        down("LCTRL")
        tap("Q")
        up("LCTRL")
        up("W")
    elseif scenario == "mouse" then
        down("LSHIFT")
        tap("Button4", "mouse")
        up("LSHIFT")
    elseif scenario == "sequence" then
        tap("Q")
        tap("E")
    else
        down("LCTRL")
        for _ = 1, db.mergeRepeats and 3 or 1 do tap("G") end
        up("LCTRL")
        tap("LeftButton", "mouse")
        tap("PAD1", "controller")
    end
    return rows
end

local function createPreview(db, live, directions, applyStyle)
    local f = panel("InputMonitorPreview", true)
    f:SetPoint("TOP", UIParent, "TOP", 0, -36)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function() f:StartMoving() end)
    f:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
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
    local selected = f:CreateTexture(nil, "ARTWORK")
    selected:SetHeight(2)
    selected:SetColorTexture(.34, .78, 1, 1)
    f.scenarios, f.scenario = {}, "mixed"
    local function scenario(key, label, x)
        f.scenarios[key] = button(f, label, x, -42, 122, function() f.scenario, f.dirty = key, true end)
    end
    scenario("mixed", L.exampleMix, 10)
    scenario("move", L.exampleMove, 136)
    scenario("mouse", L.exampleMouse, 262)
    scenario("sequence", L.exampleSequence, 388)
    local empty = stage:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    empty:SetPoint("CENTER")
    empty:SetText(L.noMatches)
    local samples, count = {}, 0
    f:SetScript("OnHide", function()
        f:StopMovingOrSizing()
        for _, entry in ipairs(samples) do entry.font:SetText("") end
        f.dirty = true
    end)
    local function sample(index)
        if samples[index] then return samples[index] end
        local font = stage:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        local bg = stage:CreateTexture(nil, "BACKGROUND")
        bg:SetPoint("TOPLEFT", font, "TOPLEFT", -7, 3)
        bg:SetPoint("BOTTOMRIGHT", font, "BOTTOMRIGHT", 7, -3)
        samples[index] = {font=font, backdrop=bg}
        return samples[index]
    end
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
        for _, b in pairs(f.scenarios) do b:SetShown(text) end
        selected:SetShown(text)
        for i = 1, count do
            samples[i].font:Hide()
            samples[i].font:SetText("")
            samples[i].backdrop:Hide()
        end
        count = 0
        if text then
            selected:ClearAllPoints()
            selected:SetPoint("TOPLEFT", f.scenarios[f.scenario], "BOTTOMLEFT", 5, -2)
            selected:SetPoint("TOPRIGHT", f.scenarios[f.scenario], "BOTTOMRIGHT", -5, -2)
            stage:SetSize(240,38)
            layout = addon.CreateScrollLayout(stage, directions[db.direction], db)
            local rows = exampleInputs(db, demo, f.scenario, layout)
            local stamp = db.historyMode and not layout.bar and db.historyTime and date("%H:%M:%S").."  " or ""
            count = db.historyMode and math.min(#rows, addon.HistoryLimit(db)) or #rows
            for i = 1, count do
                local row = rows[db.historyMode and #rows-i+1 or i]
                local entry = sample(i)
                entry.device = row.device
                entry.font:SetText(stamp..row.label..(row.count > 1 and " × "..row.count or ""))
                applyStyle(entry)
                entry.visible = true
                entry.font:Show()
                entry.backdrop:Show()
                layout:Add(entry)
            end
        else
            local w,h = demo:GetSize(kind)
            stage:SetSize(w,h)
        end
        empty:SetShown(text and count == 0)
        local w,h = stage:GetSize()
        local x,y = 0,0
        if text then
            -- Reserve a full cycle, including all lanes and the text backdrop.
            layout:BeginFrame()
            for i = 1, count do
                local entry = samples[db.historyMode and i or count-i+1]
                layout:Place(entry, db.historyMode and 0 or 1)
                entry.distance = 0
            end
            w,h = w + layout.left + layout.right, h + layout.top + layout.bottom
            x,y = (layout.left-layout.right)/2, (layout.bottom-layout.top)/2
        end
        local screenW,screenH = UIParent:GetSize()
        local extra = text and 32 or 0
        local scale = math.min(1, (screenW-32)/w, (screenH-82-extra)/h)
        stage:SetScale(scale)
        f:SetSize(math.max(520,w*scale+28),h*scale+64+extra)
        stage:ClearAllPoints()
        stage:SetPoint("CENTER", f, "CENTER", x, y-(16+extra/2)/scale)
        started, pulse, f.dirty = now, -1, false
    end
    f:SetScript("OnUpdate", function()
        local now = GetTime()
        if f.dirty then refresh(now) end
        local elapsed = now-started
        if f.kind == "text" then
            layout:BeginFrame()
            local delay = f.scenario == "sequence" and count > 1 and .12 or 0
            local cycle = elapsed % (db.fadeDuration + delay)
            -- Place the most recent sample closest to the anchor, also when the
            -- mixed preview loops and the first row starts a new animation.
            local newest = math.floor((elapsed/db.fadeDuration % 1) * count) + 1
            for i = 1, count do
                local index, progress = i, 0
                if not db.historyMode and delay > 0 then
                    index = count-i+1
                    progress = (cycle - (index-1)*delay) / db.fadeDuration
                elseif not db.historyMode then
                    index = (newest-i)%count + 1
                    progress = (elapsed/db.fadeDuration - (index-1)/count)%1
                end
                local entry = samples[index]
                local visible = progress >= 0 and progress < 1
                if visible ~= entry.visible then
                    entry.visible = visible
                    entry.font:SetShown(visible)
                    entry.backdrop:SetShown(visible)
                end
                if visible then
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
    if InCombatLockdown() or db.profileStore.paused then return end
    if preview and (preview:IsVisible() or preview.suspended) and (not kind or preview.kind == kind) then
        addon.CloseTool(preview)
        return
    end
    preview = preview or createPreview(db, live, directions, applyStyle)
    preview.kind = kind or "keyboard"
    preview.refresh(GetTime())
    preview:Show()
end
