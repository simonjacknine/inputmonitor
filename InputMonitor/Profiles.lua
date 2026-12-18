local _, addon = ...
local L, tr = addon.L, addon.Translate

L.profiles = tr("Profiles", "Profile", "Profils", "Perfiles")
L.newProfile = tr("New profile", "Neues Profil", "Nouveau profil", "Nuevo perfil")
L.copyProfile = tr("Copy active profile", "Aktives Profil kopieren", "Copier le profil actif", "Copiar perfil activo")
L.profileCurrent = tr("Active profile", "Aktives Profil", "Profil actif", "Perfil activo")
L.profileCharacter = tr("This character", "Dieser Charakter", "Ce personnage", "Este personaje")
L.profileSpec = tr("Current specialization", "Aktuelle Spezialisierung", "Spécialisation actuelle", "Especialización actual")
L.profileName = tr("Enter a unique name (1–40 characters)", "Eindeutigen Namen eingeben (1–40 Zeichen)",
    "Nom unique de 1 à 40 caractères", "Nombre único de 1 a 40 caracteres")
L.profilePriority = tr("Changes apply to the most specific assignment. Specialization takes priority over character, then account.",
    "Änderungen gelten für die genaueste Zuordnung. Spezialisierung hat Vorrang vor Charakter und Account.",
    "La sélection concerne la priorité la plus précise. La spécialisation prime sur le personnage, puis le compte.",
    "La selección afecta al nivel más específico. La especialización tiene prioridad sobre el personaje y la cuenta.")
L.profileTemplates = tr("Create from template", "Aus Vorlage erstellen", "Créer depuis un modèle", "Crear desde plantilla")
L.streaming = "Streaming"
L.gaming = tr("Gaming", "Gaming", "Jeu", "Juego")
L.debugging = tr("Debugging", "Debugging", "Débogage", "Depuración")
L.pvp = tr("Compact PvP", "PvP kompakt", "JcJ compact", "JcJ compacto")
L.raid = tr("Compact raid", "Raid kompakt", "Raid compact", "Banda compacta")

local templates = {
    streaming={keyboardView="75", roundedKeys=true, keyBorder=1, scrollFontSize=22,
        scrollOutline="OUTLINE", keyboardFilter="exclude", mouseFilter="exclude", mergeRepeats=true},
    gaming={keyboardTKL=true, mouseButtonCount="5", analogMotion=true, controllerVisibility="connected"},
    debugging={historyMode=true, historyTime=true, historyLines=12, combinations=false,
        analogMotion=true, controllerEveryFrame=true},
    pvp={keyboardView="custom", customKeys="Q W E R T A S D F G", keyboardScale=80, mouseScale=75,
        mouseButtonCount="5", showMouseExtraRows=false, controllerVisibility="active", captionMode="modifiers"},
    raid={keyboardView="wasd", keyboardScale=75, mouseScale=65, mouseButtonCount="3",
        showMouseExtraRows=false, controllerVisibility="active", keyboardFilter="exclude",
        historyMode=true, historyLines=3, mergeRepeats=true},
}

local function copy(t, active)
    local result = {}
    for key, value in pairs(t) do
        if not active or key ~= "profileStore" then
            result[key] = type(value) == "table" and copy(value) or value
        end
    end
    return result
end

local function validName(name)
    return name ~= "*" and addon.PlainCaption(name)
end

local function characterKeys()
    local guid = UnitGUID and UnitGUID("player")
    if (issecretvalue and issecretvalue(guid)) or type(guid) ~= "string" then return end
    local api = C_SpecializationInfo or {}
    local getSpec = api.GetSpecialization or GetSpecialization
    local getInfo = api.GetSpecializationInfo or GetSpecializationInfo
    local index = getSpec and getSpec()
    if index and index > 0 then
        local id = getInfo and getInfo(index)
        if id and id > 0 then return guid, guid.."/spec/"..id end
        return guid, guid.."/index/"..index
    end
    local getGroup = api.GetActiveSpecGroup or GetActiveSpecGroup or GetActiveTalentGroup
    local group = getGroup and getGroup()
    if group and group > 0 then return guid, guid.."/group/"..group end
    return guid
end

-- Keep the active settings in the existing SavedVariables table. The other
-- profiles live in saved, so neither logout hooks nor duplicate snapshots
-- are needed. All renderer and settings callbacks retain the same db object.
function addon.CreateProfiles(db, leaveProfile, loadProfile)
    local store = type(db.profileStore) == "table" and db.profileStore or {}
    db.profileStore = store
    for _, key in ipairs({"saved","characters","specs"}) do
        if type(store[key]) ~= "table" then store[key] = {} end
    end
    local saved = store.saved
    store.active = validName(store.active) or "Default"
    saved[store.active] = nil
    for name, profile in pairs(saved) do
        if not validName(name) or type(profile) ~= "table" then saved[name] = nil end
    end
    if store.active ~= "Default" and not saved.Default then saved.Default = {} end
    local function exists(name)
        return name == store.active or saved[name] ~= nil
    end
    if not exists(store.account) then store.account = "Default" end

    local self = {}
    local function assignment(scope)
        if scope == "profileSpec" then return store.specs, self.spec end
        if scope == "profileCharacter" then return store.characters, self.guid end
        if exists(store.specs[self.spec]) then return store.specs, self.spec end
        if exists(store.characters[self.guid]) then return store.characters, self.guid end
        return store, "account"
    end

    function self:Get(scope)
        if scope == "profileCurrent" then return store.active end
        local map, id = assignment(scope)
        return exists(map[id]) and map[id] or "*"
    end

    function self:Options(scope)
        local items = Settings.CreateControlTextContainer()
        if scope ~= "profileCurrent" then
            local _, id = assignment(scope)
            if not id then
                items:Add("*", tr("Unavailable","Nicht verfügbar","Indisponible","No disponible"))
                return items:GetData()
            end
            items:Add("*", tr("Inherit","Übernehmen","Hériter","Heredar"))
        end
        local names = {store.active}
        for name in pairs(saved) do names[#names+1] = name end
        table.sort(names)
        for _, name in ipairs(names) do items:Add(name, name) end
        return items:GetData()
    end

    function self:Refresh(initial)
        self.guid, self.spec = characterKeys()
        local map, id = assignment()
        local name = map[id]
        if name == store.active then return end
        if not initial then leaveProfile() end
        local old, target = {}, saved[name]
        for k,v in pairs(db) do
            if k ~= "profileStore" then old[k], db[k] = v, nil end
        end
        saved[store.active], saved[name], store.active = old, nil, name
        for k,v in pairs(target) do if k ~= "profileStore" then db[k] = v end end
        if not initial then loadProfile() end
    end

    function self:Select(scope, name)
        if InCombatLockdown() then return end
        local map, id = assignment(scope)
        if not id then return end
        if name == "*" and scope ~= "profileCurrent" then map[id] = nil
        elseif exists(name) then map[id] = name
        else return end
        self:Refresh()
    end

    function self:Create(name, kind)
        name = validName(name)
        if not name or exists(name) or InCombatLockdown() then return false end
        saved[name] = copy(kind == "copyProfile" and db or templates[kind] or {}, true)
        self:Select("profileCurrent",name)
        return true
    end

    self:Refresh(true)
    local watcher = CreateFrame("Frame")
    for _, event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_SPECIALIZATION_CHANGED",
            "ACTIVE_TALENT_GROUP_CHANGED","PLAYER_TALENT_UPDATE"}) do
        -- Some Classic clients do not expose specialization events.
        pcall(watcher.RegisterEvent, watcher, event)
    end
    watcher:SetScript("OnEvent", function(_, event, unit)
        if event == "PLAYER_SPECIALIZATION_CHANGED" and unit and unit ~= "player" then return end
        if InCombatLockdown() then watcher:RegisterEvent("PLAYER_REGEN_ENABLED"); return end
        watcher:UnregisterEvent("PLAYER_REGEN_ENABLED")
        self:Refresh()
    end)
    return self
end

function addon.AddProfileOptions(profiles, parent, layout, register)
    local function dropdown(key, default)
        local setting = register(parent, key, Settings.VarType.String, L[key], default,
            function() return profiles:Get(key) end,
            function(value) profiles:Select(key, value) end)
        layout:AddInitializer(Settings.CreateDropdownInitializer(setting, function()
            return profiles:Options(key)
        end, L.profilePriority))
    end
    dropdown("profileCurrent","Default")
    dropdown("profileCharacter","*")
    dropdown("profileSpec","*")
    local function create(kind, suggestion)
        layout:AddInitializer(CreateSettingsButtonInitializer(L.profiles, L[kind], function()
            addon.EditValue(L[kind], L.profileName, suggestion or "", function(text)
                return profiles:Create(text,kind)
            end)
        end, L.profileName, false))
    end
    create("newProfile")
    create("copyProfile")
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.profileTemplates))
    for _,kind in ipairs({"streaming","gaming","debugging","pvp","raid"}) do create(kind,L[kind]) end
end
