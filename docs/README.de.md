# InputMonitor

[Aktuelle Version herunterladen](https://github.com/simonjacknine/inputmonitor/releases/latest) · [CurseForge](https://www.curseforge.com/wow/addons/inputmonitor) · [Datenschutz](DATENSCHUTZ.md) · [English](../README.md)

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
- Im **Entwicklungsstand 1.6.0** kannst du zusätzlich **Horizontale Tastenleiste** aktivieren. **Verlaufszeilen** bestimmt die Anzahl, begrenzt auf 3 bis 6 verschiedene Eingaben. Die neueste steht links. Wiederholungen rücken ohne Zähler und Uhrzeit nach vorne. Bei Textfokus leert sich die Leiste vollständig und bleibt unabhängig von der Sichtbarkeitsregel bis zum Verlassen des Textfelds leer.

## Profile, Sichtbarkeit und Diagnose

Öffne `/inputmonitor profiles`. Deine bisherigen Einstellungen findest du im Profil **Default**. **Neues Profil** startet mit den Standardwerten. **Aktives Profil kopieren** übernimmt auch Positionen, Filter und Tastennamen. Die Vorlagen **Streaming**, **Gaming**, **Debugging**, **PvP kompakt** und **Raid kompakt** erstellen jeweils ein eigenes Profil. Gib dafür einen freien Namen ein.

**Aktives Profil** wechselt die Auswahl auf der genauesten verwendeten Ebene. Die aktuelle Spezialisierung hat Vorrang vor dem Charakter, danach gilt das Accountprofil. Mit **Übernehmen** entfernst du eine Zuordnung. Ohne Spezialisierungs-ID kann der Client die aktive Talentgruppe verwenden, sofern er sie meldet. Automatische Wechsel im Kampf erfolgen nach Kampfende. Beim Profilwechsel werden laufende Eingaben und Texte geleert.

Unter `/inputmonitor visibility` zeigt **Bei Aktivität** das verwendete Gerät an. Wähle **Zuletzt genutztes Gerät** für mehrere Geräte, um automatisch zwischen deren Grafiken zu wechseln. Die Verzögerung von 1 bis 60 Sekunden beginnt beim Loslassen. Den Controller kannst du auch bei bestehender Verbindung anzeigen. Diese Optionen betreffen nur die Grafiken. Die Regeln für Kampf, Instanz, Schlachtfeld, Chat, AFK und Inaktivität gelten für beide Anzeigen. Alle gewählten Bedingungen müssen gleichzeitig erfüllt sein. Bei 0 Sekunden ist die Inaktivitätsregel aus. Nach einer Pause weckt bereits die erste Eingabe die Anzeigen.

Öffne bei aktiviertem InputMonitor außerhalb des Kampfes `/inputmonitor debug`. Die **Eingabediagnose** zeigt die letzten 10 Sekunden mit bis zu 256 Ereignissen. Sie nennt aktive Quellen, erkannte Controller, Achsenwerte, Drücken, Loslassen, Haltedauer, Überschneidungen und Filtergründe. Mit **Einfrieren** kannst du in Ruhe blättern. Bei Textfokus wird die Zeitleiste gelöscht und die Aufzeichnung pausiert. Schließen, Profilwechsel und Kampfbeginn löschen die Daten ebenfalls. Der Verlauf bleibt im Arbeitsspeicher. Vorschauereignisse sind ausgeschlossen. Auch mit der Vorlage **Debugging** beginnt die Aufzeichnung erst beim Öffnen des Fensters.

Bei laufender Diagnose wird der Controller einmal pro Bild abgefragt. Für den normalen Betrieb kannst du in der Geräteansicht **Controller pro Bild abfragen** aktivieren. Bei mehr als 40 FPS lassen sich damit kürzere Eingaben erfassen. Das benötigt zusätzliche CPU-Zeit. Tastendrücke, die vollständig zwischen zwei Bildern liegen, können weiterhin fehlen.

## Datenschutz und Profilaustausch im Entwicklungsstand 1.6.0

**Bei bestehenden Profilen** bleibt die gespeicherte Regel erhalten. Wähle vor einem Stream unter `/inputmonitor visibility` für **Chat oder Textfeld** den **Privatsphärenmodus**. Neue Standardprofile und neue Streaming-Vorlagen verwenden ihn automatisch. Bei erkanntem Textfokus verschwinden Eingabeanzeigen, Vorschau, Diagnose, Statistik, Training und Messanzeige. Prüfe vor dem Tippen das Streambild. WoW selbst und das gerade bearbeitete Feld können sichtbar bleiben.

- Unter `/inputmonitor privacy` kannst du ein Profil samt Zuordnungen entfernen. Mit **Zuordnungen lösen** behältst du das Profil und entfernst nur dessen Charakter- und Spezialisierungszuordnungen. **Alle Zuordnungen löschen** gilt für alle Profile. **Alle lokalen Daten löschen** setzt nach Bestätigung auch Default zurück, leert das Sitzungsarchiv und deaktiviert die Anzeige. Mit `/inputmonitor show` aktivierst du sie wieder. Backups bleiben erhalten. Einzelheiten stehen in der [Datenschutzerklärung](DATENSCHUTZ.md).
- Mit `/inputmonitor export` kopierst du einen Code, der mit `IM1;` beginnt. Er enthält ausgewählte Darstellungsoptionen wie Größen, Farben, Effekte und Schriften. Profilnamen, Zuordnungen, Tastenlisten, Filter, Tastennamen, Positionen, Kennungen und Eingabedaten bleiben lokal.
- Füge den Code mit `/inputmonitor import` ein und klicke auf **Prüfen**. Lies zuerst die hervorgehobenen Hinweise. Weitere Tasten können aufleuchten, Texte länger sichtbar bleiben und Uhrzeiten im Verlauf erscheinen. Nach **Profil erstellen** bestätigst du solche Änderungen, bevor du das neue Profil benennst und aktivierst. Änderungen am Code erfordern eine erneute Prüfung.
- Eingabequellen, Filter und im Code fehlende Anzeigeoptionen bleiben erhalten. Für Textfelder gilt der Privatsphärenmodus. Im Modus **Name** kannst du bestätigen, dass deine lokalen Beschriftungen im neuen Profil die zugehörigen Tastenkürzel verdecken. Unbenannte Eingaben zeigen weiterhin die Taste. Der Code selbst enthält keine eigenen Beschriftungen.
- Mit `/inputmonitor hide` oder dem Ausschalten von **InputMonitor aktivieren** pausierst du die Anzeige für alle Profile. Das gilt auch nach Spezialisierungswechsel, Kampfende und Neuladen der Oberfläche. Mit `/inputmonitor show` oder dem Aktivieren in den Einstellungen schaltest du sie wieder ein. Die Statistik startest du separat.
- Prüfe ältere Profile nach dem Update. InputMonitor entfernt ungültige Zuordnungen und unzulässige Einstellungswerte. Bleibt in einer gespeicherten eigenen Tastenliste keine gültige Taste übrig, wird die betroffene Grafik oder Textausgabe abgeschaltet. Lege vor dem erneuten Aktivieren eine neue Liste fest.
- Über den Knopf oben am Bildschirm pausierst du die Messung auch bei geschlossenem Statistikfenster. Der Trainer weist auf eine parallel laufende Messung hin. Ein Profilwechsel leert Heatmap und einzelne Kürzel. Mit **Summen fortsetzen** übernimmst du ungespeicherte Summen, mit **Neue Sitzung** verwirfst du sie nach Bestätigung.
- Bei mehr als 20 gültigen Alteinträgen zeigt die Statistik die 20 neuesten an. **Bereinigen** löscht die älteren Einträge nach Bestätigung. Solange mindestens 20 gespeichert sind, sind keine weiteren Speicherungen möglich.

## Sitzungsstatistik und Training

Öffne außerhalb des Kampfes `/inputmonitor stats` und klicke auf **Starten**. Die Messung ist standardmäßig aus. Nach dem Schließen des Fensters läuft sie auch im Kampf weiter. Mit **Pausieren** oder `/inputmonitor stats stop` kannst du sie jederzeit anhalten. Ausblenden des Addons und Profilwechsel pausieren die Sitzung ebenfalls.

- **Heatmap** färbt die Tasten in der Tastaturansicht von Blau bis Rot. Maßstab ist die am häufigsten gedrückte Taste. Beim Drücken hat die normale Hervorhebung Vorrang.
- Pro Gerät siehst du die Zahl der Anschläge oder Klicks, den Durchschnitt pro Minute, die mittlere Haltedauer in Millisekunden und die Messzeit. Die Uhr läuft bei aktivierter Quelle auch in Ruhe. Für den Controller muss ein aktives Gerät verbunden sein. Mausrad und analoge Stickrichtungen zählen nicht als Klicks oder Tastendrücke.
- Unter dem Vergleich stehen die drei häufigsten Kombinationen. Eine gleichzeitig gedrückte Kombination zählt beim ersten Loslassen genau einmal. Eingabefilter für die Laufschrift und automatische Sichtbarkeitsregeln ändern die Zählung nicht.
- **Speichern & Stopp** sichert eine lokale Zusammenfassung. **Zurücksetzen** leert die laufende Sitzung und die Heatmap. Danach kannst du eine getrennte Messung starten. A zeigt zunächst die laufende Sitzung, B die letzte Speicherung. Ab zwei gespeicherten Sitzungen kannst du mit den Pfeilen auch ältere Ergebnisse vergleichen. **B löschen** entfernt den gewählten Eintrag. **Alle Statistiken löschen** leert nach Bestätigung die laufende Sitzung und das Archiv.

**Datenschutz** · Bei Textfokus pausiert die Messung. Offene Tastendrücke werden abgebrochen. Die Vorschau zählt nicht mit. Nur beim ausdrücklichen Speichern werden bis zu 20 Zusammenfassungen profilübergreifend lokal abgelegt. Sie enthalten den Speicherzeitpunkt auf die Minute, die Anzahl der Eingaben pro Gerät, die Messzeit, die Summe der Haltezeiten, die Anzahl abgeschlossener Eingaben und die Zahl der Kombinationen. Einzelne Tastenhäufigkeiten und Kürzel bleiben im Arbeitsspeicher der aktuellen Sitzung. Ein Neuladen der Benutzeroberfläche verwirft ungespeicherte Daten.

Mit `/inputmonitor train` übst du auch bei ausgeschalteter Statistik. Probiere **Strg+Q**, wähle mit den Pfeilen weitere Übungen oder trage unter **Eigenes Kürzel** eine Kombination wie `SHIFT+M4` ein. Der Trainer meldet fehlende oder falsche Tasten und zu frühes Loslassen. Lass zwischen Versuchen alle Tasten los. Deine normalen Spielbelegungen bleiben aktiv. Bei Kampfbeginn schließt sich der Trainer. Die Treffer und Fehler werden nicht gespeichert.

## Versionshinweise in Addon Gazette

Auf WoW Forever kannst du [Addon Gazette](https://github.com/simonjacknine/addongazette) zusätzlich zu InputMonitor installieren, um Versionshinweise im Spiel zu lesen. Öffne mit `/gazette` den Katalog und wähle den Stern neben **InputMonitor**, um die **Daily News** zu abonnieren.

Ab Gazette 1.0.0 kannst du nach Änderungstyp filtern. Beim Wechsel zwischen Deutsch, Englisch, Französisch und Spanisch bleibt dein Lesestatus erhalten. Mit `/gazette check InputMonitor` prüfst du den Import. Gazette erhält ausschließlich die mitgelieferten Versionshinweise und Katalogdaten. InputMonitor funktioniert auch ohne Gazette.

## Chatbefehle

| Befehl | Funktion |
| --- | --- |
| `/inputmonitor` oder `/inputmonitor options` | Einstellungen außerhalb des Kampfes öffnen. |
| `/inputmonitor place keyboard` | Außerhalb des Kampfes eine feste Position wählen. Ersetze `keyboard` durch `mouse`, `controller` oder `text`, um eine andere Anzeige zu platzieren. Linksklick speichert, Rechtsklick oder Escape bricht ab. Bei Kampfbeginn bricht die Platzierung automatisch ab. |
| `/inputmonitor filters` | Eingabefilter und eigene Namen öffnen. |
| `/inputmonitor profiles` | Profile, Vorlagen und Zuordnungen verwalten. |
| `/inputmonitor privacy` | Lokale Daten verwalten oder löschen (1.6.0). |
| `/inputmonitor export` | Anzeigeoptionen prüfen und kopieren (1.6.0). |
| `/inputmonitor import` | Code prüfen und als neues Profil übernehmen (1.6.0). |
| `/inputmonitor visibility` | Automatische Sichtbarkeit einstellen. |
| `/inputmonitor debug` | Temporäre Eingabediagnose öffnen oder schließen. |
| `/inputmonitor stats` | Sitzungsstatistik, Vergleich und Heatmap öffnen oder schließen. |
| `/inputmonitor stats stop` | Messung auch im Kampf pausieren. |
| `/inputmonitor train` | Training für Tastenkombinationen öffnen oder schließen. |
| `/inputmonitor preview text` | Vorschau für `keyboard`, `mouse`, `controller` oder `text` öffnen oder schließen. |
| `/inputmonitor keys W A S D SPACE` | Eigene Tastenauswahl setzen und anzeigen. |
| `/inputmonitor pos mouse 400 300` | Mittelpunkt der Maus oder ihrer Gruppe auf X 400 und Y 300 setzen. |
| `/inputmonitor reset mouse` | Nur die Mausposition zurücksetzen. Auch mit `keyboard`, `controller` und `text` möglich. |
| `/inputmonitor lock` | Platzierung abbrechen und die vorherige Position beibehalten. |
| `/inputmonitor show` oder `/inputmonitor hide` | Ab 1.6.0 die Anzeige fortsetzen oder für alle Profile pausieren. |
| `/inputmonitor alpha 30` | Hintergrundtransparenz für Geräte und Laufschrift einstellen. Der Wert reicht von 0 (deckend) bis 100 (vollständig transparent). |
| `/inputmonitor cursor bottomright` | Tastatur am Mauszeiger verankern. Im reinen Textmodus gilt der Befehl für die Laufschrift. Zur Auswahl stehen `bottomright`, `bottomleft`, `topright`, `topleft` und `fixed`. |
| `/inputmonitor reset` | Im aktiven Profil Tastennamen, Filter, Anzeigen und Positionen zurücksetzen. Ab 1.6.0 bleibt eine manuelle Pause aktiv. |

## Häufige Fragen

- **Warum fehlt ein Gerät?** Prüfe **Eingabequellen** und **Sichtbare Geräte**. Eine abgeschaltete Eingabequelle verschwindet auch aus der Laufschrift. Wenn du nur die Gerätegrafik ausblendest, bleiben die Texte sichtbar.
- **Warum verschwinden Tastatureingaben im Chat?** Solange ein Textfeld wie der Chat den Fokus hat, pausiert InputMonitor die Tastaturerfassung.
- **Warum fehlt das Mausrad?** In der Spielwelt erkennt InputMonitor das Scrollen über den Kamerazoom. Bei einer anderen Radbelegung kann die Anzeige ausbleiben. InputMonitor verändert deine Belegung nicht.
- **Warum fehlt ein kurzer Tastendruck am Controller?** InputMonitor fragt den Controller bis zu 40-mal pro Sekunde und höchstens einmal pro Bild ab. Ein Tastendruck, der vollständig zwischen zwei Abfragen liegt, kann fehlen.

Gib bei einer [Fehlermeldung](https://github.com/simonjacknine/inputmonitor/issues/new) bitte WoW-Client, Build, Add-on-Version, Eingabegerät und die Schritte zum Nachstellen an.

## Projekt

[Versionshinweise](../CHANGELOG.de.md) · [Roadmap](../Roadmap.md) · [Release-Anleitung (Englisch)](releasing.md) · [GNU GPL v3](../LICENSE)
