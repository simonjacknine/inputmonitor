# Input Monitor – Roadmap

**Stand 30.12.2026** · Veröffentlicht [1.5.0](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.5.0) · Spieltests offen · Nächstes Ziel **1.6.0**

Wir gleichen die Roadmap zu Beginn und zum Abschluss jeder Arbeitssitzung mit Code, Tests und Versionshinweisen ab. Ein Häkchen bei einer Funktion bedeutet, dass sie umgesetzt und lokal geprüft ist. Spieltests und Veröffentlichungen haben eigene Einträge.

| Version | Schwerpunkt |
| --- | --- |
| **1.2.1** | Ingame-Icon, Mausoptionen und kleinere Verbesserungen |
| **1.3.0** | Eingabefilter, eigene Beschriftungen und erweiterte Vorschau |
| **1.4.0** | Profile, automatische Sichtbarkeit und Debugging |
| **1.5.0** | Heatmap, Statistiken und Trainingsmodus |
| **1.6.0** | Datenschutz, Profilaustausch und weitere Individualisierung |

## 1.2.1 – Ingame-Icon, Mausoptionen und kleinere Verbesserungen

- [x] Das native WoW-Icon `INV_Gizmo_01` über die TOC in der Add-on-Übersicht anzeigen.
- [x] Im Abschnitt **Maus** der Geräteansicht 3, 5, 8, 12 oder 17 Tasten anbieten. Mausrad hoch und runter bleiben separat sichtbar.
- [x] Zusatzreihen unter dem Mausgehäuse ausblenden können. Das Tastenschema, alle zehn Skins und die Live-Vorschau berücksichtigen.
- [x] Vorhandene Einstellungen beibehalten. Ausgeblendete Tasten weiterhin für Laufschrift, Kombinationen und Verlauf erfassen.
- [x] Die Erkennung des Mausrads über Kamerazoom in den Optionen erklären.
- [x] Versionshinweise in allen vier Sprachen erstellen, Addon Gazette aktualisieren, Tests und ZIP-Prüfung ausführen.
- [ ] Im Spiel Icon, Mausrad, seitliche Tasten, Gruppenpositionen, Vorschau, Zurücksetzen und die Social-Optionen prüfen. Ergebnisse je [Client](tools/client-versions.json) festhalten.
- [x] [GitHub-Release 1.2.1](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.2.1) veröffentlicht und CurseForge-Upload für alle fünf Clients bestätigt. [Datei 10324870](https://edge.forgecdn.net/files/10324/870/InputMonitor-1.2.1.zip) stimmt per SHA-256 mit dem GitHub-Paket überein.

**Abgleich vom 15.12.2026** · 96 automatische Tests bestanden. Alle 110 Kombinationen aus Mausansicht, Tastenzahl und Zusatzreihen wurden in der Simulation geprüft. ZIP, Prüfsumme und Gazette-Eintrag 7 sind validiert. Nächster Schritt ist der Spieltest mit einem vorhandenen Profil und einer frischen Konfiguration.

## 1.3.0 – Eingabefilter, eigene Beschriftungen und erweiterte Vorschau

- [x] Pro Gerät die Eingaben für Laufschrift und Verlauf auswählen. Bewegungstasten, Kameraklicks und Stickrichtungen optional nur am Gerät anzeigen.
- [x] Alle Eingaben, nur Kombinationen oder Modifikatoren mit der aktuellen Taste anzeigen. Den bisherigen Modus als Standard erhalten.
- [x] Eigene Namen vergeben und wahlweise Taste, Name oder beides anzeigen. Verschiedene Eingaben mit gleichem Namen getrennt zählen.
- [x] In der Vorschau Laufen mit Tastenkürzel, Maus mit Modifikator und schnelle Folgen simulieren. Beispiele vom echten Verlauf trennen.
- [x] Automatische Tests und Lua-Prüfung für die fünf aktiven [Clients](tools/client-versions.json) ausführen. Versionshinweise in vier Sprachen, Addon Gazette und ZIP prüfen.
- [ ] Im Spiel mit bestehenden und neuen Einstellungen die [Eingabefilter](docs/README.de.md#eingaben-filtern-und-tastenkürzel-benennen), Namensverwaltung, Vorschau und den festen Verlauf je Client prüfen. Chatfokus, Social-Optionen und Wechsel in den Kampf einbeziehen.
- [x] [GitHub-Release 1.3.0](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.3.0) veröffentlicht und CurseForge-Upload für alle fünf Clients bestätigt. [Datei 10353599](https://edge.forgecdn.net/files/10353/599/InputMonitor-1.3.0.zip) stimmt mit der [SHA-256-Prüfsumme des GitHub-Pakets](https://github.com/simonjacknine/inputmonitor/releases/download/v1.3.0/SHA256SUMS.txt) überein.

**Prüfbeispiel** · W bleibt gedrückt und leuchtet weiter. Beim ersten Loslassen von Strg oder Q erscheint mit aktivem Bewegungsfilter genau einmal „STRG + Q · Unterbrechen“. Beim späteren Loslassen von W entsteht kein zusätzlicher Text.

**Abgleich vom 16.12.2026** · 110 automatische Tests bestanden. Mit dem Code aus der Release-ZIP wurden zusätzlich 216 Varianten des Prüfbeispiels in Lua 5.1 simuliert. Sie decken sechs Sprachumgebungen, drei Eingabemodi, Laufschrift und Verlauf sowie alle sechs Reihenfolgen beim Loslassen ab. Der [Release-Build](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.3.0) hat Gazette-Eintrag 8 und das Paket validiert. Alle 28 Dateien stimmen mit dem [Tag `v1.3.0`](https://github.com/simonjacknine/inputmonitor/tree/v1.3.0) überein.

## 1.4.0 – Profile, automatische Sichtbarkeit und Debugging

- [x] Vorhandene Einstellungen als Standardprofil übernehmen. Profile erstellen, kopieren, wechseln und je Charakter oder Spezialisierung auswählen. Automatische Wechsel im Kampf zurückstellen.
- [x] Vorlagen für Streaming, Gaming und Debugging sowie kompakte Ansichten für PvP und Raids anbieten.
- [x] Geräte bei Aktivität oder Gerätewechsel und den Controller bei Verbindung automatisch anzeigen. Verzögert ausblenden und beim Aufwachen die erste Eingabe mitnehmen.
- [x] Optional nach Kampf, Instanz, Schlachtfeld, Chat, AFK und Inaktivität ein- oder ausblenden.
- [x] Eine lokale Zeitleiste der letzten zehn Sekunden mit Drücken, Loslassen, Haltedauer, Überschneidungen und Filtergründen anbieten. Einfrieren und Löschen ermöglichen. Bei Textfokus löschen und pausieren.
- [x] Eingabequellen, erkannte Controller und Achsen anzeigen. Optional einmal pro Bild abfragen. Gleichzeitige Meldungen derselben Stickrichtung über Taste und Achse zusammenfassen.
- [x] [Profile und Sichtbarkeit](tests/test_profiles.py) sowie [Diagnose und Controller](tests/test_diagnostics.py) in Lua 5.1 prüfen. Anleitungen auf [Deutsch](docs/README.de.md#profile-sichtbarkeit-und-diagnose) und [Englisch](README.md#profiles-visibility-and-diagnostics) aktualisieren.
- [ ] Im Spiel je [Client](tools/client-versions.json) frische und vorhandene Einstellungen, Neuladen, Spezialisierungswechsel, Regelkombinationen, erste Eingabe, Chat und Kampfbeginn prüfen. Sehr kurze digitale Controller-Eingaben, Achsenzuordnung, Doppelmeldungen und CPU-Zeit mit beiden Abfrageraten vergleichen.
- [x] Für die Freigabe TOC, Versionshinweise in vier Sprachen und Addon Gazette auf 1.4.0 aktualisieren. Das endgültige ZIP erneut prüfen.
- [x] [GitHub-Release 1.4.0](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.4.0) veröffentlicht und CurseForge-Upload für alle fünf Clients bestätigt. [Datei 10406833](https://edge.forgecdn.net/files/10406/833/InputMonitor-1.4.0.zip) ist bytegenau identisch mit dem [GitHub-Paket](https://github.com/simonjacknine/inputmonitor/releases/download/v1.4.0/InputMonitor-1.4.0.zip).

**Abgleich vom 18.12.2026** · Alle 127 Tests bestehen im Projekt und mit dem entpackten Paket 1.4.0. Alle 31 Dateien aus dem [Release-Build](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.4.0) stimmen mit dem [Tag `v1.4.0`](https://github.com/simonjacknine/inputmonitor/tree/v1.4.0) überein. Die [SHA-256-Prüfsumme](https://github.com/simonjacknine/inputmonitor/releases/download/v1.4.0/SHA256SUMS.txt), Ladefolge und Gazette-Eintrag 9 wurden geprüft. Die bisherigen acht Gazette-Einträge blieben unverändert. HatedWoW meldet für alle fünf Clientvarianten keine Lua-Fehler. Die Warnungen betreffen dieselben fünf UI-Funktionen wie in 1.3.0, die im API-Index fehlen.

**Controller-Simulation** · Je 120-mal war eine Taste für genau ein Bild gedrückt, jeweils mit zehn freien Bildern Abstand. Die Zahlen hängen vom Zeitpunkt der Eingabe relativ zur Abfrage ab. Bei gleichzeitiger Meldung über Taste und Stickachse erschien in der Simulation je Richtung nur ein Drücken und Loslassen.

| Simulierte Bildrate | Standard mit 25 ms Intervall | Abfrage pro Bild |
| --- | --- | --- |
| 30 FPS | 120 von 120 | 120 von 120 |
| 60 FPS | 79 von 120 | 120 von 120 |
| 144 FPS | 30 von 120 | 120 von 120 |

Eingaben vollständig zwischen zwei Bildern können bei beiden Verfahren fehlen. Die Prüfung mit echter Hardware und den einzelnen WoW-Clients steht aus.

## 1.5.0 – Heatmap, Statistiken und Trainingsmodus

- [x] Die Häufigkeit jeder Taste in der aktuellen Sitzung als zuschaltbare Heatmap auf der Tastatur anzeigen. Gedrückte Tasten behalten ihre Hervorhebungsfarbe.
- [x] Unter `/inputmonitor stats` die Messung manuell starten und pausieren. Anzahl, Eingaben pro Minute, mittlere Haltedauer und Messzeit je Gerät sowie die drei häufigsten Kombinationen der laufenden Sitzung anzeigen.
- [x] Auf Wunsch bis zu 20 lokale Zusammenfassungen speichern. Zwei Sitzungen nebeneinander vergleichen und nach Bestätigung einzelne Einträge oder alle Statistiken löschen.
- [x] Unter `/inputmonitor train` vorgegebene und eigene Kombinationen üben. Falsche oder fehlende Tasten und zu frühes Loslassen direkt anzeigen. Das Training funktioniert auch bei ausgeschalteter Statistik.
- [x] [Statistik, Heatmap, Archiv und Training](tests/test_sessions.py) in Lua 5.1 prüfen. Bedienung und Datenschutz auf [Deutsch](docs/README.de.md#sitzungsstatistik-und-training) und [Englisch](README.md#session-statistics-and-training) dokumentieren.
- [ ] Im Spiel je [Client](tools/client-versions.json) Lesbarkeit, Tastaturwechsel, kurze Eingaben und CPU-Zeit bei 30, 60 und 144 FPS prüfen. Chatfokus, Profilwechsel, Controller-Verbindung, Training mit aktiven Spielbelegungen und Kampfbeginn testen. Speichern und Löschen nach `/reload` kontrollieren.
- [x] Für die Freigabe TOC, Versionshinweise in vier Sprachen und Addon Gazette auf 1.5.0 aktualisieren. Das endgültige ZIP erneut prüfen.
- [x] [GitHub-Release 1.5.0](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.5.0) veröffentlicht und CurseForge-Upload für alle fünf Clients bestätigt. [CurseForge-Datei 10520250](https://edge.forgecdn.net/files/10520/250/InputMonitor-1.5.0.zip) ist bytegenau identisch mit dem [GitHub-Paket](https://github.com/simonjacknine/inputmonitor/releases/download/v1.5.0/InputMonitor-1.5.0.zip).

**Abgleich vom 22.12.2026** · Alle 142 Tests, darunter 15 neue, bestehen im Projekt und im entpackten GitHub-Paket 1.5.0. Alle 34 Dateien aus dem [Release-Build](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.5.0) stimmen mit dem [Tag `v1.5.0`](https://github.com/simonjacknine/inputmonitor/tree/v1.5.0) überein. Die [SHA-256-Prüfsumme](https://github.com/simonjacknine/inputmonitor/releases/download/v1.5.0/SHA256SUMS.txt) wurde geprüft. Der neue Gazette-Eintrag 10 wurde für enUS, deDE, frFR, esES und esMX geprüft. Die neun bisherigen Einträge blieben unverändert. HatedWoW meldet für alle fünf Clientvarianten keine Lua-Fehler. Die Warnungen betreffen dieselben fünf im API-Index fehlenden UI-Funktionen wie in 1.4.0.

**Simulation** · Bei allen 150 Kombinationen aus Layout und Tastaturansicht blieb die Heatmap korrekt. Bei 20.000 simulierten Tastendrücken mit 10.000 Kombinationen und ausgeschalteten Anzeigen entstanden während der Messung keine weiteren UI-Frames.

**Datenschutz** · Diagnose und Statistik bleiben optional. Bei Textfokus die Erfassung pausieren und temporäre Diagnosedaten löschen. Keine Chattexte, simulierten Eingaben oder vollständigen Eingabefolgen speichern.

## 1.6.0 – Datenschutz, Profilaustausch und weitere Individualisierung

- [x] Den Privatsphärenmodus für neue Profile und die Streaming-Vorlage einschalten. Bestehende Regeln beibehalten. Bei Textfokus im Privatsphärenmodus auch Statistik, Training, Diagnose, Vorschau und Messanzeige verbergen.
- [x] Aktive Messungen mit Pausenknopf kennzeichnen und im Training darauf hinweisen. Beim Profilwechsel Tastendetails und Heatmap löschen. Ungespeicherte Summen nur auf ausdrücklichen Wunsch fortsetzen.
- [x] Mit `/inputmonitor privacy` Profile löschen, Zuordnungen einzeln je Profil oder gemeinsam aufheben und nach Bestätigung alle lokalen Addon-Daten zurücksetzen. Ältere Archivbestände sichtbar machen und eine bestätigte Bereinigung auf 20 Einträge anbieten.
- [x] Verborgene Texte, abgebrochene Eingaben und Bestätigungsdialoge bereinigen. Bei Migration und Profilkopien nur bekannte Felder übernehmen.
- [x] Darstellung über `/inputmonitor export` und `/inputmonitor import` als IM1-Code teilen. Nur freigegebene Anzeigeoptionen zulassen, vor dem Anlegen des neuen Profils prüfen und anzeigen. Persönliche Texte, Filter, Zuordnungen, Positionen, Eingaben und Statistiken bleiben lokal.
- [x] Als Option des festen Verlaufs die letzten drei bis sechs unterschiedlichen Eingaben horizontal anzeigen. Bei Textfokus die gesamte Leiste unabhängig von der Profilregel leeren.
- [x] Datenschutz auf [Deutsch](docs/DATENSCHUTZ.md) und [Englisch](PRIVACY.md) dokumentieren. Den automatischen Hinweis für CurseForge-Dateieinträge ab 1.6.0 [offline prüfen](tests/test_curseforge_publish.py). Git-Autor und Committer in diesem Checkout auf die GitHub-No-Reply-Adresse einstellen.
- [x] Die manuelle Pause für alle Profile speichern. `/inputmonitor hide` und das Deaktivieren in den Einstellungen überstehen Profilwechsel, Kampfende, Zurücksetzen, Löschen und Aufheben von Zuordnungen. Anzeige und Messung getrennt fortsetzen.
- [x] Im Modus **Name** lokale Beschriftungen beim Import nach Bestätigung übernehmen. Zusätzliche sichtbare Tasten, längere Verläufe und Uhrzeiten in der Vorschau kennzeichnen. Bei Änderungen erneut prüfen.
- [x] Bedienklicks in der Datenverwaltung, den Editoren und der Importansicht aus der Eingabeanzeige, Statistik und Diagnose ausnehmen. Inaktive Profile, Zuordnungen, Tastenlisten und Archivzeitstempel beim Laden prüfen.
- [ ] Schatten, Hüpfen, Auflösen und Zerplatzen für die Laufschrift ergänzen. Eine ruhige Anzeige ohne Wackeln anbieten und Platz für die Bewegung reservieren.
- [ ] Tastengröße und Abstand unabhängig skalieren. Beschriftung, Rahmen und Deckkraft von Gehäuse, Tasten und Schrift separat einstellen.
- [ ] In der Vorschau Tasten anklicken und anordnen.

**Automatische Prüfungen vom 30.12.2026** · 173 Tests im Projekt und erneut im entpackten lokalen Testpaket bestanden, darunter 30 [Datenschutztests](tests/test_privacy.py). Die 36 Paketdateien, SHA-256, Workflows und Gazette-Eintrag 10 in fünf Sprachvarianten sind geprüft. HatedWoW hat alle 20 Lua-Module je Client ohne Fehler geprüft. Die 32 Warnungen je Client entsprechen dem Ausgangsstand. Das Testpaket verwendet die unveränderte TOC-Version 1.5.0.

**Nachprüfung vom 30.12.2026** · 189 Projekttests bestanden, darunter 46 [Datenschutztests](tests/test_privacy.py). In 20 simulierten Profilwechseln über fünf Sprachvarianten blieb die manuelle Pause aktiv. HatedWoW meldete für alle 20 Lua-Dateien je Client keine Fehler und dieselben 32 Warnungen wie zuvor.

**Spieltests**

- [ ] Auf allen [fünf Clients](tools/client-versions.json) frische und bestehende Profile mit Chat, Suche, Makroeditor und fremden Textfeldern prüfen. Schnelle Fokuswechsel, Maus, Controller, Tastenleiste, Statistik im Stream, Trainer und Pausenknopf im Kampf testen.
- [ ] Importvorschau, Löschen, übergroßes Archiv, Profilzuordnungen und gespeicherte Einstellungen nach `/reload` und erneutem Einloggen kontrollieren. Auch lokale Sicherungskopien berücksichtigen.
- [ ] Im Stream nach `/inputmonitor hide` die Spezialisierung im Kampf wechseln, das Profil lösen und die Oberfläche neu laden. Erst mit `/inputmonitor show` wieder einblenden. Bei IM1-Importen Maskierung, Warnungen und Abbrechen je Client prüfen.

**Veröffentlichung**

- [ ] Nach Abschluss der übrigen Funktionen Version und Patchnotes für 1.6.0 anhand der [Release-Anleitung](docs/releasing.md) vorbereiten, Gazette und CurseForge prüfen und veröffentlichen. Die allgemeine CurseForge-Projektbeschreibung separat um den Datenschutzhinweis ergänzen.

## Fortlaufende Prüfungen

- [x] Am 30.12.2026 die GitHub-No-Reply-Adressen für Autor und Committer in allen Branches und Tags geprüft. Die Dokumentation verweist auf die jeweiligen Versions-Tags. Alle zehn Releases und 18 Release-Dateien wurden abgeglichen.
- [ ] Die verbliebenen Verweise geschlossener Pull Requests und zwischengespeicherte Git-Objekte mit GitHub Support klären. Die Aufbewahrung der lokalen Sicherungen festlegen.
- [ ] Im Spiel bei 30, 60 und 144 FPS kurze Eingaben, Lesbarkeit und CPU-Zeit prüfen. Simulation und Spielmessungen getrennt dokumentieren.
- [ ] Eingabeerkennung, Text und Einstellungen schrittweise aus `Core.lua` auslagern. Ladefolge, bestehende Einstellungen und die unterstützten Clients bei jedem Schritt prüfen.

Der [frühere Plan bis 1.2.0](https://github.com/simonjacknine/inputmonitor/blob/v1.2.0/Roadmap.md) und das [Prüfprotokoll zu 1.1.4](docs/test-1.1.4.md) dokumentieren die bisherigen Arbeiten.
