local _, addon = ...
local L, tr = addon.L, addon.Translate
L.training = tr("Training","Training","Entraînement","Práctica")
L.trainingHint = tr("Practice simultaneous inputs. Your normal game bindings remain active.",
    "Übe gleichzeitige Eingaben. Deine Tastenbelegung im Spiel bleibt aktiv.",
    "Entraînez-vous à appuyer simultanément. Vos raccourcis en jeu restent actifs.",
    "Practica combinaciones simultáneas. Los atajos del juego siguen activos.")
local states = {
    ready=tr("Press the keys together","Tasten gemeinsam drücken","Appuyez simultanément","Pulsa las teclas a la vez"),
    partial=tr("Still missing","Fehlt noch","Il manque","Falta"),
    match=tr("Matched! Release all keys.","Passt! Alle Tasten loslassen.","Correct ! Relâchez tout.","¡Bien! Suelta las teclas."),
    hit=tr("Correct","Richtig","Réussi","Correcto"),
    early=tr("Released too early","Zu früh losgelassen","Relâché trop tôt","Soltaste demasiado pronto"),
    wrong=tr("Unexpected key","Falsche Taste","Touche inattendue","Tecla incorrecta"),
    paused=tr("Paused during text entry","Pause bei Texteingabe","Pause pendant la saisie","Pausa al escribir"),
    inactive=tr("Enable the required input sources","Benötigte Eingabequellen aktivieren",
        "Activez les sources nécessaires","Activa las fuentes necesarias"),
}
local score = tr("Hits %d     Misses %d","Treffer %d     Fehler %d","Réussites %d     Erreurs %d","Aciertos %d     Errores %d")
local custom = tr("Custom shortcut","Eigenes Kürzel","Raccourci libre","Atajo propio")
local presets = {"CTRL+Q","SHIFT+E","ALT+R","CTRL+SHIFT+F","CTRL+M4","PAD1+PAD2"}
local modifiers = {CTRL=true,SHIFT=true,ALT=true,META=true}
local function source(key)
    if key:match("^M%d+$") then return "showMouse" end
    if key:match("^PAD") then return "showController" end
    return "showKeyboard"
end

local function validTarget(board, text)
    local target = addon.ParseShortcut(text)
    if not target or not target:find("+",1,true) then return end
    for key in target:gmatch("[^+]+") do
        if key:match("^M%d+$") then
            if tonumber(key:sub(2))>17 then return end
        elseif key:match("^PAD") then
            if not board:GetLabel("controller",key) then return end
        elseif not modifiers[key] and not board:GetLabel("keyboard",key) then return end
    end
    return target
end

local function createTrainer(s)
    local f = addon.CreateToolPanel("InputMonitorTraining", true)
    f:SetSize(520,265)
    f:SetPoint("TOP",UIParent,"TOP",0,-70)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function() f:StartMoving() end)
    f:SetScript("OnDragStop",function() f:StopMovingOrSizing() end)
    local function label(y, style)
        local text=f:CreateFontString(nil,"OVERLAY",style)
        text:SetPoint("TOP",0,-y)
        text:SetWidth(492)
        text:SetJustifyH("CENTER")
        return text
    end
    label(13,"GameFontNormal"):SetText(L.training)
    f.prompt=label(50,"GameFontNormalLarge")
    f.feedback=label(89,"GameFontHighlight")
    f.score=label(121,"GameFontHighlightSmall")
    label(199,"GameFontHighlightSmall"):SetText(L.trainingHint)
    f.notice=label(233,"GameFontNormalSmall")
    f.notice:SetText(tr("Statistics include this practice.", "Die laufende Statistik zählt diese Übung mit.",
        "Cette séance est incluse dans les statistiques.", "Las estadísticas incluyen esta práctica."))

    function f:Feedback(state, detail)
        self.state=state
        local color="|cff9cdbff"
        if state=="hit" or state=="match" then color="|cff78ecaf"
        elseif state=="wrong" or state=="early" then color="|cffff977e" end
        self.feedback:SetText(color..states[state]..(detail and " · "..detail or "").."|r")
        self.score:SetText(score:format(self.hits,self.misses))
    end

    function f:Available()
        for key in pairs(self.required) do
            if not s.db[source(key)] then return false end
        end
        return true
    end

    function f:ClearAttempt()
        self.down,self.pressed,self.done={},{},false
        self:Feedback(s.focused and "paused" or (self:Available() and "ready" or "inactive"))
    end

    function f:SetTarget(target)
        self.target,self.required=target,{}
        for key in target:gmatch("[^+]+") do self.required[key]=true end
        self.prompt:SetText((target:gsub("%+","  +  ")))
        self:ClearAttempt()
    end

    function f:Forget(device)
        for _,entry in pairs(self.down) do
            if entry.device==device then self:ClearAttempt(); return end
        end
        if not self:Available() then self:ClearAttempt() end
    end

    function f:Press(device,id,key)
        if not self:Available() then self:Feedback("inactive"); return end
        local identity=device.."."..id
        if not next(self.down) then self:ClearAttempt() end
        self.down[identity]={device=device}
        if self.done then return end
        if not self.required[key] or self.pressed[key] then
            self.done=true
            self.misses=self.misses+1
            self:Feedback("wrong",(key:gsub("|","||")))
            return
        end
        self.pressed[key]=true
        local missing={}
        for part in self.target:gmatch("[^+]+") do
            if not self.pressed[part] then missing[#missing+1]=part end
        end
        if #missing==0 then self:Feedback("match")
        else self:Feedback("partial",table.concat(missing," + ")) end
    end

    -- Show a match at once, but award it on release so extra held keys
    -- cannot turn one attempt into both a hit and a miss.
    function f:Release(device,id)
        local identity=device.."."..id
        if not self.down[identity] then return end
        self.down[identity]=nil
        if self.done then return end
        self.done=true
        if self.state=="match" then
            self.hits=self.hits+1
            self:Feedback("hit")
        else
            self.misses=self.misses+1
            self:Feedback("early")
        end
    end

    local function step(direction)
        f.index=(f.index-1+direction)%#presets+1
        f:SetTarget(presets[f.index])
    end
    local button=addon.CreateToolButton
    f.previous=button(f,"<",18,-151,59,function() step(-1) end)
    f.next=button(f,">",443,-151,59,function() step(1) end)
    f.custom=button(f,custom,88,-151,344,function()
        addon.EditValue(custom,"CTRL+Q  ·  SHIFT+M4  ·  PAD1+PAD2",f.target,function(value)
            local target=validTarget(s.board,value)
            -- The editor itself can suspend the trainer during text entry.
            if not target or #target>40 or s.training~=f then return false end
            f:SetTarget(target)
            return true
        end)
    end)
    button(f,"×",479,-8,30,function() f:Hide() end)
    function f.finish()
        s.training=nil
        f.hits,f.misses=0,0
        f:SetTarget(presets[1])
        s.changed()
    end
    f:SetScript("OnHide",function()
        f:StopMovingOrSizing()
        if not f.suspended then f.finish() end
    end)
    return f
end

function addon.ToggleTraining(s)
    if s.training then addon.CloseTool(s.training); return end
    if InCombatLockdown() or addon.IsHidden(s.db) then return end
    addon.CloseTool(s.panel)
    s.trainer=s.trainer or createTrainer(s)
    s:Focus(GetCurrentKeyBoardFocus()~=nil)
    local f=s.trainer
    f.hits,f.misses,f.index=0,0,1
    f:SetTarget(presets[1])
    s.training=f
    f.notice:SetShown(s.running)
    f:Show()
    s.changed()
end
