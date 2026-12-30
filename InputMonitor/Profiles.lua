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
    streaming={chatRule="hide", keyboardView="75", roundedKeys=true, keyBorder=1, scrollFontSize=22,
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

-- Local profiles may contain filter lists, names and coordinates. Never copy
-- arbitrary saved tables, including old profile stores, into another profile.
local localFields = {
    "hidden","showDeviceOverlay","showScrollingText","showKeyboard","showMouse","showController",
    "showKeyboardDiagram","showMouseDiagram","showControllerDiagram","combinations",
    "keyboardLayout","keyboardTKL","keyboardTheme","mouseSkin","controllerStyle","controllerGraphic",
    "keyboardEffect","mouseEffect","controllerEffect","playstationEffect","transparency","direction",
    "fadeDuration","useCustomScrollColor","scrollTextColor","scrollBackgroundColor","scrollBackgroundTransparency",
    "customKeys","groupX","groupY",
    -- Older clients stored a shared position and output selector at the root.
    "display","point","relativePoint","x","y","cursorAnchor","mode","cursorX","cursorY",
}
local positionFields = {"point","relativePoint","x","y","mode","cursorAnchor","cursorX","cursorY"}
local function knownValues(source, fields)
    local result = {}
    for _, key in ipairs(fields) do
        local value = source[key]
        local kind = type(value)
        if kind=="string" or kind=="number" or kind=="boolean" then result[key]=value end
    end
    return result
end

local function settingsOnly(source)
    local result = knownValues(source,localFields)
    for _, spec in ipairs(addon.DisplayOptions) do
        if source[spec.key]~=nil then result[spec.key]=addon.DisplayValue(spec, source[spec.key]) end
    end
    for _, key in ipairs({"keyboardPosition","mousePosition","controllerPosition","scrollPosition","devicePosition"}) do
        if type(source[key])=="table" then result[key]=knownValues(source[key],positionFields) end
    end
    for device in pairs(addon.FilterDefaults) do
        local key=device.."FilterKeys"
        result[key]=source[key]
    end
    result.captionLabels=source.captionLabels
    addon.InitCaptions(result)
    return result
end

local function replace(db, settings)
    for key in pairs(db) do if key~="profileStore" then db[key]=nil end end
    for key,value in pairs(settings) do db[key]=value end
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
    local old = type(db.profileStore)=="table" and db.profileStore or {}
    local store = {active=validName(old.active) or "Default",account=old.account,saved={},characters={},specs={}}
    replace(db,settingsOnly(db))
    db.profileStore = store
    local saved = store.saved
    for name, profile in pairs(type(old.saved)=="table" and old.saved or {}) do
        if validName(name) and name~=store.active and type(profile)=="table" then
            saved[name] = settingsOnly(profile)
        end
    end
    if store.active ~= "Default" and not saved.Default then saved.Default = {} end
    local function exists(name)
        return name == store.active or saved[name] ~= nil
    end
    if not exists(store.account) then store.account = "Default" end
    for _,scope in ipairs({"characters","specs"}) do
        for id,name in pairs(type(old[scope])=="table" and old[scope] or {}) do
            if type(id)=="string" and exists(name) then store[scope][id]=name end
        end
    end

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
        local target = saved[name]
        saved[store.active], saved[name], store.active = settingsOnly(db), nil, name
        replace(db,target)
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

    function self:Create(name, kind, imported)
        name = validName(name)
        if not name or exists(name) or InCombatLockdown() then return false end
        local settings=settingsOnly(imported or (kind=="copyProfile" and db) or templates[kind] or {})
        if imported then
            -- A display code cannot enable inputs or undo local filtering.
            for _,key in ipairs({"hidden","showKeyboard","showMouse","showController",
                    "showDeviceOverlay","showScrollingText","showKeyboardDiagram","showMouseDiagram",
                    "showControllerDiagram","combinations"}) do settings[key]=db[key] end
            for _,spec in ipairs(addon.DisplayOptions) do
                if spec.page=="visibility" or spec.page=="filters" then settings[spec.key]=db[spec.key] end
            end
            for device in pairs(addon.FilterDefaults) do
                settings[device.."FilterKeys"]=db[device.."FilterKeys"]
            end
            if not settings.keyboardView then
                settings.keyboardView=db.keyboardView
                if db.keyboardView=="custom" then settings.customKeys=db.customKeys end
            end
            settings.chatRule="hide"
        end
        saved[name]=settings
        self:Select("profileCurrent",name)
        return true
    end

    function self:ClearAssignments(name)
        if InCombatLockdown() then return end
        for _,map in ipairs({store.characters,store.specs}) do
            for id,assigned in pairs(map) do
                if not name or name==assigned then map[id]=nil end
            end
        end
        self:Refresh()
    end

    function self:Delete(name)
        if InCombatLockdown() or name=="Default" or not exists(name) then return end
        if store.account==name then store.account="Default" end
        self:ClearAssignments(name)
        saved[name]=nil
    end

    function self:Erase()
        if InCombatLockdown() then return end
        leaveProfile()
        for key in pairs(saved) do saved[key]=nil end
        store.characters,store.specs={},{}
        store.active,store.account="Default","Default"
        replace(db,{hidden=true})
        loadProfile()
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
    local function button(kind,click,hint)
        layout:AddInitializer(CreateSettingsButtonInitializer(L.profiles,L[kind],click,hint or L[kind],false))
    end
    local function create(kind, suggestion)
        button(kind,function()
            addon.EditValue(L[kind], L.profileName, suggestion or "", function(text)
                return profiles:Create(text,kind)
            end)
        end,L.profileName)
    end
    create("newProfile")
    create("copyProfile")
    for _,key in ipairs({"exportProfile","importProfile","privacy"}) do
        button(key,function() profiles:Open(key) end)
    end
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.profileTemplates))
    for _,kind in ipairs({"streaming","gaming","debugging","pvp","raid"}) do create(kind,L[kind]) end
end
