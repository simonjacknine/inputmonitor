local _, addon = ...
local L, tr = addon.L, addon.Translate
L.statistics = tr("Session statistics","Sitzungsstatistik","Statistiques de session","Estadísticas de sesión")
L.statisticsHint = tr("Start a local session, view key frequencies and compare saved totals.",
    "Lokale Sitzung starten, Tastenhäufigkeit anzeigen und gespeicherte Summen vergleichen.",
    "Démarrer une session locale, afficher la fréquence des touches et comparer les totaux.",
    "Inicia una sesión local, consulta la frecuencia de las teclas y compara los totales.")
local start = tr("Start","Starten","Démarrer","Iniciar")
local resume = tr("Resume","Fortsetzen","Reprendre","Reanudar")
local pause = tr("Pause","Pausieren","Pause","Pausar")
local running = tr("Recording","Läuft","En cours","En curso")
local paused = tr("Paused","Pausiert","En pause","En pausa")
local focus = tr("Paused during text entry","Pause bei Texteingabe","Pause pendant la saisie","Pausa al escribir")
local disabled = tr("Enable InputMonitor first","Zuerst InputMonitor aktivieren","Activez InputMonitor","Activa InputMonitor")
local current = tr("Current session","Aktuelle Sitzung","Session actuelle","Sesión actual")
local combinations = tr("Combinations","Kombinationen","Combinaisons","Combinaciones")
local archive = tr("Saved","Gespeichert","Enregistrées","Guardadas")
local empty = tr("No saved sessions","Keine gespeicherten Sitzungen","Aucune session enregistrée","Sin sesiones guardadas")
local privacy = tr("Closing keeps the session running. Pause at any time with /inputmonitor stats stop.",
    "Die Sitzung läuft nach dem Schließen weiter. Jederzeit pausieren mit /inputmonitor stats stop.",
    "La session continue après fermeture. Pour la mettre en pause, tapez /inputmonitor stats stop.",
    "La sesión sigue al cerrar. Puedes pausarla en cualquier momento con /inputmonitor stats stop.")
local notStarted = tr("Press Start to count inputs. Save keeps only local totals.",
    "Starten beginnt die Messung. Speichern sichert nur lokale Summen.",
    "Démarrer lance la mesure. Seuls les totaux locaux sont enregistrés.",
    "Iniciar comienza la medición. Solo se guardan totales locales.")
local saved = tr("Totals saved locally","Summen lokal gespeichert","Totaux enregistrés localement","Totales guardados localmente")
local full = tr("Archive full. Delete a saved session first.","Archiv voll. Lösche zuerst eine gespeicherte Sitzung.",
    "Archive pleine. Supprimez une session.","Archivo lleno. Borra una sesión.")
local needInput = tr("No new inputs to save","Keine neuen Eingaben zum Speichern","Aucune nouvelle entrée","Sin entradas nuevas")
local heat = tr("Heatmap","Heatmap","Carte thermique","Mapa de calor")
local heatHint = tr("Enable the keyboard diagram to see the heatmap.",
    "Aktiviere die Tastatur in der Geräteansicht, um die Heatmap zu sehen.",
    "Activez le schéma du clavier pour voir la carte thermique.",
    "Activa la vista del teclado para ver el mapa de calor.")
local low = tr("Rare","Selten","Rare","Poco")
local high = tr("Frequent","Häufig","Fréquent","Frecuente")
local shortcutTitle = tr("Top shortcuts · current session","Häufige Kombinationen · aktuelle Sitzung",
    "Raccourcis fréquents · session actuelle","Atajos frecuentes · sesión actual")
local labels = {L.showKeyboard,L.showMouse,L.showController}
local devices = {"keyboard","mouse","controller"}
local columns = {
    tr("Device","Gerät","Appareil","Dispositivo"),
    tr("Count","Anzahl","Total","Total"),
    "/ min", "Ø ms", tr("Time","Zeit","Durée","Tiempo"),
}
local confirmReset = tr("Clear current statistics and heatmap?","Aktuelle Statistik und Heatmap löschen?",
    "Effacer les statistiques actuelles et la carte thermique ?","¿Borrar la estadística actual y el mapa de calor?")
local confirmOne = tr("Delete saved session B?","Gespeicherte Sitzung B löschen?",
    "Supprimer la session B ?","¿Borrar la sesión B?")
local confirmAll = tr("Delete current and all saved statistics?","Aktuelle und alle gespeicherten Statistiken löschen?",
    "Effacer les statistiques actuelles et enregistrées ?","¿Borrar todas las estadísticas actuales y guardadas?")
local delete = tr("Delete","Löschen","Supprimer","Borrar")
local newSession = tr("New session","Neue Sitzung","Nouvelle session","Nueva sesión")
local resumeTotals = tr("Resume totals","Summen fortsetzen","Reprendre les totaux","Retomar totales")
local previousHint = tr("Only unsaved totals remain from the previous profile. Resume them or start a new session.",
    "Vom letzten Profil sind nur ungespeicherte Summen übrig. Fortsetzen oder neu starten.",
    "Seuls les totaux non enregistrés du profil précédent restent. Reprenez-les ou recommencez.",
    "Solo quedan los totales sin guardar del perfil anterior. Retómalos o empieza de nuevo.")
local discard = tr("Discard the previous totals and start a new session?",
    "Vorherige Summen verwerfen und neue Sitzung starten?",
    "Supprimer les anciens totaux et démarrer une session ?","¿Borrar los totales anteriores e iniciar otra sesión?")
local trim = tr("Clean up (%d)","Bereinigen (%d)","Nettoyer (%d)","Limpiar (%d)")
local trimQuestion = tr("Delete the %d oldest saved sessions? The 20 most recent saves will remain.",
    "Die %d ältesten gespeicherten Sitzungen löschen? Die 20 neuesten bleiben erhalten.",
    "Supprimer les %d sessions les plus anciennes ? Les 20 dernières seront conservées.",
    "¿Borrar las %d sesiones más antiguas? Se conservarán las 20 más recientes.")
local recording = tr("Recording inputs","Messung läuft","Mesure en cours","Medición en curso")

function addon.CreateRecordingButton(s)
    local button=CreateFrame("Button","InputMonitorRecording",UIParent,"UIPanelButtonTemplate")
    button:SetSize(270,24)
    button:SetPoint("TOP",UIParent,"TOP",0,-18)
    button:SetFrameStrata("HIGH")
    button:SetText("|cff7ce5bb"..recording.."|r  ·  "..pause)
    button:SetScript("OnClick",function()
        s:SetRunning(false)
        if s.panel and s.panel:IsVisible() then s.panel:Refresh() end
    end)
    return button
end

-- A popup must not retain an archive row or a pending action once closed.
local popupKey = "INPUTMONITOR_CONFIRM_ACTION"
local pending
function addon.ConfirmationFrame()
    return pending and pending.frame
end
function addon.CancelConfirmation(owner)
    if pending and (not owner or pending.owner == owner) then
        local frame=pending.frame
        pending = nil
        if frame then frame:Hide() end
    end
end

function addon.ConfirmAction(owner,question,label,action)
    if InCombatLockdown() then return end
    addon.CancelConfirmation()
    local dialog = {text=question,button1=label,button2=CANCEL,timeout=0,whileDead=true,hideOnEscape=true}
    pending = {dialog=dialog, owner=owner, action=action}
    function dialog.OnAccept()
        if not pending or pending.dialog~=dialog then return end
        local request=pending
        pending=nil
        if request.owner:IsVisible() and not InCombatLockdown() then request.action() end
    end
    function dialog.OnCancel()
        if pending and pending.dialog==dialog then pending=nil end
    end
    dialog.OnHide=dialog.OnCancel
    StaticPopupDialogs[popupKey]=dialog
    pending.frame=StaticPopup_Show(popupKey)
end

local function timeLabel(seconds)
    return ("%02d:%02d:%02d"):format(math.floor(seconds/3600),math.floor(seconds/60)%60,math.floor(seconds)%60)
end

local function createPanel(s)
    local f = addon.CreateToolPanel("InputMonitorStats", true)
    f:SetSize(744,444)
    f:SetPoint("CENTER")
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function() f:StartMoving() end)
    f:SetScript("OnDragStop",function() f:StopMovingOrSizing() end)
    local function text(x,y,width,style,justify)
        local font = f:CreateFontString(nil,"OVERLAY",style or "GameFontHighlightSmall")
        font:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y)
        font:SetWidth(width)
        font:SetJustifyH(justify or "LEFT")
        font:SetWordWrap(false)
        return font
    end
    local function fill(x,y,w,h,r,g,b)
        local t = f:CreateTexture(nil,"ARTWORK")
        t:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y)
        t:SetSize(w,h)
        t:SetColorTexture(r,g,b,1)
    end
    local function button(label,x,y,w,click)
        return addon.CreateToolButton(f,label,x,-y,w,click)
    end
    text(18,16,334,"GameFontNormalLarge"):SetText(L.statistics)
    f.status = text(358,18,330,"GameFontHighlight","RIGHT")
    button("×",696,11,30,function() f:Hide() end)

    local function compareSide(x,letter)
        local side = {index=0, rows={}}
        fill(x,90,350,181,.056,.087,.13)
        fill(x,90,350,2,.19,.56,.74)
        text(x+10,102,18,"GameFontNormal"):SetText(letter)
        side.title = text(x+59,102,250,"GameFontHighlight","CENTER")
        local function cycle(step)
            addon.CancelConfirmation(f)
            local n=#s.saved
            if n==0 then return end
            repeat
                if letter=="A" then side.index=(side.index+step)%(n+1)
                else side.index=(side.index-1+step)%n+1 end
            until letter=="B" or side.index~=f.right.index
            if letter=="B" and side.index==f.left.index then f.left.index=0 end
            f:Refresh()
        end
        side.prev=button("<",x+26,96,28,function() cycle(-1) end)
        side.next=button(">",x+314,96,28,function() cycle(1) end)
        local widths = {92,54,60,54,70}
        for row=0,3 do
            local fields, offset={},x+9
            for i,width in ipairs(widths) do
                local style = row==0 and "GameFontNormalSmall" or "GameFontHighlightSmall"
                fields[i] = text(offset,131+row*25,width,style,i==1 and "LEFT" or "RIGHT")
                if row==0 then fields[i]:SetText(columns[i]) end
                offset=offset+width
            end
            side.rows[row]=fields
        end
        side.chords = text(x+9,243,330,"GameFontNormalSmall")
        return side
    end
    f.left, f.right = compareSide(16,"A"),compareSide(378,"B")
    local function showSide(side, live)
        local index=side.index
        local data=side==f.left and index==0 and live or s.saved[index]
        side.title:SetText(not data and empty or index==0 and current or ("#%d   %s"):format(index,data.date))
        side.prev:SetShown(#s.saved>=2)
        side.next:SetShown(#s.saved>=2)
        for i,device in ipairs(devices) do
            local fields, row = side.rows[i], data and data[device]
            fields[1]:SetText(labels[i])
            fields[2]:SetText(row and tostring(row.count) or "–")
            fields[3]:SetText(row and row.seconds>0 and ("%.1f"):format(row.count*60/row.seconds) or "–")
            fields[4]:SetText(row and row.completed>0 and ("%.0f"):format(row.hold*1000/row.completed) or "–")
            fields[5]:SetText(row and timeLabel(row.seconds) or "–")
        end
        side.chords:SetText(data and combinations.."   "..data.chords or "")
    end

    local function confirm(question, action, label)
        addon.ConfirmAction(f,question,label or delete,function()
            action()
            f:ResetComparison()
            f:Refresh()
        end)
    end
    f.record=button(start,16,49,139,function()
        if s.previous then
            confirm(discard,function()
                if not addon.IsHidden(s.db) then s:Reset(); s:SetRunning(true) end
            end,newSession)
            return
        end
        s:SetRunning(not s.running)
        f.messageUntil=nil
        f.left.index=0
        f:Refresh()
    end)
    f.reset=button(tr("Reset session","Zurücksetzen","Réinitialiser","Reiniciar"),160,49,132,function()
        confirm(confirmReset,function() s:Reset() end)
    end)
    f.save=button(tr("Save & stop","Speichern & Stopp","Enregistrer et finir","Guardar y parar"),297,49,154,function()
        if s:Save() then
            f:ResetComparison()
            f:Refresh()
            f:Message(saved)
        else f:Message(#s.saved>=s.limit and full or needInput) end
    end)
    f.resumeTotals=button(resumeTotals,297,49,154,function()
        if not s.previous or addon.IsHidden(s.db) then return end
        s.live,s.previous,s.unsaved=s.previous,nil,true
        s:SetRunning(true)
        f:ResetComparison()
        f:Refresh()
    end)
    f.heat=button(heat,456,49,132,function()
        s:SetHeat(not s.heat)
        f:Refresh()
        if s.heat and not (s.db.showKeyboard and s.db.showDeviceOverlay and s.db.showKeyboardDiagram) then
            f:Message(heatHint)
        end
    end)
    button(L.training,593,49,135,function() f:Hide(); addon.ToggleTraining(s) end)

    text(18,289,428,"GameFontNormal"):SetText(shortcutTitle)
    text(454,290,74,nil,"RIGHT"):SetText(low)
    for i,c in ipairs(addon.HeatColors) do fill(516+i*17,291,15,10,unpack(c)) end
    text(627,290,94):SetText(high)
    f.top={}
    for i=1,3 do f.top[i]=text(18+(i-1)*238,318,228,"GameFontHighlight") end
    f.hint=text(18,350,708)
    f.capacity=text(18,401,145,"GameFontNormalSmall")
    f.trim=button("",164,393,138,function()
        local count=#s.overflow
        if count>0 then
            confirm(trimQuestion:format(count),function()
                if #s.overflow==count then s:TrimArchive() end
            end)
        end
    end)
    f.deleteOne=button(tr("Delete B","B löschen","Supprimer B","Borrar B"),310,393,150,function()
        local index=f.right.index
        local item=s.saved[index]
        if item then
            confirm(confirmOne,function() if s.saved[index]==item then s:Delete(index) end end)
        end
    end)
    f.deleteAll=button(tr("Delete all statistics","Alle Statistiken löschen","Tout supprimer","Borrar estadísticas"),
        470,393,256,function() confirm(confirmAll,function() s:DeleteAll() end) end)

    function f:ResetComparison()
        addon.CancelConfirmation(f)
        self.messageUntil=nil
        self.left.index=0
        self.right.index=#s.saved>0 and 1 or 0
    end
    function f:Message(message)
        self.messageUntil=GetTime()+3
        self.hint:SetText(message)
    end
    function f:Refresh()
        local hidden=addon.IsHidden(s.db)
        self.status:SetText(hidden and disabled or s.running and (s.focused and focus or "|cff7ce5bb"..running.."|r") or paused)
        self.record:SetText(s.previous and newSession or s.running and pause or
            (s.live.keyboard.count>0 or s.live.mouse.count>0 or s.live.controller.count>0) and resume or start)
        self.save:SetShown(not s.previous)
        self.resumeTotals:SetShown(s.previous~=nil)
        self.heat:SetText((s.heat and "|cff7ce5bb+ " or "")..heat..(s.heat and "|r" or ""))
        self.deleteOne:SetShown(#s.saved>0)
        self.capacity:SetText(("%s  %d / %d"):format(archive,#s.saved+#s.overflow,s.limit))
        self.trim:SetShown(#s.overflow>0)
        self.trim:SetText(trim:format(#s.overflow))
        local live = s:Report()
        showSide(self.left,live)
        showSide(self.right,live)
        for i,label in ipairs(self.top) do
            local item = not hidden and s:Top()[i]
            label:SetText(item and ("|cff71d4ff%d ×|r  %s"):format(item.count,item.key) or "–")
        end
        if GetTime()>=(self.messageUntil or 0) then
            self.hint:SetText(s.previous and previousHint or s.running and privacy or notStarted)
        end
    end
    f:SetScript("OnHide",function()
        f:StopMovingOrSizing()
        addon.CancelConfirmation(f)
        for _,label in ipairs(f.top) do label:SetText("") end
        for _,side in ipairs({f.left,f.right}) do
            side.title:SetText("")
            side.chords:SetText("")
            for _,fields in ipairs(side.rows) do
                for i=2,#fields do fields[i]:SetText("") end
            end
        end
    end)
    f:HookScript("OnShow",function() if f:IsVisible() then f:Refresh() end end)
    local elapsed=0
    f:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=.25 then elapsed=0; f:Refresh() end
    end)
    return f
end

function addon.ToggleStatistics(s)
    if s.panel and (s.panel:IsVisible() or s.panel.suspended) then addon.CloseTool(s.panel); return end
    if InCombatLockdown() then return end
    addon.CloseTool(s.trainer)
    s.panel = s.panel or createPanel(s)
    s.panel:ResetComparison()
    s.panel:Show()
end
