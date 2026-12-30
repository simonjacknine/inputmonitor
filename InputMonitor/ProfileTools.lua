local _, addon = ...
local L,tr = addon.L,addon.Translate
L.privacy=tr("Privacy & local data","Datenschutz und lokale Daten","Confidentialité et données locales","Privacidad y datos locales")
L.exportProfile=tr("Export appearance","Darstellung exportieren","Exporter l’apparence","Exportar apariencia")
L.importProfile=tr("Import appearance","Darstellung importieren","Importer l’apparence","Importar apariencia")

local deleteProfile=tr("Delete profile","Profil löschen","Supprimer le profil","Borrar perfil")
local detach=tr("Detach profile (%d)","Zuordnungen lösen (%d)","Détacher ce profil (%d)","Desvincular perfil (%d)")
local detachQuestion=tr("Remove this profile’s character and specialization assignments? The profile will be kept.",
    "Charakter- und Spezialisierungszuordnungen dieses Profils entfernen? Das Profil bleibt erhalten.",
    "Retirer les attributions de ce profil aux personnages et spécialisations ? Le profil sera conservé.",
    "¿Quitar las asignaciones de personaje y especialización de este perfil? Se conservará el perfil.")
local clearBindings=tr("Clear all assignments","Alle Zuordnungen löschen","Retirer les attributions","Borrar asignaciones")
local erase=tr("Erase all local data","Alle lokalen Daten löschen","Effacer mes données","Borrar todos los datos")
local removeQuestion=tr("Delete this profile and all its assignments?",
    "Dieses Profil und alle seine Zuordnungen löschen?",
    "Supprimer ce profil et toutes ses attributions ?","¿Borrar este perfil y todas sus asignaciones?")
local clearQuestion=tr("Remove all character and specialization assignments? Profiles are kept.",
    "Alle Charakter- und Spezialisierungszuordnungen entfernen? Die Profile bleiben erhalten.",
    "Retirer les attributions des personnages et spécialisations ? Les profils sont conservés.",
    "¿Quitar todas las asignaciones de personaje y especialización? Se conservarán los perfiles.")
local eraseQuestion=tr("Erase every InputMonitor profile, assignment and statistic on this account? The display will be disabled.",
    "Alle Profile, Zuordnungen und Statistiken von InputMonitor auf diesem Account löschen? Die Anzeige wird deaktiviert.",
    "Effacer tous les profils, attributions et statistiques de ce compte ? L’affichage sera désactivé.",
    "¿Borrar todos los perfiles, asignaciones y estadísticas de InputMonitor de esta cuenta? Se desactivará la pantalla.")
local counts=tr("%d profiles   ·   %d assignments   ·   %d saved sessions",
    "%d Profile   ·   %d Zuordnungen   ·   %d gespeicherte Sitzungen",
    "%d profils   ·   %d attributions   ·   %d sessions enregistrées",
    "%d perfiles   ·   %d asignaciones   ·   %d sesiones guardadas")
local privacyHint=tr("The Default profile is kept. Erasing all data resets it too. Backups are separate.",
    "Das Profil Default bleibt bestehen. „Alle lokalen Daten löschen“ setzt auch Default zurück. Backups bleiben erhalten.",
    "Le profil Default reste disponible. L’effacement total le réinitialise. Les copies de sauvegarde sont distinctes.",
    "El perfil Default se conserva. El borrado total lo restablece. Las copias de seguridad son independientes.")
local localHint=tr("Saved totals are shared across profiles. Manage individual sessions in Statistics.",
    "Gespeicherte Summen gelten für alle Profile. Einzelne Sitzungen unter Statistik verwalten.",
    "Les totaux enregistrés sont communs aux profils. Gérez les sessions dans les statistiques.",
    "Los totales guardados son comunes a los perfiles. Gestiona las sesiones en Estadísticas.")
local importHint=tr("Paste an IM1 code and review its display settings before creating a new profile.",
    "IM1-Code einfügen und die Anzeigeoptionen prüfen. Der Import erstellt ein neues Profil.",
    "Collez un code IM1 et vérifiez les options d’affichage avant de créer un profil.",
    "Pega un código IM1 y revisa los ajustes de visualización antes de crear un perfil.")
local exportHint=tr("Copy the selected code. Names, personal key lists, assignments and statistics stay local.",
    "Markierten Code kopieren. Namen, eigene Tastenlisten, Zuordnungen und Statistiken bleiben lokal.",
    "Copiez le code sélectionné. Noms, touches personnalisées, attributions et statistiques restent locaux.",
    "Copia el código seleccionado. Los nombres, las teclas propias, las asignaciones y las estadísticas se quedan aquí.")
local review=tr("Review","Prüfen","Vérifier","Revisar")
local create=tr("Create profile","Profil erstellen","Créer un profil","Crear perfil")
local confirmImport=tr("Apply these changes to the new profile?",
    "Diese Änderungen für das neue Profil übernehmen?",
    "Appliquer ces changements au nouveau profil ?",
    "¿Aplicar estos cambios al nuevo perfil?")
local button=addon.CreateToolButton

local function label(f,x,y,width,style)
    local text=f:CreateFontString(nil,"OVERLAY",style or "GameFontHighlightSmall")
    text:SetWidth(width)
    text:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y)
    text:SetJustifyH("LEFT")
    return text
end

local function window(name,height,guard)
    local f=addon.CreateToolPanel(name,guard)
    f:SetPoint("CENTER")
    f:SetSize(568,height)
    f.title=label(f,18,16,480,"GameFontNormalLarge")
    button(f,"×",520,-10,30,function() f:Hide() end)
    return f
end

local function count(t,profile)
    local n=0
    for _,name in pairs(t) do
        if not profile or profile==name then n=n+1 end
    end
    return n
end

local function createPrivacy(store,profiles,sessions)
    local f=window("InputMonitorPrivacy",344,true)
    f.title:SetText(L.privacy)
    f.counts=label(f,18,51,530,"GameFontNormal")
    f.selected=label(f,64,100,286,"GameFontHighlight")
    f.selected:SetWordWrap(false)
    local function step(delta)
        addon.CancelConfirmation(f)
        f.index=(f.index-1+delta)%#f.names+1
        local name=f.names[f.index]
        f.selected:SetText(name)
        f.delete:SetShown(name~="Default")
        local linked=count(store.characters,name)+count(store.specs,name)
        f.detach:SetText(detach:format(linked))
        f.detach:SetShown(linked>0)
    end
    f.prev=button(f,"<",18,-95,34,function() step(-1) end)
    f.next=button(f,">",353,-95,34,function() step(1) end)
    f.delete=button(f,deleteProfile,396,-95,154,function()
        local name=f.names[f.index]
        if name=="Default" then return end
        addon.ConfirmAction(f,removeQuestion,deleteProfile,function()
            f:Hide()
            profiles:Delete(name)
        end)
    end)
    local function unbind(name)
        addon.ConfirmAction(f,name and detachQuestion or clearQuestion,L.apply,function()
            profiles:ClearAssignments(name)
            if f:IsVisible() then f:Refresh() end
        end)
    end
    f.detach=button(f,"",18,-140,260,function() unbind(f.names[f.index]) end)
    f.unbind=button(f,clearBindings,290,-140,260,function() unbind() end)
    button(f,L.statistics,18,-180,532,function() f:Hide(); addon.ToggleStatistics(sessions) end)
    label(f,18,220,532):SetText(localHint)
    label(f,18,256,532):SetText(privacyHint)
    f.erase=button(f,erase,18,-302,532,function()
        addon.ConfirmAction(f,eraseQuestion,erase,function()
            f:Hide()
            sessions:DeleteAll()
            profiles:Erase()
        end)
    end)
    function f:Refresh()
        if not f:IsVisible() then return end
        f.names={store.active}
        for name in pairs(store.saved) do f.names[#f.names+1]=name end
        table.sort(f.names)
        for i,name in ipairs(f.names) do if name==store.active then f.index=i end end
        f.counts:SetText(counts:format(#f.names,count(store.characters)+count(store.specs),
            #sessions.saved+#sessions.overflow))
        f.prev:SetShown(#f.names>1)
        f.next:SetShown(#f.names>1)
        step(0)
    end
    f:HookScript("OnShow",f.Refresh)
    f:SetScript("OnHide",function()
        addon.CancelConfirmation(f)
        f.selected:SetText("")
        f.detach:SetText("")
        f.counts:SetText("")
        f.names,f.index=nil,nil
    end)
    return f
end

local function createTransfer(db,profiles)
    local f=window("InputMonitorTransfer",389)
    local box=CreateFrame("EditBox",nil,f,"InputBoxTemplate")
    box:SetSize(518,28)
    box:SetPoint("TOP",0,-83)
    box:SetAutoFocus(false)
    -- One beyond the decoder limit, so oversized paste cannot silently
    -- become a valid code by truncation at the end of a field.
    box:SetMaxLetters(addon.ProfileTextLimit+1)
    f.box=box
    addon.GuardEditor(f,box)
    f.hint=label(f,18,46,528)
    f.pageLabel=label(f,66,133,100,"GameFontNormal")
    f.rows={}
    for i=1,8 do f.rows[i]=label(f,24,148+i*25,520,"GameFontHighlight") end
    local function draw(page)
        local n=f.items and math.ceil(#f.items/#f.rows) or 0
        f.page=page
        f.pageLabel:SetText(n>0 and ("%d / %d"):format(page,n) or "")
        f.prev:SetShown(n>1)
        f.next:SetShown(n>1)
        f.apply:SetShown(n>0 and f.importing)
        for i,row in ipairs(f.rows) do
            row:SetText(f.items and f.items[(page-1)*#f.rows+i] or "")
        end
    end
    local function clear()
        addon.CancelConfirmation(f)
        f.items,f.reviewed,f.warnings=nil,nil,nil
        draw(1)
    end
    local function verify()
        if not f:IsVisible() or InCombatLockdown() then return end
        clear()
        local text=box:GetText()
        local settings,rows=addon.ReadDisplay(text)
        if not settings then
            f.hint:SetText(L.invalidInput)
            return
        end
        if f.importing then
            local warnings=addon.ImportWarnings(db,settings)
            f.warnings=table.concat(warnings,"\n")
            for i=#warnings,1,-1 do table.insert(rows,1,"|cffffd100"..warnings[i].."|r") end
        end
        f.hint:SetText(f.importing and importHint or exportHint)
        f.items,f.reviewed=rows,text
        draw(1)
    end
    local function step(delta)
        if f.items then draw((f.page-1+delta)%math.ceil(#f.items/#f.rows)+1) end
    end
    f.prev=button(f,"<",18,-128,35,function() step(-1) end)
    f.next=button(f,">",142,-128,35,function() step(1) end)
    f.review=button(f,review,207,-128,138,verify)
    f.apply=button(f,create,353,-128,197,function()
        if not f.importing or not f.reviewed or box:GetText()~=f.reviewed then clear();return end
        local code,warnings=f.reviewed,f.warnings
        local settings=addon.ReadDisplay(code)
        if not settings or InCombatLockdown() then return end
        local function unchanged()
            return table.concat(addon.ImportWarnings(db,settings),"\n")==warnings
        end
        local function nameProfile()
            if box:GetText()~=code or f.reviewed~=code then clear();return end
            if not unchanged() then verify();return end
            f:Hide()
            addon.EditValue(create,L.profileName,"",function(name)
                if not unchanged() then
                    f:Open(true)
                    box:SetText(code)
                    verify()
                    return true
                end
                return profiles:Create(name,nil,settings)
            end)
        end
        if not unchanged() then verify();return end
        if warnings=="" then nameProfile()
        else addon.ConfirmAction(f,warnings.."\n\n"..confirmImport,L.apply,nameProfile) end
    end)
    box:SetScript("OnEscapePressed",function() f:Hide() end)
    box:SetScript("OnEnterPressed",verify)
    box:SetScript("OnTextChanged",clear)
    f:SetScript("OnHide",function()
        box:SetText("")
        clear()
    end)
    function f:Open(importing)
        self.importing=importing
        self.title:SetText(importing and L.importProfile or L.exportProfile)
        self.hint:SetText(importing and importHint or exportHint)
        self.review:SetShown(importing)
        self:Show()
        box:SetText(importing and "" or addon.ExportDisplay(db))
        clear()
        if not importing then verify() end
        box:SetFocus()
        box:HighlightText()
    end
    return f
end

function addon.BindProfileTools(profiles,db,sessions)
    local privacy,transfer
    function profiles:Close()
        addon.CloseTool(privacy)
        addon.CloseTool(transfer)
    end
    function profiles:Open(key)
        if InCombatLockdown() then return end
        local showPrivacy=key=="privacy"
        local importing=key=="importProfile"
        local close=showPrivacy and privacy and (privacy:IsVisible() or privacy.suspended)
            or not showPrivacy and transfer and transfer:IsVisible() and transfer.importing==importing
        self:Close()
        addon.CloseEditors()
        if close then return end
        if showPrivacy then
            privacy=privacy or createPrivacy(db.profileStore,profiles,sessions)
            privacy:Show()
        else
            transfer=transfer or createTransfer(db,profiles)
            transfer:Open(importing)
        end
    end
end
