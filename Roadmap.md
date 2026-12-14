# InputMonitor – Roadmap

Ausgangspunkt ist [Version 1.1.3](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.1.3). Die Reihenfolge orientiert sich an der Zuverlässigkeit der Eingaben, der Lesbarkeit im Spiel und dem Nutzen für Aufnahmen. Die Versionsziele sind Vorschläge. Ein Häkchen bedeutet, dass die Änderung lokal umgesetzt und geprüft wurde. Spieltests und Veröffentlichungen sind eigene Schritte.

## 1.1.4 – Eingaben, Layout und Leistung

Das [Prüfprotokoll](docs/test-1.1.4.md) enthält den Vergleich mit 1.1.3 und die offenen Spieltests.

### Eingaben zuverlässig wiedergeben

- [x] Beim Wechsel von A auf B zuerst losgelassene Controller-Tasten verarbeiten. Eine echte Überschneidung muss weiterhin genau eine Kombination erzeugen.
- [x] Laufende Kombinationen beim Abschalten eines unbeteiligten Geräts erhalten. Beim Gerätewechsel und bei Chatfokus nur betroffene Eingaben verwerfen.
- [x] Restzeit der Controller-Abfragen übernehmen und bei langen Frames höchstens einmal pro Frame abfragen. Kurze Tastendrücke bei simulierten 30, 60 und 144 FPS prüfen.
- [x] Tasten im Einzeltext und in Kombinationen konsistent beschriften. Controller-Symbole aus dem gewählten Layout und lokalisierte Namen für Modifikatoren verwenden.
- [ ] Im Spiel prüfen, welche Clients digitale Gamepad-Ereignisse zuverlässig liefern und wie sich sehr kurze Eingaben zwischen zwei Abfragen erfassen lassen.

### Anzeigen voneinander trennen

- [x] L1 und Steuerkreuz auf PlayStation sowie LB und linken Stick auf Xbox mit mindestens zwei UI-Einheiten Abstand darstellen.
- [x] Geräte und Laufschrift bei gleicher Mauszeiger-Verankerung automatisch gruppieren. Größenwechsel, ausgeblendete Geräte, die vier Ecken und den Platz für die Textbewegung berücksichtigen.
- [x] Mit `/inputmonitor reset` dieselben Positionen wie bei einer Neuinstallation herstellen. Auf der Positionsseite auch die gespeicherten Koordinaten zurücksetzen und die übrigen Seiten beibehalten.
- [x] Bei schnellen Eingaben die fünf Textbahnen so belegen, dass die sechste Eingabe nicht die erste verdeckt. Gleichzeitige Eingaben, lange Kombinationen und alle vier Laufrichtungen prüfen.

### Arbeit pro Frame reduzieren

- [x] Bei abgeschalteter Geräteansicht und Laufschrift die Erfassung pausieren. Die Platzierung und das erneute Einschalten müssen funktionieren.
- [x] Statische Effekte nur bei Aktivierung und Effektwechsel zeichnen. Animierte Effekte und das Erlöschen nach dem Loslassen weiter aktualisieren.
- [x] Leere Listen gehaltener Tasten überspringen, die aktuelle Uhrzeit wiederverwenden und Menüwechsel ohne permanente Sichtbarkeitsabfragen erkennen.
- [x] Controller- und Menüabfragen sowie die Anzahl der Textpositionierungen in der Simulation mit 1.1.3 vergleichen.
- [ ] Im Spiel CPU-Zeit, kurze Eingaben und Lesbarkeit bei 30, 60 und 144 FPS vergleichen. Aufrufe im Mock und Leistung im Spiel getrennt auswerten.

### Freigabe

- [x] Regressionstests ausführen und das lokale ZIP mit `tools/package_release.py` und SHA-256 prüfen.
- [ ] Im WoW-Client mit gespeichertem Profil und frischer Installation testen. Kampf, Chat, Menüs, Controller-Wechsel, Bildschirmränder und unterschiedliche UI-Skalierungen einbeziehen.
- [x] [GitHub-Release 1.1.4](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.1.4) mit ZIP und SHA-256-Prüfsumme veröffentlichen und die [CurseForge-Datei 10240241](https://edge.forgecdn.net/files/10240/241/InputMonitor-1.1.4.zip) mit dem GitHub-Paket vergleichen.

## 1.2.0 – Darstellung und Vorschau

- [x] Geräte einzeln skalieren und Schriftgröße, Rahmenbreite, abgerundete Tasten und Hervorhebungsfarben anbieten.
- [ ] Tastengröße und Tastenabstände unabhängig von der Geräteskalierung einstellbar machen.
- [x] Neben Vollformat und TKL auch 75 %, 65 %, 60 %, WASD und eine freie Tastenauswahl anbieten.
- [ ] Eigene Geräteansicht mit zuletzt verwendeten Tasten ergänzen.
- [ ] Mausvarianten für 3, 5, 8, 12 und 17 Tasten anbieten. Zusätzliche Tastenreihen unter dem Gehäuse ausblendbar machen.
- [x] Analogsticks beweglich darstellen und Trigger stufenlos anzeigen, sofern der Client Achsenwerte liefert.
- [ ] Farben für Beschriftungen und Rahmen sowie die Deckkraft von Gehäuse, Tasten und Schrift getrennt einstellen.
- [x] Abstände innerhalb von Gruppen, Raster, Einrasten und numerische Koordinaten ergänzen. Gespeicherte Einzelpositionen beim Wechsel bewahren.
- [x] Eine Live-Vorschau mit simulierten Eingaben für Layouts, Effekte und Text anbieten.

## 1.3.0 – Profile und automatische Sichtbarkeit

- [ ] Profile erstellen, duplizieren, importieren und exportieren. Wechsel je Charakter und Spezialisierung ermöglichen.
- [ ] Vorlagen für Streaming, PvP, Raids und eine minimalistische Ansicht bereitstellen.
- [ ] Controller bei fehlender Verbindung optional ausblenden und bei Wiederverbindung automatisch anzeigen. Eine manuelle Vorschau ermöglichen.
- [ ] Sichtbarkeit nach aktivem Eingabegerät, Kampf, Instanz, Schlachtfeld, Chat, AFK und Inaktivität steuern. Ausblendzeit konfigurierbar machen.

## 1.4.0 – Laufschrift und Eingabeverlauf

- [x] Als Alternative zur Laufschrift einen festen Verlauf mit einstellbarer Zeilenzahl, Zeitangaben und Gerätefarben anbieten.
- [x] Wiederholungen wie `W × 4` auf Wunsch zusammenfassen. Kombinationen als eine Eingabe behandeln.
- [x] Schriftarten, Größe, Konturen, Geschwindigkeit, Anzahl der Textbahnen und Kombinationen mit dem Mausrad ergänzen.
- [ ] Schatten, dynamische Abstände und weitere Animationen für die Laufschrift ergänzen.

## 1.5.0 – Lokale Sitzungsstatistik

- [ ] Optional Anschläge und Mausklicks pro Minute, häufige Kombinationen und Sitzungsdauer anzeigen.
- [ ] Eine Heatmap der Tastenbelegung anbieten. Statistik lokal halten, Chat- und Texteingaben ausschließen und das Löschen der Daten ermöglichen.

## Versionsübergreifende Codequalität

- [x] Die Test-Suite bei Pushes und Pull Requests gegen `main` ausführen. Die Paketprüfung beim Release-Tag beibehalten.
- [ ] Eingabeerkennung, Laufschrift und Einstellungen schrittweise aus `Core.lua` auslagern. Pro Schritt die Ladefolge im TOC, bestehende Einstellungen und die unterstützten Clients prüfen.
