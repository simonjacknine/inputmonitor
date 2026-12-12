-- Standalone Addon Gazette API v1 provider. Only bundled patch notes are shared.
local addonName = ...
local api = _G.AddonGazette
if api ~= nil then
    if type(api) ~= "table" or api.apiVersion ~= 1 or type(api.Register) ~= "function" then return end
elseif C_AddOns and C_AddOns.DoesAddOnExist then
    if not C_AddOns.DoesAddOnExist("AddonGazette") then return end
    if C_AddOns.GetAddOnEnableState and C_AddOns.GetAddOnEnableState("AddonGazette") == 0 then return end
end

-- Keep the standalone provider in sync with the languages in Locales.lua.
local languages = {enUS = 1, deDE = 2, frFR = 3, esES = 4}
local locale = GetLocale()
if locale == "esMX" then locale = "esES" end
if not languages[locale] then locale = "enUS" end
local function text(...)
    return (select(languages[locale], ...))
end

local function change(kind, ...)
    return {type = kind, text = text(...)}
end

-- Archive IDs never change. Add each new version once for all translations.
local history, installed = {}, nil
local function release(id, version, date, headline, changes)
    local lines = {}
    for i, item in ipairs(changes) do lines[i] = item.text end
    local entry = {
        id = id, version = version, date = date, headline = headline,
        changes = changes, lines = lines, -- Plain text for older v1 receivers.
    }
    history[#history + 1] = entry
    if not installed or id > installed.id then installed = entry end
end

release(1, "1.1.1", "2026-12-09", text(
    "MoP Classic and controller sticks", "MoP Classic und Controller-Sticks",
    "MoP Classic et sticks de manette", "MoP Classic y palancas del mando"), {
    change("new",
        "InputMonitor now supports Mists of Pandaria Classic 5.5.4.",
        "InputMonitor unterstützt jetzt Mists of Pandaria Classic 5.5.4.",
        "InputMonitor prend désormais en charge Mists of Pandaria Classic 5.5.4.",
        "InputMonitor ahora es compatible con Mists of Pandaria Classic 5.5.4."),
    change("fixed",
        "Small stick movements near the dead zone no longer repeat captions.",
        "Kleine Stickbewegungen an der Totzone erzeugen keine doppelten Texte mehr.",
        "Les petits mouvements du stick près de la zone morte ne répètent plus le texte.",
        "Los movimientos leves de la palanca cerca de la zona muerta ya no repiten el texto."),
    change("improved",
        "Visible overlays share one cursor lookup per frame. Hidden overlays skip position updates.",
        "Sichtbare Anzeigen fragen die Mausposition gemeinsam ab. Ausgeblendete Anzeigen überspringen die Positionsberechnung.",
        "Les affichages visibles partagent la position du curseur. Les affichages masqués ignorent les mises à jour de position.",
        "Las vistas visibles comparten la posición del cursor. Las vistas ocultas omiten los cálculos de posición."),
})

release(2, "1.1.2", "2026-12-09", text(
    "Installable ZIP", "Installierbares ZIP-Paket", "Archive ZIP prête à installer", "Archivo ZIP listo para instalar"), {
    change("improved",
        "The release ZIP contains the InputMonitor folder ready to extract into Interface/AddOns.",
        "Das Release-ZIP enthält den Ordner InputMonitor zum direkten Entpacken nach Interface/AddOns.",
        "L’archive ZIP contient le dossier InputMonitor à extraire directement dans Interface/AddOns.",
        "El ZIP contiene la carpeta InputMonitor para extraerla directamente en Interface/AddOns."),
})

release(3, "1.1.3", "2026-12-11", text(
    "Combat, menus and keyboard layouts", "Kampf, Menüs und Tastaturlayouts",
    "Combat, menus et claviers", "Combate, menús y teclados"), {
    change("fixed",
        "Settings stay closed during combat. Captions stay behind the Options and Escape menus.",
        "Im Kampf bleiben die Einstellungen geschlossen. Die Laufschrift bleibt hinter den Optionen und dem Esc-Menü.",
        "Les options restent fermées en combat. Le texte défilant reste derrière les menus Options et Échap.",
        "Los ajustes permanecen cerrados en combate. El texto se mantiene detrás de los menús de opciones y Escape."),
    change("fixed",
        "Corrected the Brazilian ABNT2, Greek and Hindi InScript layouts and restored missing mouse wheel captions.",
        "Die Layouts für ABNT2, Griechisch und Hindi InScript sind korrigiert. Fehlende Mausradtexte erscheinen wieder.",
        "Correction des claviers ABNT2 brésilien, grec et hindi InScript. Les indications de la molette sont de retour.",
        "Se corrigieron los teclados ABNT2 brasileño, griego e hindi InScript. Vuelven a aparecer los textos de la rueda del ratón."),
    change("improved",
        "Disabled devices stop listening for input. Incomplete controller data is handled safely.",
        "Deaktivierte Geräte erfassen keine Eingaben mehr. Unvollständige Controller-Daten werden abgefangen.",
        "Les appareils désactivés ne captent plus de saisies. Les données de manette incomplètes sont prises en charge.",
        "Los dispositivos desactivados dejan de registrar entradas. Se admiten datos incompletos del mando."),
})

release(4, "1.1.4", "2026-12-12", text(
    "Clearer captions and controller input", "Lesbare Laufschrift und Controller-Eingaben",
    "Texte plus lisible et commandes de la manette", "Texto más legible y controles del mando"), {
    change("improved",
        "Five lanes keep rapid inputs and long combinations apart in all four scroll directions.",
        "Fünf Textbahnen trennen schnelle Eingaben und lange Kombinationen in allen vier Laufrichtungen.",
        "Cinq couloirs séparent les saisies rapides et les longues combinaisons dans les quatre sens de défilement.",
        "Cinco carriles separan las entradas rápidas y las combinaciones largas en las cuatro direcciones."),
    change("fixed",
        "Displays at the same cursor corner now group together. Resetting positions restores the default coordinates.",
        "Anzeigen an derselben Mauszeiger-Ecke gruppieren sich. Beim Zurücksetzen gelten wieder die Standardpositionen.",
        "Les affichages placés au même coin du curseur sont regroupés. La réinitialisation rétablit les positions par défaut.",
        "Las vistas en la misma esquina del cursor se agrupan. Al restablecer las posiciones se recuperan las coordenadas predeterminadas."),
    change("fixed",
        "Switching controller buttons no longer creates false combinations. Xbox and PlayStation buttons no longer overlap.",
        "Der Wechsel zwischen Controller-Tasten erzeugt keine falschen Kombinationen mehr. Xbox- und PlayStation-Tasten überlappen sich nicht mehr.",
        "Passer d’un bouton à un autre ne crée plus de fausse combinaison. Les boutons Xbox et PlayStation ne se chevauchent plus.",
        "Cambiar de botón ya no genera combinaciones falsas. Los botones de Xbox y PlayStation ya no se superponen."),
    change("improved",
        "Input monitoring pauses when both the device overlay and scrolling text are off.",
        "Sind Geräteansicht und Laufschrift ausgeschaltet, pausiert die Eingabeerfassung.",
        "La détection des saisies est suspendue lorsque les appareils et le texte défilant sont masqués.",
        "La detección de entradas se pausa al desactivar la vista de dispositivos y el texto flotante."),
})

release(5, "1.1.5", "2026-12-12", text(
    "Patch notes in Addon Gazette", "Versionshinweise in Addon Gazette",
    "Notes de version dans Addon Gazette", "Notas de versión en Addon Gazette"), {
    change("new",
        "Browse InputMonitor updates in /gazette on WoW Forever. Select the star next to InputMonitor to subscribe to Daily News.",
        "Lies die InputMonitor-Updates auf WoW Forever mit /gazette. Wähle den Stern neben InputMonitor, um die Daily News zu abonnieren.",
        "Sur WoW Forever, consultez les mises à jour avec /gazette. Sélectionnez l’étoile à côté d’InputMonitor pour vous abonner aux Daily News.",
        "En WoW Forever, consulta las novedades con /gazette. Selecciona la estrella junto a InputMonitor para suscribirte a Daily News."),
    change("new",
        "Filter changes by type in Gazette 1.0.0. Switching between English, German, French and Spanish preserves your read status.",
        "Filtere in Gazette 1.0.0 nach Änderungstyp. Beim Wechsel zwischen Deutsch, Englisch, Französisch und Spanisch bleibt dein Lesestatus erhalten.",
        "Filtrez les changements par type dans Gazette 1.0.0. Le passage entre le français, l’anglais, l’allemand et l’espagnol conserve votre statut de lecture.",
        "Filtra los cambios por tipo en Gazette 1.0.0. Al cambiar entre español, inglés, alemán y francés se conserva el estado de lectura."),
})

local provider = {
    schemaVersion = 1,
    currentReleaseId = installed.id,
    currentVersion = installed.version,
    profile = {
        title = "InputMonitor", author = "SimonJackNine", category = "interface",
        locale = locale, refreshLocale = true,
        description = text(
            "Show keyboard, mouse and controller inputs as device highlights or scrolling text.",
            "Zeigt Eingaben von Tastatur, Maus und Controller auf Gerätegrafiken oder als Laufschrift.",
            "Affiche les saisies du clavier, de la souris et de la manette sur les appareils ou en texte défilant.",
            "Muestra las entradas del teclado, el ratón y el mando en las vistas de dispositivos o como texto flotante."),
    },
    getReleases = function(after)
        local result = {}
        for _, entry in ipairs(history) do
            if after == nil or entry.id > after then result[#result + 1] = entry end
        end
        return result
    end,
}

if api then
    api.Register(addonName, provider)
else
    local pending = _G.AddonGazettePendingV1
    if pending == nil then
        pending = {}
        _G.AddonGazettePendingV1 = pending
    end
    if type(pending) == "table" then
        pending[#pending + 1] = {addonName, provider}
    end
end
