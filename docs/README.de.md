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

## Versionshinweise in Addon Gazette

Auf WoW Forever kannst du [Addon Gazette](https://github.com/simonjacknine/addongazette) zusätzlich zu InputMonitor installieren, um Versionshinweise im Spiel zu lesen. Öffne mit `/gazette` den Katalog und wähle den Stern neben **InputMonitor**, um die **Daily News** zu abonnieren.

Ab Gazette 1.0.0 kannst du nach Änderungstyp filtern. Beim Wechsel zwischen Deutsch, Englisch, Französisch und Spanisch bleibt dein Lesestatus erhalten. Mit `/gazette check InputMonitor` prüfst du den Import. Gazette erhält ausschließlich die mitgelieferten Versionshinweise und Katalogdaten. InputMonitor funktioniert auch ohne Gazette.

## Chatbefehle

| Befehl | Funktion |
| --- | --- |
| `/inputmonitor` oder `/inputmonitor options` | Einstellungen außerhalb des Kampfes öffnen. |
| `/inputmonitor place keyboard` | Außerhalb des Kampfes eine feste Position wählen. Ersetze `keyboard` durch `mouse`, `controller` oder `text`, um eine andere Anzeige zu platzieren. Linksklick speichert, Rechtsklick bricht ab. |
| `/inputmonitor lock` | Platzierung abbrechen und die vorherige Position beibehalten. |
| `/inputmonitor show` oder `/inputmonitor hide` | Ausgewählte Anzeigen gemeinsam ein- oder ausblenden. |
| `/inputmonitor alpha 30` | Hintergrundtransparenz für Geräte und Laufschrift einstellen. Der Wert reicht von 0 (deckend) bis 100 (vollständig transparent). |
| `/inputmonitor cursor bottomright` | Tastatur am Mauszeiger verankern. Im reinen Textmodus gilt der Befehl für die Laufschrift. Zur Auswahl stehen `bottomright`, `bottomleft`, `topright`, `topleft` und `fixed`. |
| `/inputmonitor reset` | Anzeigeeinstellungen und Positionen auf die Standardwerte zurücksetzen. |

## Häufige Fragen

- **Warum fehlt ein Gerät?** Prüfe **Eingabequellen** und **Sichtbare Geräte**. Eine abgeschaltete Eingabequelle verschwindet auch aus der Laufschrift. Wenn du nur die Gerätegrafik ausblendest, bleiben die Texte sichtbar.
- **Warum verschwinden Tastatureingaben im Chat?** Solange ein Textfeld wie der Chat den Fokus hat, pausiert InputMonitor die Tastaturerfassung.
- **Warum fehlt ein kurzer Tastendruck am Controller?** InputMonitor fragt den Controller bis zu 40-mal pro Sekunde und höchstens einmal pro Bild ab. Ein Tastendruck, der vollständig zwischen zwei Abfragen liegt, kann fehlen.

Gib bei einer [Fehlermeldung](https://github.com/simonjacknine/inputmonitor/issues/new) bitte WoW-Client, Build, Add-on-Version, Eingabegerät und die Schritte zum Nachstellen an.

## Projekt

[Versionshinweise](../CHANGELOG.de.md) · [Roadmap](../Roadmap.md) · [Release-Anleitung (Englisch)](releasing.md) · [GNU GPL v3](../LICENSE)
