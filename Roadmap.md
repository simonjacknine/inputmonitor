# Input Monitor – Roadmap

**Stand 16.12.2026** · Veröffentlicht [1.3.0](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.3.0) · Spieltests offen · Nächstes Ziel **1.4.0**

Wir gleichen die Roadmap zu Beginn und zum Abschluss jeder Arbeitssitzung mit Code, Tests und Versionshinweisen ab. Ein Häkchen bei einer Funktion bedeutet, dass sie umgesetzt und lokal geprüft ist. Spieltests und Veröffentlichungen haben eigene Einträge.

| Version | Schwerpunkt |
| --- | --- |
| **1.2.1** | Ingame-Icon, Mausoptionen und kleinere Verbesserungen |
| **1.3.0** | Eingabefilter, eigene Beschriftungen und erweiterte Vorschau |
| **1.4.0** | Profile, automatische Sichtbarkeit und Debugging |
| **1.5.0** | Heatmap, Statistiken und Trainingsmodus |
| **1.6.0** | Profilaustausch und weitere Individualisierung |

## 1.2.1 – Ingame-Icon, Mausoptionen und kleinere Verbesserungen

- [x] Das native WoW-Icon `INV_Gizmo_01` über die TOC in der Add-on-Übersicht anzeigen.
- [x] Im Abschnitt **Maus** der Geräteansicht 3, 5, 8, 12 oder 17 Tasten anbieten. Mausrad hoch und runter bleiben separat sichtbar.
- [x] Zusatzreihen unter dem Mausgehäuse ausblenden können. Das Tastenschema, alle zehn Skins und die Live-Vorschau berücksichtigen.
- [x] Vorhandene Einstellungen beibehalten. Ausgeblendete Tasten weiterhin für Laufschrift, Kombinationen und Verlauf erfassen.
- [x] Die Erkennung des Mausrads über Kamerazoom in den Optionen erklären.
- [x] Versionshinweise in allen vier Sprachen erstellen, Addon Gazette aktualisieren, Tests und ZIP-Prüfung ausführen.
- [ ] Im Spiel Icon, Mausrad, seitliche Tasten, Gruppenpositionen, Vorschau, Zurücksetzen und die Social-Optionen prüfen. Ergebnisse je [Client](tools/client-versions.json) festhalten.
- [x] [GitHub-Release 1.2.1](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.2.1) veröffentlicht und [CurseForge-Upload für alle fünf Clients](https://github.com/simonjacknine/inputmonitor/actions/runs/49536217405) bestätigt. [Datei 10324870](https://edge.forgecdn.net/files/10324/870/InputMonitor-1.2.1.zip) stimmt per SHA-256 mit dem GitHub-Paket überein.

**Abgleich vom 15.12.2026** · 96 automatische Tests bestanden. Alle 110 Kombinationen aus Mausansicht, Tastenzahl und Zusatzreihen wurden in der Simulation geprüft. ZIP, Prüfsumme und Gazette-Eintrag 7 sind validiert. Nächster Schritt ist der Spieltest mit einem vorhandenen Profil und einer frischen Konfiguration.

## 1.3.0 – Eingabefilter, eigene Beschriftungen und erweiterte Vorschau

- [x] Pro Gerät die Eingaben für Laufschrift und Verlauf auswählen. Bewegungstasten, Kameraklicks und Stickrichtungen optional nur am Gerät anzeigen.
- [x] Alle Eingaben, nur Kombinationen oder Modifikatoren mit der aktuellen Taste anzeigen. Den bisherigen Modus als Standard erhalten.
- [x] Eigene Namen vergeben und wahlweise Taste, Name oder beides anzeigen. Verschiedene Eingaben mit gleichem Namen getrennt zählen.
- [x] In der Vorschau Laufen mit Tastenkürzel, Maus mit Modifikator und schnelle Folgen simulieren. Beispiele vom echten Verlauf trennen.
- [x] Automatische Tests und Lua-Prüfung für die fünf aktiven [Clients](tools/client-versions.json) ausführen. Versionshinweise in vier Sprachen, Addon Gazette und ZIP prüfen.
- [ ] Im Spiel mit bestehenden und neuen Einstellungen die [Eingabefilter](docs/README.de.md#eingaben-filtern-und-tastenkürzel-benennen), Namensverwaltung, Vorschau und den festen Verlauf je Client prüfen. Chatfokus, Social-Optionen und Wechsel in den Kampf einbeziehen.
- [x] [GitHub-Release 1.3.0](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.3.0) veröffentlicht und [CurseForge-Upload für alle fünf Clients](https://github.com/simonjacknine/inputmonitor/actions/runs/49785791003) bestätigt. [Datei 10353599](https://edge.forgecdn.net/files/10353/599/InputMonitor-1.3.0.zip) stimmt mit der [SHA-256-Prüfsumme des GitHub-Pakets](https://github.com/simonjacknine/inputmonitor/releases/download/v1.3.0/SHA256SUMS.txt) überein.

**Prüfbeispiel** · W bleibt gedrückt und leuchtet weiter. Beim ersten Loslassen von Strg oder Q erscheint mit aktivem Bewegungsfilter genau einmal „STRG + Q · Unterbrechen“. Beim späteren Loslassen von W entsteht kein zusätzlicher Text.

**Abgleich vom 16.12.2026** · 110 automatische Tests bestanden. Mit dem Code aus der Release-ZIP wurden zusätzlich 216 Varianten des Prüfbeispiels in Lua 5.1 simuliert. Sie decken sechs Sprachumgebungen, drei Eingabemodi, Laufschrift und Verlauf sowie alle sechs Reihenfolgen beim Loslassen ab. Der [Release-Build](https://github.com/simonjacknine/inputmonitor/actions/runs/49785557777) hat Gazette-Eintrag 8 und das Paket validiert. Alle 28 Dateien stimmen mit dem Tag `v1.3.0` überein.

## 1.4.0 – Profile, automatische Sichtbarkeit und Debugging

- [ ] Aktuelle Einstellungen in das Standardprofil übernehmen. Profile erstellen, kopieren, wechseln und je Charakter oder Spezialisierung auswählen.
- [ ] Vorlagen für Streaming, Gaming und Debugging sowie kompakte Ansichten für PvP und Raids anbieten.
- [ ] Geräte bei Verbindung, Aktivität oder Gerätewechsel automatisch anzeigen. Verzögert ausblenden und beim Aufwachen die erste Eingabe mitnehmen.
- [ ] Optional nach Kampf, Instanz, Schlachtfeld, Chat, AFK und Inaktivität ein- oder ausblenden.
- [ ] Eine lokale Zeitleiste der letzten zehn Sekunden mit Drücken, Loslassen, Haltedauer, Überschneidungen und Filtergründen anbieten. Einfrieren und Löschen ermöglichen.
- [ ] Erkannte Geräte und Achsen anzeigen. Sehr kurze digitale Controller-Eingaben je Client untersuchen und doppelte Meldungen verhindern.

## 1.5.0 – Heatmap, Statistiken und Trainingsmodus

- [ ] Tastenhäufigkeit direkt auf der Tastatur darstellen.
- [ ] Anschläge und Mausklicks pro Minute, häufige Kombinationen, mittlere Haltedauer und Sitzungsdauer je Gerät auswerten.
- [ ] Sitzungen über freiwillig gespeicherte lokale Summen vergleichen. Daten einzeln und vollständig löschen können.
- [ ] Im Trainingsmodus vorgegebene Tastenkombinationen üben und Abweichungen sofort anzeigen.

**Datenschutz** · Diagnose und Statistik bleiben optional. Bei Textfokus die Erfassung pausieren und temporäre Diagnosedaten löschen. Keine Chattexte, simulierten Eingaben oder vollständigen Eingabefolgen speichern.

## 1.6.0 – Profilaustausch und weitere Individualisierung

- [ ] Profile als versionierten Text teilen, vor dem Import prüfen und in der Vorschau anzeigen. Keine Eingabedaten exportieren.
- [ ] Schatten, Hüpfen, Auflösen und Zerplatzen für die Laufschrift ergänzen. Eine ruhige Anzeige ohne Wackeln anbieten und Platz für die Bewegung reservieren.
- [ ] Tastengröße und Abstand unabhängig skalieren. Beschriftung, Rahmen und Deckkraft von Gehäuse, Tasten und Schrift separat einstellen.
- [ ] In der Vorschau Tasten anklicken und anordnen.
- [ ] Die letzten drei bis sechs unterschiedlichen Eingaben als kompakte horizontale Tastenleiste zeigen.

## Fortlaufende Prüfungen

- [ ] Im Spiel bei 30, 60 und 144 FPS kurze Eingaben, Lesbarkeit und CPU-Zeit prüfen. Simulation und Spielmessungen getrennt dokumentieren.
- [ ] Eingabeerkennung, Text und Einstellungen schrittweise aus `Core.lua` auslagern. Ladefolge, bestehende Einstellungen und die unterstützten Clients bei jedem Schritt prüfen.

Der [frühere Plan bis 1.2.0](https://github.com/simonjacknine/inputmonitor/blob/6464df5/Roadmap.md) und das [Prüfprotokoll zu 1.1.4](docs/test-1.1.4.md) dokumentieren die bisherigen Arbeiten.
