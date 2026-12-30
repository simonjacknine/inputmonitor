local _, addon = ...
local L, tr = addon.L, addon.Translate
local ROWS, LIMIT, WINDOW = 10, 256, 10
local devices = {keyboard=L.showKeyboard, mouse=L.showMouse, controller=L.showController}
local reasons = {
    none=tr("Device only","Nur Gerät","Appareil seul","Solo dispositivo"),
    include=tr("Outside selection","Nicht ausgewählt","Hors sélection","Fuera de la selección"),
    exclude=tr("Excluded","Ausgeblendet","Exclu","Excluido"),
    mode=tr("Input mode","Eingabemodus","Mode de saisie","Modo de entrada"),
    hidden=tr("Visibility rule","Sichtbarkeitsregel","Visibilité","Visibilidad"),
    textOff=tr("Text off","Text aus","Texte désactivé","Texto desactivado"),
}
L.diagnostics = tr("Input diagnostics","Eingabediagnose","Diagnostic des entrées","Diagnóstico de entradas")
L.diagnosticHint = tr("Last 10 seconds, only while open. Text focus or closing the window clears the timeline.",
    "Letzte 10 Sekunden, nur bei offenem Fenster. Textfokus oder Schließen löscht die Zeitleiste.",
    "10 dernières secondes, fenêtre ouverte. La saisie de texte ou la fermeture efface la liste.",
    "Últimos 10 segundos con la ventana abierta. Escribir texto o cerrar la ventana borra la lista.")
local paused = tr("Paused during text entry","Pausiert bei Texteingabe","Pause pendant la saisie","En pausa al escribir")
local freeze = tr("Freeze","Einfrieren","Figer","Congelar")
local resume = tr("Resume","Fortsetzen","Reprendre","Reanudar")
local overlap = tr("Overlap","Überlappung","Simultané","Simultáneo")
local down = tr("Press","Drücken","Appui","Pulsar")
local up = tr("Release","Loslassen","Relâchement","Soltar")
local missing = tr("No controller detected","Kein Controller erkannt","Aucune manette détectée","Sin mando detectado")

local Diagnostic = {}
Diagnostic.__index = Diagnostic

function addon.CreateDiagnostics(db, changed)
    return setmetatable({db=db, changed=changed, rows={}, held={}, page=0}, Diagnostic)
end

function Diagnostic:Clear()
    self.rows, self.held, self.page, self.frozen = {}, {}, 0, nil
    self.pad, self.padID, self.axisPage = nil, nil, 0
    if self.panel then self:Render() end
end

function Diagnostic:Focus(focused)
    if self.focused == focused then return end
    self.focused = focused
    if focused then self:Clear() end
end

function Diagnostic:Forget(device)
    for key, row in pairs(self.held) do
        if row.device == device then self.held[key] = nil end
    end
    if device == "controller" then self.pad, self.padID = nil, nil end
end

function Diagnostic:Prune(now)
    while self.rows[1] and now - self.rows[1].time > WINDOW do table.remove(self.rows, 1) end
end

function Diagnostic:Append(row)
    self:Prune(row.time)
    if #self.rows >= LIMIT then table.remove(self.rows,1) end
    self.rows[#self.rows+1] = row
end

function Diagnostic:Press(device, id, reason, momentary)
    if self.frozen or self.focused then return end
    if device == "mouse" and self.panel.IsMouseOver and self.panel:IsMouseOver() then return end
    local key = device.."."..id
    if self.held[key] then return end
    local row = {device=device, id=id, time=GetTime(), reason=reason}
    for _, held in pairs(self.held) do
        held.overlap, row.overlap = true, true
    end
    self.held[key] = row
    self:Append(row)
    if momentary then self:Release(device, id) end
end

function Diagnostic:Release(device, id, reason)
    if self.frozen or self.focused then return end
    local key = device.."."..id
    local held = self.held[key]
    if not held then return end
    self.held[key] = nil
    local now = GetTime()
    self:Append({device=device, id=id, time=now, duration=now-held.time,
        overlap=held.overlap, reason=held.reason or reason})
end

function Diagnostic:ReadPad(padID, pad)
    if not self.frozen and not self.focused then
        self.padID, self.pad = padID, pad
    end
end

local function safe(value)
    return tostring(value):gsub("|","||")
end

local function deviceInfo(db, pad, padID)
    local names, axes = {}, {}
    if db.showKeyboard then names[#names+1] = L.showKeyboard end
    if db.showMouse then names[#names+1] = L.showMouse end
    if db.showController then
        if pad then
            names[#names+1] = ("%s #%d"):format(safe(pad.name or L.showController), padID)
            for i=1,pad.axes and pad.axisCount or 0 do
                local label = C_GamePad.AxisIndexToConfigName and C_GamePad.AxisIndexToConfigName(i-1)
                axes[#axes+1] = ("%s %.2f"):format(safe(label or "#"..i), pad.axes[i] or 0)
            end
            for i=1,pad.sticks and pad.stickCount or 0 do
                local stick = pad.sticks[i]
                if stick then axes[#axes+1] = ("S%d %.2f/%.2f"):format(i,stick.x or 0,stick.y or 0) end
            end
        end
        local ids = C_GamePad and C_GamePad.GetAllDeviceIDs and C_GamePad.GetAllDeviceIDs()
        for _,id in ipairs(ids or {}) do
            if not pad or id ~= padID then names[#names+1] = L.showController.." #"..id end
        end
        if not pad and (not ids or #ids==0) then names[#names+1] = missing end
    end
    return table.concat(names,"   ·   "), axes
end

function Diagnostic:Render()
    local f = self.panel
    local now = self.frozen or GetTime()
    self:Prune(now)
    local pages = math.max(1,math.ceil(#self.rows/ROWS))
    self.page = math.min(self.page,pages-1)
    f.count:SetText(("%d / %d"):format(self.page+1,pages))
    f.freeze:SetText(self.frozen and resume or freeze)
    f.hint:SetText(self.focused and paused or L.diagnosticHint)
    if self.focused or not self.open then
        f.nextAxes:Hide()
        f.devices:SetText("")
        f.axes:SetText("")
    else
        local names, axes = deviceInfo(self.db,self.pad,self.padID)
        f.devices:SetText(names)
        local pagesOfAxes = math.max(1,math.ceil(#axes/4))
        self.axisPage = self.axisPage % pagesOfAxes
        local start = self.axisPage*4+1
        f.axes:SetText(table.concat(axes,"   ",start,math.min(#axes,start+3)))
        f.nextAxes:SetShown(pagesOfAxes>1)
    end
    for i, line in ipairs(f.lines) do
        local row = self.rows[#self.rows-self.page*ROWS-i+1]
        if row then
            local color = row.duration and "|cff9fbbd6" or "|cff57d8ff"
            local detail = row.duration and ("%.0f ms"):format(row.duration*1000) or ""
            if row.overlap then detail=detail.."  "..overlap end
            line[1]:SetText(("%.2f s"):format(row.time-now))
            line[2]:SetText(devices[row.device])
            line[3]:SetText(color..(row.duration and up or down).."|r  "..safe(row.id))
            line[4]:SetText(detail)
            line[5]:SetText(row.reason and "|cffffcb78"..reasons[row.reason].."|r" or "")
        else
            for _,label in ipairs(line) do label:SetText("") end
        end
    end
end

local function createPanel(self)
    local f = addon.CreateToolPanel("InputMonitorDiagnostics", true)
    f:SetSize(710,396)
    f:SetPoint("CENTER")
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function() f:StartMoving() end)
    f:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    function f.finish()
        self.open = false
        self:Clear()
        self.changed()
    end
    f:SetScript("OnHide", function()
        f:StopMovingOrSizing()
        if not f.suspended then f.finish() end
    end)
    local function label(x,y,w,style)
        local text = f:CreateFontString(nil,"OVERLAY",style or "GameFontHighlightSmall")
        text:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y)
        text:SetJustifyH("LEFT")
        text:SetWidth(w)
        text:SetWordWrap(false)
        return text
    end
    label(16,14,450,"GameFontNormalLarge"):SetText(L.diagnostics.."  ·  10 s")
    f.devices = label(16,44,666,"GameFontNormal")
    f.axes = label(16,66,606)
    f.lines = {}
    for i=1,ROWS do
        local y = 96+(i-1)*21
        f.lines[i] = {label(16,y,62),label(82,y,96),label(182,y,180),label(366,y,166),label(536,y,164)}
    end
    f.hint = label(16,314,678)
    f.count = label(344,357,70,"GameFontNormal")
    local function button(text,x,y,w,click)
        return addon.CreateToolButton(f,text,x,-y,w,click)
    end
    button("×",664,8,32,function() f:Hide() end)
    f.nextAxes = button(">",654,60,40,function() self.axisPage=self.axisPage+1; self:Render() end)
    f.freeze = button(freeze,16,350,144,function()
        if self.focused then return end
        if self.frozen then self.frozen, self.held, self.page = nil, {}, 0
        else self.frozen = GetTime() end
        self:Render()
    end)
    f.clear = button(tr("Clear","Löschen","Effacer","Borrar"),166,350,112,function() self:Clear() end)
    button("<",292,350,42,function() self.page=math.max(0,self.page-1); self:Render() end)
    f.older = button(">",418,350,42,function() self.page=self.page+1; self:Render() end)
    button(tr("Close","Schließen","Fermer","Cerrar"),558,350,136,function() f:Hide() end)
    local elapsed=0
    f:SetScript("OnUpdate",function(_,dt)
        self:Focus(GetCurrentKeyBoardFocus() ~= nil)
        elapsed = elapsed + dt
        if elapsed >= .1 and not self.frozen then self:Render(); elapsed=0 end
    end)
    return f
end

function Diagnostic:Close()
    addon.CloseTool(self.panel)
end

function Diagnostic:Toggle()
    if self.open then self:Close(); return end
    if InCombatLockdown() or addon.IsHidden(self.db) then return end
    self.panel = self.panel or createPanel(self)
    self.open, self.focused = true, GetCurrentKeyBoardFocus() ~= nil
    self:Clear()
    self.panel:Show()
    self.changed()
end
