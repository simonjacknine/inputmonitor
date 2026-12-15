local _, addon = ...

local locale = GetLocale()
local column = ({ deDE = 2, frFR = 3, esES = 4, esMX = 4 })[locale] or 1
addon.DefaultKeyboard = ({
    deDE = "de", frFR = "fr", esES = "es", esMX = "mx",
    enGB = "gb", itIT = "it", ptBR = "br", ruRU = "ru", koKR = "kr", zhCN = "cn",
})[locale] or "us"

local strings = {
    restorePageDefaults = {
        "Restore defaults for this InputMonitor page?",
        "Standardwerte für diese InputMonitor-Seite wiederherstellen?",
        "Rétablir les réglages par défaut de cette page d’InputMonitor ?",
        "¿Restaurar los valores predeterminados de esta página de InputMonitor?",
    },
    enabled = { "Enable InputMonitor", "InputMonitor aktivieren", "Activer InputMonitor", "Activar InputMonitor" },
    enabledTip = { "Turn the enabled displays on or off together.", "Schaltet die gewählten Anzeigen gemeinsam ein oder aus.", "Active ou désactive ensemble les affichages sélectionnés.", "Activa o desactiva juntas las vistas seleccionadas." },
    outputsSection = { "Displays", "Anzeigen", "Affichages", "Vistas" },
    sourcesSection = { "Input sources", "Eingabequellen", "Sources d’entrée", "Fuentes de entrada" },
    appearanceSection = { "Appearance", "Darstellung", "Apparence", "Aspecto" },
    deviceOverlay = { "Device overlay", "Geräteansicht", "Vue des appareils", "Vista de dispositivos" },
    deviceOverlayTip = { "Highlight pressed keys and buttons on the device diagrams.", "Hebt gedrückte Tasten in der Geräteansicht hervor.", "Illumine les touches enfoncées sur les schémas des appareils.", "Ilumina las teclas pulsadas en los esquemas de los dispositivos." },
    diagramSection = { "Visible diagrams", "Sichtbare Geräte", "Schémas visibles", "Dispositivos visibles" },
    diagramTip = { "Show this diagram independently of scrolling text.", "Blendet nur die Gerätegrafik ein oder aus. Der Scrolling Text bleibt verfügbar.", "Affiche ou masque le schéma indépendamment du texte défilant.", "Muestra u oculta el gráfico de forma independiente del texto desplazable." },
    scrollingText = { "Scrolling Combat Text", "Scrolling Combat Text", "Texte de combat défilant", "Texto de combate flotante" },
    scrollingTextTip = { "Show inputs as animated text. Can run alongside the device overlay.", "Zeigt Eingaben als animierten Text und kann parallel zur Geräteansicht laufen.", "Affiche les entrées en texte animé, également avec la vue des appareils.", "Muestra las entradas como texto animado, también junto con la vista de dispositivos." },
    position = { "Position", "Position", "Position", "Posición" },
    anchor = { "Anchor", "Verankerung", "Ancrage", "Anclaje" },
    positionTip = { "Anchor this device to the screen or pointer.", "Verankert dieses Gerät am Bildschirm oder Mauszeiger.", "Ancre cet appareil à l’écran ou au pointeur.", "Ancla este dispositivo a la pantalla o al puntero." },
    scrollPositionTip = { "Anchor the text to the screen, pointer, character or target.", "Verankert den Text am Bildschirm, Mauszeiger, Charakter oder Ziel.", "Ancre le texte à l’écran, au pointeur, au personnage ou à la cible.", "Ancla el texto a la pantalla, al puntero, al personaje o al objetivo." },
    playerLeft = { "Left of character", "Links vom Charakter", "À gauche du personnage", "A la izquierda del personaje" },
    playerRight = { "Right of character", "Rechts vom Charakter", "À droite du personnage", "A la derecha del personaje" },
    target = { "At target", "Am Ziel", "Sur la cible", "En el objetivo" },
    fixed = { "Fixed on screen", "Fest auf dem Bildschirm", "Fixe à l’écran", "Fija en pantalla" },
    bottomright = { "Pointer · bottom right", "Mauszeiger · unten rechts", "Pointeur · en bas à droite", "Puntero · abajo a la derecha" },
    bottomleft = { "Pointer · bottom left", "Mauszeiger · unten links", "Pointeur · en bas à gauche", "Puntero · abajo a la izquierda" },
    topright = { "Pointer · top right", "Mauszeiger · oben rechts", "Pointeur · en haut à droite", "Puntero · arriba a la derecha" },
    topleft = { "Pointer · top left", "Mauszeiger · oben links", "Pointeur · en haut à gauche", "Puntero · arriba a la izquierda" },
    pickPoint = { "Pick a point to move", "Punkt zum Verschieben wählen", "Choisir un point pour déplacer", "Elegir un punto para mover" },
    pickHint = { "Left-click a fixed position. Right-click to cancel.", "Linksklick platziert die Anzeige. Rechtsklick bricht ab.", "Clic gauche pour placer l’affichage. Clic droit pour annuler.", "Clic izquierdo para colocar la vista. Clic derecho para cancelar." },
    showKeyboard = { "Keyboard", "Tastatur", "Clavier", "Teclado" },
    showKeyboardTip = { "Use keyboard input in both displays.", "Verwendet Tastatureingaben in beiden Anzeigen.", "Utilise les entrées du clavier dans les deux affichages.", "Usa las entradas del teclado en ambas vistas." },
    showMouse = { "Mouse", "Maus", "Souris", "Ratón" },
    showMouseTip = {
        "Use mouse input in both displays. In the game world, wheel movement is detected through camera zoom. Other wheel bindings may not appear.",
        "Verwendet Mauseingaben in beiden Anzeigen. In der Spielwelt erkennt Input Monitor das Mausrad über den Kamerazoom. Andere Radbelegungen werden eventuell nicht angezeigt.",
        "Utilise la souris dans les deux affichages. En jeu, la molette est détectée via le zoom de la caméra. Les autres actions associées à la molette peuvent ne pas apparaître.",
        "Usa el ratón en ambas vistas. En el mundo del juego, la rueda se detecta mediante el zoom de la cámara. Puede que no se muestren otras acciones asignadas a la rueda.",
    },
    showController = { "Gamepad", "Controller", "Manette", "Mando" },
    showControllerTip = { "Use gamepad input in both displays.", "Verwendet Controller-Eingaben in beiden Anzeigen.", "Utilise les entrées de la manette dans les deux affichages.", "Usa las entradas del mando en ambas vistas." },
    combinations = { "Show combinations", "Tastenkombinationen anzeigen", "Afficher les combinaisons", "Mostrar combinaciones" },
    combinationsTip = {
        "Show a combination when you release its first button.",
        "Zeigt eine Kombination, sobald du die erste beteiligte Taste loslässt.",
        "Affiche une combinaison dès que vous relâchez la première touche.",
        "Muestra una combinación al soltar el primer botón.",
    },
    keyboard = { "Keyboard layout", "Tastaturlayout", "Disposition du clavier", "Distribución del teclado" },
    keyboardTip = { "Match the layout selected in your operating system.", "Wähle das Layout, das im Betriebssystem aktiv ist.", "Choisissez la disposition active dans votre système.", "Elige la distribución activa en tu sistema operativo." },
    auto = { "Automatic", "Automatisch", "Automatique", "Automático" },
    controller = { "Gamepad layout", "Controller-Layout", "Disposition de la manette", "Distribución del mando" },
    controllerTip = { "Detect the connected gamepad or choose a button layout.", "Erkennt den verbundenen Controller oder verwendet das gewählte Tastenlayout.", "Détecte la manette ou utilise la disposition choisie.", "Detecta el mando conectado o usa la distribución elegida." },
    keyboardSection = { "Keyboard", "Tastatur", "Clavier", "Teclado" },
    mouseSkin = { "Mouse skin", "Maus-Skin", "Style de souris", "Diseño del ratón" },
    mouseSkinTip = { "Choose the mouse shell and button positions.", "Wählt das Mausgehäuse und die Position der Tasten.", "Choisit la coque et la position des boutons.", "Elige la carcasa y la posición de los botones." },
    mouseDiagram = { "Button diagram", "Tastenschema", "Schéma des boutons", "Esquema de botones" },
    mouseErgo = { "Ergonomic", "Ergonomisch", "Ergonomique", "Ergonómico" },
    controllerSection = { "Gamepad", "Controller", "Manette", "Mando" },
    keyboardTheme = { "Keyboard style", "Tastatur-Stil", "Style du clavier", "Estilo del teclado" },
    keyboardThemeTip = { "Change the keycaps, frame, and lettering.", "Ändert Tastenkappen, Rahmen und Beschriftung.", "Modifie les touches, le cadre et les inscriptions.", "Cambia las teclas, el marco y las leyendas." },
    keyboardTKL = { "Tenkeyless (TKL)", "Tenkeyless (TKL)", "Sans pavé numérique (TKL)", "Sin teclado numérico (TKL)" },
    keyboardTKLTip = { "Hide the numeric keypad and keep the arrow and navigation keys.", "Blendet den Nummernblock aus. Pfeil- und Navigationstasten bleiben sichtbar.", "Masque le pavé numérique et conserve les flèches et les touches de navigation.", "Oculta el teclado numérico y conserva las flechas y las teclas de navegación." },
    controllerGraphic = { "Controller graphic", "Controller-Grafik", "Illustration de la manette", "Gráfico del mando" },
    controllerGraphicTip = { "Auto matches the button layout. Choose a graphic to use its button symbols.", "Automatisch folgt dem Tastenlayout. Eine feste Grafik verwendet ihre eigenen Tastensymbole.", "Le mode automatique suit la disposition. Un dessin fixe utilise ses propres symboles.", "El modo automático sigue la distribución. Un gráfico fijo usa sus propios símbolos." },
    controllerDiagram = { "Button diagram", "Tastenschema", "Schéma des touches", "Esquema de botones" },
    effectsSection = { "Press effects", "Effekte beim Drücken", "Effets à la pression", "Efectos de pulsación" },
    effectTip = { "Choose the highlight shown when this device receives input.", "Wählt den Effekt für Eingaben dieses Geräts.", "Choisit l’effet affiché lors d’une entrée de cet appareil.", "Elige el efecto al recibir entradas de este dispositivo." },
    direction = { "Scroll direction", "Scrollrichtung", "Sens du défilement", "Dirección del desplazamiento" },
    directionTip = { "Direction of newly displayed scrolling text.", "Legt fest, in welche Richtung neue Eingabetexte wandern.", "Sens de déplacement du nouveau texte.", "Dirección del texto nuevo." },
    up = { "Up", "Nach oben", "Vers le haut", "Hacia arriba" },
    down = { "Down", "Nach unten", "Vers le bas", "Hacia abajo" },
    left = { "Left", "Nach links", "Vers la gauche", "Hacia la izquierda" },
    right = { "Right", "Nach rechts", "Vers la droite", "Hacia la derecha" },
    fade = { "Fade duration", "Verblassdauer", "Durée du fondu", "Duración del fundido" },
    fadeTip = { "Time until scrolling text fades out completely.", "Zeit bis zum vollständigen Ausblenden des scrollenden Textes.", "Temps avant la disparition complète du texte.", "Tiempo hasta que desaparece el texto por completo." },
    useCustomScrollColor = { "Use custom text color", "Eigene Schriftfarbe", "Couleur de texte personnalisée", "Color de texto personalizado" },
    useCustomScrollColorTip = { "Use one color for all scrolling labels when enabled.", "Verwendet dieselbe Farbe für alle scrollenden Texte.", "Utilise la même couleur pour tous les textes défilants.", "Usa el mismo color para todos los textos desplazables." },
    scrollTextColor = { "Text color", "Schriftfarbe", "Couleur du texte", "Color del texto" },
    scrollTextColorTip = { "Choose the custom color for input labels and combinations.", "Wählt die Farbe für scrollende Eingaben und Kombinationen.", "Choisit la couleur des entrées et des combinaisons.", "Elige el color de las entradas y combinaciones." },
    scrollBackgroundColor = { "Background color", "Hintergrundfarbe", "Couleur du fond", "Color del fondo" },
    scrollBackgroundColorTip = { "Choose the background color behind each scrolling label.", "Wählt die Farbe hinter jedem scrollenden Text.", "Choisit la couleur derrière chaque texte défilant.", "Elige el color detrás de cada texto desplazable." },
    scrollBackgroundTransparency = { "Background transparency", "Hintergrundtransparenz", "Transparence du fond", "Transparencia del fondo" },
    scrollBackgroundTransparencyTip = { "At 100%, scrolling text has a fully transparent background.", "Bei 100 % ist der Texthintergrund vollständig transparent.", "À 100 %, le fond du texte est entièrement transparent.", "Al 100 %, el fondo del texto es totalmente transparente." },
    transparency = { "Background transparency", "Hintergrundtransparenz", "Transparence du fond", "Transparencia del fondo" },
    transparencyTip = { "At 100%, device backgrounds are invisible.", "Bei 100 % sind die Gerätehintergründe unsichtbar.", "À 100 %, le fond des appareils est invisible.", "Al 100 %, el fondo de los dispositivos es invisible." },
    mouseLeft = { "Left click", "Linksklick", "Clic gauche", "Clic izquierdo" },
    mouseRight = { "Right click", "Rechtsklick", "Clic droit", "Clic derecho" },
    mouseMiddle = { "Middle click", "Mittelklick", "Clic du milieu", "Clic central" },
    wheelUp = { "Wheel up", "Mausrad hoch", "Molette haut", "Rueda arriba" },
    wheelDown = { "Wheel down", "Mausrad runter", "Molette bas", "Rueda abajo" },
    button = { "Button", "Taste", "Bouton", "Botón" },
    space = { "Space", "Leertaste", "Espace", "Espacio" },
    backspace = { "Backspace", "Rücktaste", "Retour arrière", "Retroceso" },
    shift = { "Shift", "Umschalt", "Maj", "Mayús" },
    ctrl = { "Ctrl", "Strg", "Ctrl", "Ctrl" },
}

local L = {}
for key, translations in pairs(strings) do
    L[key] = translations[column]
end
addon.L = L

function addon.FormatSeconds(value)
    local text = ("%.1f s"):format(value)
    if column ~= 1 then text = text:gsub("%.", ",") end
    return text
end
