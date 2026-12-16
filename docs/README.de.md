# InputMonitor

[Aktuelle Version herunterladen](https://github.com/simonjacknine/inputmonitor/releases/latest) · [CurseForge](https://www.curseforge.com/wow/addons/inputmonitor) · [English](../README.md)

InputMonitor zeigt in World of Warcraft deine Eingaben auf Tastatur, Maus und Controller an. Du kannst gedrückte Tasten auf den Gerätegrafiken hervorheben, Eingaben als Laufschrift anzeigen oder beides kombinieren. So sehen Zuschauer zum Beispiel `STRG + G` als zusammenhängenden Text, während beide Tasten auf der Tastatur aufleuchten.

**WoW-Clients** · Retail, Classic Era, The Burning Crusade Classic, Mists of Pandaria Classic und Forever. Die genauen Builds stehen in der [Versionsübersicht](../tools/client-versions.json).

## Installation

Installiere **Input Monitor** über [CurseForge](https://www.curseforge.com/wow/addons/inputmonitor) oder gehe für die manuelle Installation wie folgt vor.

1. Öffne das [aktuelle GitHub-Release](https://github.com/simonjacknine/inputmonitor/releases/latest) und lade unter **Assets** die Datei `InputMonitor-<Version>.zip` herunter. Die automatisch erzeugten Quellcode-Archive kannst du überspringen.
2. Entpacke den Ordner `InputMonitor` in das Verzeichnis `Interface/AddOns/` deines WoW-Clients. Die Datei `InputMonitor.toc` sollte anschließend unter `Interface/AddOns/InputMonitor/InputMonitor.toc` liegen.
3. Starte WoW, aktiviere **InputMonitor** in der Add-on-Liste und logge dich ein. Mit `/inputmonitor` öffnest du außerhalb des Kampfes die Einstellungen.

## Anzeigen einrichten

- **Geräteansicht** hebt gedrückte Tasten hervor. Wähle dein Tastaturlayout, blende den Nummernblock aus, ändere die Mausgrafik oder wechsle zwischen Xbox und PlayStation.
- **Scrolling Combat Text** zeigt einzelne Eingaben oder Kombinationen als Laufschrift. Du kannst Scrollrichtung, Verblassdauer, Schriftfarbe und Hintergrund anpassen.
- **Position** erlaubt dir, jede Anzeige einzeln zu platzieren oder mehrere an derselben Ecke des Mauszeigers zu gruppieren. Die Laufschrift kann auch deinem Charakter oder deinem Ziel folgen.

**So zeigst du nur die Laufschrift an.** Lass unter **Eingabequellen** die **Tastatur** aktiviert. Schalte die **Geräteansicht** aus und **Scrolling Combat Text** ein. Aktiviere **Tastenkombinationen anzeigen** und schließe die Einstellungen. Halte Strg gedrückt und tippe G an. Sobald du G loslässt, erscheint die Kombination. Mit `/inputmonitor place text` verschiebst du die Laufschrift.

## Eingaben filtern und Tastenkürzel benennen

Öffne **Eingabefilter** mit `/inputmonitor filters`. Die Einstellungen gelten für Laufschrift und festen Verlauf. Die Gerätegrafiken heben weiterhin alle aktivierten Eingaben hervor. Im Standardmodus **Alle Eingaben** bleibt deine bisherige Einstellung für Kombinationen erhalten.

1. Wähle bei **Tastatur** die Option **Auswahl ausblenden**. Voreingestellt ist `W A S D`.
2. Lass **Tastenkombinationen anzeigen** aktiviert. Trage unter **Namen verwalten** die Kombination `STRG+Q` und den Namen `Unterbrechen` ein. Wähle **Taste und Name**.
3. Probiere in der **Live-Vorschau → Text** die Option **Lauf + Strg+Q** aus. Halte im Spiel W gedrückt und drücke Strg+Q. W leuchtet weiter. Beim ersten Loslassen von Strg oder Q erscheint einmal `STRG + Q · Unterbrechen`. Beim Loslassen von W kommt kein Text dazu.

Unter **Auswahl bearbeiten** trennst du die Eingaben mit Leerzeichen. **Nur Auswahl** lässt ausschließlich diese Eingaben durch. **Nur Geräteansicht** blendet das gesamte Gerät im Text aus. Nimm bei **Nur Auswahl** auch die gewünschten Modifikatoren in die Liste auf.

| Gerät | Vorauswahl | Weitere Beispiele |
| --- | --- | --- |
| Tastatur | `W A S D` | `STRG SHIFT ALT SPACE Q E` |
| Maus | `M1 M2` (Links- und Rechtsklick) | `M3 M4 M5 WHEELUP WHEELDOWN` |
| Controller | `STICKS` (alle Stickrichtungen) | `PAD1 PAD2 LSTICKUP RSTICKRIGHT` |

**Nur Kombinationen** blendet einzelne Anschläge aus. **Modifikatoren + aktuelle Taste** verbindet jede neue Taste mit gehaltenen Modifikatoren. Hältst du Strg und drückst Q und dann E, erscheinen zwei Kürzel. Beide Modi aktivieren **Tastenkombinationen anzeigen**. Wenn du das Häkchen entfernst, wechselt der Modus zu **Alle Eingaben** und zeigt die Tasten einzeln.

Unter **Namen verwalten** kannst du einzelne Tasten und Kombinationen wie `SHIFT+M4` benennen. Blättere mit den Pfeilen, um Namen zu bearbeiten oder zu löschen. Mit **Neu** legst du einen weiteren Namen an. Ein Name darf bis zu 40 Zeichen lang sein. Bei **Name** bleibt für unbenannte Eingaben die Taste sichtbar. Verschiedene Eingaben mit gleichem Namen zählen getrennt. Änderungen an Filtern oder Namen leeren die aktuelle Laufschrift und den Verlauf.

## Darstellung anpassen

Öffne die **Live-Vorschau** über die Einstellungen oder mit `/inputmonitor preview`. Ziehe das Fenster neben die Einstellungen und wechsle zwischen Tastatur, Maus, Controller und Text. Die Beispiele verändern deinen Eingabeverlauf nicht. Escape schließt das Fenster.

- **Geräteansicht** bietet pro Gerät eine Größe von 50 bis 200 % und eine eigene Hervorhebungsfarbe. Die Beschriftung aktiver Tasten wechselt für besseren Kontrast automatisch zwischen Schwarz und Weiß. Wähle Vollformat/TKL, 75 %, 65 %, 60 %, WASD oder **Eigene Auswahl**. Unter **Tasten auswählen** gibst du etwa `Q W E R SPACE LCTRL` ein. Die Reihenfolge bestimmt die Anordnung. Tasten außerhalb des Ausschnitts bleiben in der Laufschrift verfügbar. Schriftgröße, Rahmen und abgerundete Ecken gelten für die Tastatur.
- Unter **Geräteansicht → Maus** wählst du 3, 5, 8, 12 oder 17 Maustasten inklusive Radklick. Beide Scrollrichtungen bleiben sichtbar. Schalte **Zusatzreihen anzeigen** aus, um nur die Tasten auf dem Gehäuse zu zeigen. Im Tastenschema bleiben dann die drei Haupttasten. Über **Eingabefilter** legst du getrennt fest, welche Maustasten in Laufschrift und Verlauf erscheinen.
- **Stick- und Triggerbewegung** zeigt die Richtung und Stärke der Stickbewegung mit Punkten und den Triggerweg mit Balken. Die Anzeige hängt von den Achsenwerten des Clients ab. Die normale Tastenbeleuchtung bleibt nutzbar.
- **Position** bietet ein Raster, magnetisches Einrasten und X/Y-Eingaben. Koordinaten beziehen sich auf die Mitte der Anzeige in UI-Einheiten ab der linken unteren Bildschirmecke. Aktiviere **Gruppieren** für alle gewünschten Anzeigen und platziere eine davon. Das verschiebt die Gruppe gemeinsam. Beim Ausschalten der Gruppierung gilt wieder die gespeicherte Einzelposition. **Position zurücksetzen** löst nur diese Anzeige aus der Gruppe.
- **Scrolling Combat Text** bietet Schriftart, Größe, Kontur, Geschwindigkeit und 1 bis 9 Textbahnen. Für getrennte Gerätefarben deaktiviere die einheitliche Textfarbe. Wiederholungen innerhalb von 0,65 Sekunden lassen sich zu `W × 4` bündeln. Wenn Kombinationen aktiviert sind, erscheint auch `STRG + Mausrad hoch`, sofern WoW die Mausradbewegung als Kamerazoom meldet.
- **Fester Verlauf** ersetzt die Bewegung durch 1 bis 16 Zeilen mit optionaler Uhrzeit. Der Verlauf wird beim Moduswechsel oder Ausblenden geleert und nicht gespeichert. Bei Chatfokus entfernt InputMonitor die Tastatureinträge.

## Versionshinweise in Addon Gazette

Auf WoW Forever kannst du [Addon Gazette](https://github.com/simonjacknine/addongazette) zusätzlich zu InputMonitor installieren, um Versionshinweise im Spiel zu lesen. Öffne mit `/gazette` den Katalog und wähle den Stern neben **InputMonitor**, um die **Daily News** zu abonnieren.

Ab Gazette 1.0.0 kannst du nach Änderungstyp filtern. Beim Wechsel zwischen Deutsch, Englisch, Französisch und Spanisch bleibt dein Lesestatus erhalten. Mit `/gazette check InputMonitor` prüfst du den Import. Gazette erhält ausschließlich die mitgelieferten Versionshinweise und Katalogdaten. InputMonitor funktioniert auch ohne Gazette.

## Chatbefehle

| Befehl | Funktion |
| --- | --- |
| `/inputmonitor` oder `/inputmonitor options` | Einstellungen außerhalb des Kampfes öffnen. |
| `/inputmonitor place keyboard` | Außerhalb des Kampfes eine feste Position wählen. Ersetze `keyboard` durch `mouse`, `controller` oder `text`, um eine andere Anzeige zu platzieren. Linksklick speichert, Rechtsklick oder Escape bricht ab. Bei Kampfbeginn bricht die Platzierung automatisch ab. |
| `/inputmonitor filters` | Eingabefilter und eigene Namen öffnen. |
| `/inputmonitor preview text` | Vorschau für `keyboard`, `mouse`, `controller` oder `text` öffnen oder schließen. |
| `/inputmonitor keys W A S D SPACE` | Eigene Tastenauswahl setzen und anzeigen. |
| `/inputmonitor pos mouse 400 300` | Mittelpunkt der Maus oder ihrer Gruppe auf X 400 und Y 300 setzen. |
| `/inputmonitor reset mouse` | Nur die Mausposition zurücksetzen. Auch mit `keyboard`, `controller` und `text` möglich. |
| `/inputmonitor lock` | Platzierung abbrechen und die vorherige Position beibehalten. |
| `/inputmonitor show` oder `/inputmonitor hide` | Ausgewählte Anzeigen gemeinsam ein- oder ausblenden. |
| `/inputmonitor alpha 30` | Hintergrundtransparenz für Geräte und Laufschrift einstellen. Der Wert reicht von 0 (deckend) bis 100 (vollständig transparent). |
| `/inputmonitor cursor bottomright` | Tastatur am Mauszeiger verankern. Im reinen Textmodus gilt der Befehl für die Laufschrift. Zur Auswahl stehen `bottomright`, `bottomleft`, `topright`, `topleft` und `fixed`. |
| `/inputmonitor reset` | InputMonitor einblenden, eigene Namen löschen und Anzeige, Filter sowie Positionen zurücksetzen. |

## Häufige Fragen

- **Warum fehlt ein Gerät?** Prüfe **Eingabequellen** und **Sichtbare Geräte**. Eine abgeschaltete Eingabequelle verschwindet auch aus der Laufschrift. Wenn du nur die Gerätegrafik ausblendest, bleiben die Texte sichtbar.
- **Warum verschwinden Tastatureingaben im Chat?** Solange ein Textfeld wie der Chat den Fokus hat, pausiert InputMonitor die Tastaturerfassung.
- **Warum fehlt das Mausrad?** In der Spielwelt erkennt InputMonitor das Scrollen über den Kamerazoom. Bei einer anderen Radbelegung kann die Anzeige ausbleiben. InputMonitor verändert deine Belegung nicht.
- **Warum fehlt ein kurzer Tastendruck am Controller?** InputMonitor fragt den Controller bis zu 40-mal pro Sekunde und höchstens einmal pro Bild ab. Ein Tastendruck, der vollständig zwischen zwei Abfragen liegt, kann fehlen.

Gib bei einer [Fehlermeldung](https://github.com/simonjacknine/inputmonitor/issues/new) bitte WoW-Client, Build, Add-on-Version, Eingabegerät und die Schritte zum Nachstellen an.

## Projekt

[Versionshinweise](../CHANGELOG.de.md) · [Roadmap](../Roadmap.md) · [Release-Anleitung (Englisch)](releasing.md) · [GNU GPL v3](../LICENSE)
