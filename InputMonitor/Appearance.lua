local _, addon = ...
local L = addon.L
local column = ({deDE=2, frFR=3, esES=4, esMX=4})[GetLocale()] or 1
local function tr(en, de, fr, es)
    return ( {en, de, fr, es} )[column]
end
addon.Translate = tr

L.preview = tr("Live preview", "Live-Vorschau", "Aperçu en direct", "Vista previa")
L.previewText = tr("Text", "Text", "Texte", "Texto")
L.previewHint = tr("Toggle simulated inputs. Drag to move.", "Beispiele ein- oder ausblenden. Zum Verschieben ziehen.",
    "Afficher ou masquer la simulation. Faites glisser pour déplacer.", "Mostrar u ocultar la simulación. Arrastra para mover.")
L.customKeys = tr("Choose keys", "Tasten auswählen", "Choisir les touches", "Elegir teclas")
L.keyHint = tr("Separate keys with spaces", "Tasten mit Leerzeichen trennen", "Séparez les touches par des espaces", "Separa las teclas con espacios")
L.coordinates = tr("Set X / Y", "X / Y eingeben", "Définir X / Y", "Fijar X / Y")
L.coordinateHint = tr("Center from bottom left", "Mitte ab Bildschirmrand unten links", "Centre depuis le coin inférieur gauche", "Centro desde la esquina inferior izquierda")
L.resetOne = tr("Reset position", "Position zurücksetzen", "Réinitialiser la position", "Restablecer posición")
L.apply = tr("Apply", "Übernehmen", "Appliquer", "Aplicar")
L.invalidInput = tr("Check your input", "Eingabe prüfen", "Vérifiez la saisie", "Comprueba los datos")
L.pickHint = L.pickHint .. tr(" Escape cancels.", " Escape bricht ab.", " Échap annule.", " Escape cancela.")

-- One definition for saved values, native controls and defaults.
local options = {}
addon.DisplayOptions = options
local function option(page, key, label, default, low, high, step)
    local spec = {page=page, key=key, label=label, default=default, low=low, high=high, step=step or 1}
    options[#options+1] = spec
    return spec
end
local function selectOption(page, key, label, choices, default)
    local spec = option(page, key, label, default or choices[1][1])
    spec.order, spec.choices = {}, {}
    for i, choice in ipairs(choices) do
        spec.order[i] = choice[1]
        spec.choices[choice[1]] = {label=choice[2]}
    end
    return spec
end

selectOption("devices", "keyboardView", tr("Keyboard size", "Tastaturformat", "Format du clavier", "Formato de teclado"), {
    {"standard", tr("Full / TKL", "Vollformat / TKL", "Complet / TKL", "Completo / TKL")},
    {"75","75 %"}, {"65","65 %"}, {"60","60 %"}, {"wasd","WASD"},
    {"custom",tr("Custom", "Eigene Auswahl", "Personnalisé", "Personalizado")},
})
option("devices", "keyFontSize", tr("Key labels", "Schriftgröße der Tasten", "Taille des légendes", "Tamaño de etiquetas"), 0, 0, 20)
option("devices", "keyBorder", tr("Key border", "Rahmenbreite", "Bordure des touches", "Borde de teclas"), 0, 0, 3)
option("devices", "roundedKeys", tr("Rounded keys", "Abgerundete Tasten", "Touches arrondies", "Teclas redondeadas"), false)
option("devices", "analogMotion", tr("Stick and trigger travel", "Stick- und Triggerbewegung", "Course des sticks et gâchettes", "Recorrido de palancas y gatillos"), false)
option("devices", "controllerEveryFrame", tr("Check gamepad every frame", "Controller pro Bild abfragen",
    "Manette à chaque image", "Mando en cada fotograma"), false).tooltip = tr(
    "Helps detect brief presses at high frame rates. Uses more CPU above 40 FPS.",
    "Erfasst kurze Eingaben bei hohen Bildraten besser. Benötigt über 40 FPS mehr CPU-Zeit.",
    "Détecte mieux les appuis brefs à fréquence élevée. Utilise plus de CPU au-delà de 40 images/s.",
    "Detecta mejor las pulsaciones breves. Usa más CPU por encima de 40 FPS.")

selectOption("mouse", "mouseButtonCount", tr("Mouse buttons", "Maustasten", "Boutons de souris", "Botones del ratón"), {
    {"3","3"}, {"5","5"}, {"8","8"}, {"12","12"}, {"17","17"},
}, "17").tooltip = tr(
    "Includes wheel click. Scrolling stays visible. Input filters control which buttons appear in captions and history.",
    "Der Radklick zählt mit. Beide Scrollrichtungen bleiben sichtbar. Die Eingabefilter bestimmen, welche Tasten in Laufschrift und Verlauf erscheinen.",
    "Le clic molette est inclus. Le défilement reste visible. Les filtres de saisie déterminent les boutons visibles dans le texte et l’historique.",
    "Incluye el clic de la rueda. El desplazamiento sigue visible. Los filtros de entrada determinan qué botones aparecen en el texto y el historial.")
option("mouse", "showMouseExtraRows", tr("Show extra rows", "Zusatzreihen anzeigen", "Afficher les rangées en plus", "Mostrar filas adicionales"), true).tooltip = tr(
    "Show extra buttons in rows below the mouse. In the button diagram, this applies to M4 through M17.",
    "Zeigt Tasten ohne Platz auf dem Gehäuse unter der Maus an. Im Tastenschema betrifft das M4 bis M17.",
    "Affiche sous la souris les boutons qui ne tiennent pas sur la coque. Dans le schéma, cela concerne M4 à M17.",
    "Muestra debajo del ratón los botones que no caben en la carcasa. En el esquema se aplica a M4 hasta M17.")

local labels = {keyboard=L.showKeyboard, mouse=L.showMouse, controller=L.showController, text=L.scrollingText}
selectOption("filters", "captionMode", tr("Input mode", "Eingabemodus", "Mode de saisie", "Modo de entrada"), {
    {"all",tr("All inputs", "Alle Eingaben", "Toutes les entrées", "Todas las entradas")},
    {"chords",tr("Combinations only", "Nur Kombinationen", "Combinaisons seules", "Solo combinaciones")},
    {"modifiers",tr("Modifiers + current key", "Modifikatoren + aktuelle Taste", "Modificateurs + touche", "Modificadores + tecla")},
}).tooltip = tr(
    "The last two modes enable combinations. In modifier mode each new key uses only held modifiers, such as Ctrl or Shift.",
    "Die letzten beiden Modi aktivieren Kombinationen. Im Modifikatormodus zählt jede neue Taste nur mit gehaltenen Modifikatoren wie Strg oder Umschalt.",
    "Les deux derniers modes activent les combinaisons. En mode modificateurs, seules les touches comme Ctrl ou Maj accompagnent la nouvelle touche.",
    "Los dos últimos modos activan las combinaciones. En el modo de modificadores, solo teclas como Ctrl o Mayús acompañan la tecla actual.")
local filterChoices = {
    {"all",tr("All inputs", "Alle Eingaben", "Toutes les entrées", "Todas las entradas")},
    {"exclude",tr("Hide selection", "Auswahl ausblenden", "Masquer la sélection", "Ocultar selección")},
    {"include",tr("Only selection", "Nur Auswahl", "Sélection seule", "Solo selección")},
    {"none",tr("Device only", "Nur Geräteansicht", "Appareil seul", "Solo dispositivo")},
}
local examples = {keyboard="W A S D CTRL SPACE", mouse="M1 M2 M4 WHEELUP", controller="STICKS PAD1 PAD2 LSTICKUP"}
for _, device in ipairs({"keyboard","mouse","controller"}) do
    local spec = selectOption("filters", device.."Filter", labels[device], filterChoices)
    if device == "keyboard" then spec.heading = L.filterDevices end
    spec.device = device
    spec.hint = L.keyHint.." · "..examples[device]
    spec.tooltip = tr("Filters text and history only. Default selection", "Filtert nur Laufschrift und Verlauf. Vorauswahl",
        "Filtre uniquement le texte et l’historique. Sélection initiale", "Solo filtra el texto y el historial. Selección inicial")
        .." · "..addon.FilterDefaults[device]
end
selectOption("filters", "captionLabelMode", tr("Display", "Anzeige", "Affichage", "Visualización"), {
    {"keys",tr("Key", "Taste", "Touche", "Tecla")},
    {"name",L.actionName},
    {"both",tr("Key and name", "Taste und Name", "Touche et nom", "Tecla y nombre")},
}, "both").heading = L.captionNames

local colors = {keyboard="FFFFE085", mouse="FF8DD9FF", controller="FFBAFFB3"}
addon.DefaultTextColors = colors
for _, kind in ipairs({"keyboard","mouse","controller"}) do
    local suffix = " · " .. labels[kind]
    option("devices", kind.."Scale", tr("Scale", "Größe", "Échelle", "Escala")..suffix, 100, 50, 200, 5)
    option("devices", kind.."Highlight", tr("Highlight", "Hervorhebung", "Surbrillance", "Resaltado")..suffix, "FF3DD1FF")
    option("scroll", kind.."TextColor", tr("Text", "Text", "Texte", "Texto")..suffix, colors[kind])
end

selectOption("scroll", "scrollFont", tr("Typeface", "Schriftart", "Police", "Fuente"), {
    {"normal","GameFont"}, {"number","NumberFont"}, {"chat","ChatFont"},
})
option("scroll", "scrollFontSize", tr("Font size", "Schriftgröße", "Taille de texte", "Tamaño de texto"), 0, 0, 40)
selectOption("scroll", "scrollOutline", tr("Outline", "Kontur", "Contour", "Contorno"), {
    {"default",L.auto}, {"none",tr("None","Keine","Aucun","Ninguno")},
    {"OUTLINE",tr("Fine","Dünn","Fin","Fino")}, {"THICKOUTLINE",tr("Bold","Dick","Épais","Grueso")},
})
option("scroll", "scrollSpeed", tr("Scroll speed", "Laufgeschwindigkeit", "Vitesse de défilement", "Velocidad"), 100, 25, 250, 5)
option("scroll", "scrollLanes", tr("Lanes", "Textbahnen", "Couloirs", "Carriles"), 5, 1, 9)
option("scroll", "mergeRepeats", tr("Merge repeats", "Wiederholungen bündeln", "Grouper les répétitions", "Agrupar repeticiones"), false)
option("scroll", "historyMode", tr("Fixed history", "Fester Verlauf", "Historique fixe", "Historial fijo"), false)
option("scroll","historyBar",tr("Horizontal key bar","Horizontale Tastenleiste","Barre de touches horizontale",
    "Barra horizontal de teclas"),false).tooltip=tr(
    "In fixed history, show 3–6 distinct inputs using the row count. Text focus clears the bar.",
    "Im festen Verlauf legt die Zeilenzahl 3–6 verschiedene Eingaben fest. Textfokus leert die Leiste.",
    "Dans l’historique fixe, le nombre de lignes définit 3 à 6 entrées distinctes. La saisie vide la barre.",
    "En el historial fijo, las filas definen de 3 a 6 entradas distintas. Escribir vacía la barra.")
option("scroll", "historyLines", tr("History rows", "Verlaufszeilen", "Lignes d’historique", "Filas del historial"), 6, 1, 16)
option("scroll", "historyTime", tr("Timestamps", "Zeitangaben", "Horodatage", "Hora"), false)

option("position", "showGrid", tr("Placement grid", "Platzierungsraster", "Grille de placement", "Cuadrícula"), false)
option("position", "gridSize", tr("Grid spacing", "Rasterabstand", "Pas de la grille", "Paso de cuadrícula"), 20, 8, 80, 2)
option("position", "snap", tr("Snap to grid and edges", "An Raster und Kanten einrasten", "Aligner sur la grille et les bords", "Ajustar a cuadrícula y bordes"), false)
option("position", "groupGap", tr("Group spacing", "Gruppenabstand", "Espacement du groupe", "Espacio del grupo"), 8, 0, 60)
for _, kind in ipairs({"keyboard","mouse","controller","text"}) do
    option("position", kind.."Grouped", tr("Group", "Gruppieren", "Grouper", "Agrupar").." · "..labels[kind], false)
end

L.visibility = tr("Visibility","Sichtbarkeit","Visibilité","Visibilidad")
local deviceRules = {
    {"always",tr("Always","Immer","Toujours","Siempre")},
    {"active",tr("During activity","Bei Aktivität","En activité","Con actividad")},
    {"last",tr("Last used device","Zuletzt genutztes Gerät","Dernier appareil utilisé","Último dispositivo usado")},
}
for _, device in ipairs({"keyboard","mouse","controller"}) do
    if device == "controller" then
        deviceRules[4] = {"connected",tr("When connected","Bei Verbindung","Si connecté","Al conectar")}
    end
    local setting = selectOption("visibility",device.."Visibility",labels[device],deviceRules)
    if device == "keyboard" then setting.heading = L.deviceOverlay end
    setting.tooltip = tr("Activity and last device affect diagrams only. The timer starts on release.",
        "Aktivität und Gerätewechsel steuern nur die Grafik. Die Frist beginnt beim Loslassen.",
        "L’activité et le dernier appareil concernent les schémas. Le délai commence au relâchement.",
        "La actividad y el último dispositivo afectan al gráfico. El tiempo empieza al soltar.")
end
option("visibility","activityDelay",tr("Hide after release","Nach Loslassen ausblenden","Masquer après relâchement","Ocultar tras soltar"),5,1,60)
local contextRules = {
    {"any",tr("Any time","Immer","Toujours","Siempre")},
    {"only",tr("Only during","Nur währenddessen","Seulement pendant","Solo durante")},
    {"hide",tr("Hide during","Währenddessen ausblenden","Masquer pendant","Ocultar durante")},
}
selectOption("visibility","combatRule",tr("Combat","Kampf","Combat","Combate"),contextRules).heading = L.outputsSection
selectOption("visibility","instanceRule",tr("Instance","Instanz","Instance","Instancia"),contextRules)
selectOption("visibility","battlegroundRule",tr("Battleground","Schlachtfeld","Champ de bataille","Campo de batalla"),contextRules)
selectOption("visibility","chatRule",tr("Chat or text field","Chat oder Textfeld","Discussion ou saisie","Chat o campo de texto"),{
    contextRules[1], contextRules[2],
    {"hide",tr("Privacy mode","Privatsphärenmodus","Mode privé","Modo privado")},
}, "hide").tooltip = tr(
    "Privacy mode hides all input displays, statistics and practice during text entry.",
    "Der Privatsphärenmodus verbirgt bei Texteingabe alle Eingabeanzeigen, Statistik und Training.",
    "Le mode privé masque les affichages, les statistiques et l’entraînement pendant la saisie.",
    "El modo privado oculta las entradas, las estadísticas y la práctica mientras escribes.")
selectOption("visibility","afkRule","AFK",contextRules)
option("visibility","idleSeconds",tr("Hide when idle","Bei Inaktivität ausblenden","Masquer si inactif","Ocultar por inactividad"),0,0,300)

function addon.DisplayValue(spec, value)
    if spec.low then
        local n = tonumber(value) or spec.default
        if n ~= n then return spec.default end
        return math.max(spec.low, math.min(spec.high, math.floor(n + .5)))
    elseif spec.choices then
        return spec.choices[value] and value or spec.default
    elseif type(spec.default) == "boolean" then
        if type(value) == "boolean" then return value end
    elseif type(value) == "string" and #value == 8 and value:match("^%x+$") then
        return value:upper()
    end
    return spec.default
end

function addon.InitDisplayOptions(db)
    for _, spec in ipairs(options) do
        db[spec.key] = addon.DisplayValue(spec, db[spec.key])
    end
    local keys = addon.CleanCustomKeys(db.customKeys)
    if db.keyboardView=="custom" and db.customKeys~=nil and not keys then db.showKeyboardDiagram=false end
    db.customKeys = keys or "Q W E R A S D F"
    db.groupX, db.groupY = addon.Coordinate(db.groupX), addon.Coordinate(db.groupY)
end

function addon.ApplyFont(font, size, face, outline)
    local source = face == "number" and NumberFontNormal or face == "chat" and ChatFontNormal
        or face and GameFontNormalLarge or GameFontHighlightSmall
    local path, height, flags = (source or font):GetFont()
    if not path then return end
    if outline and outline ~= "default" then flags = outline == "none" and "" or outline end
    font:SetFont(path, size == 0 and height or math.max(6, size), flags or "")
end
