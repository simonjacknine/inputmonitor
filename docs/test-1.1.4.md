# InputMonitor 1.1.4 – Prüfprotokoll

## Lokal geprüft

Die Tests in `tests/` laden das Add-on in der Reihenfolge der TOC mit Lua 5.1 und einer simulierten WoW-Oberfläche. Die Schriftmaße sind Testwerte. Im Spiel verwendet das Add-on die Breite und Höhe der jeweiligen WoW-Schrift.

- Sechs gleichzeitige Eingaben, drei längere Kombinationen, gehaltene Tasten, wechselnde Ausblendzeiten und Richtungswechsel. Die Tests vergleichen die Rechtecke einschließlich Hintergrund.
- Zwölf schnelle Eingaben an vier gemeinsamen Mauszeiger-Ankern in allen Laufrichtungen. Bei alleiniger Textanzeige zusätzlich 60 Eingaben mit maximal 36 sichtbaren Texten und UI-Skalierungen von 0,7, 1 und 1,5.
- Gespeicherte Einstellungen, Neuinstallation, Kampf, Chatfokus, spät geladene Menüs, Gerätewechsel und das Zurücksetzen der Positionen.
- Paketinhalt, SHA-256 und Veröffentlichung mit simulierten GitHub- und CurseForge-Antworten.

### Aufrufzahlen im Vergleich zu 1.1.3

Pro Bildrate liefen zehn simulierte Sekunden mit sechs kurz gedrückten Tasten (A bis F) je halber Sekunde. Anschließend waren beide Anzeigen zehn Sekunden abgeschaltet. Gezählt wurden Aufrufe von `C_GamePad.GetDeviceMappedState` mit aktiver Geräte-ID, `IsVisible` für die beiden Menüs sowie `SetPoint` für die Beschriftungen.

| FPS | Controller aktiv | Controller bei beiden Anzeigen aus | Menüabfragen in 20 s | Textpositionierungen |
| ---: | ---: | ---: | ---: | ---: |
| 30 | 300 → 300 | 300 → 0 | 1.200 → 4 | 3.618 → 3.668 |
| 60 | 300 → 399 | 300 → 0 | 2.400 → 4 | 7.110 → 7.149 |
| 144 | 360 → 399 | 360 → 0 | 5.760 → 4 | 16.872 → 16.911 |

In 1.1.4 wurde die Breite der 120 Beschriftungen jeweils einmal gemessen. Die Kollisionskorrektur benötigt zusätzliche Positionierungen. Die Zahlen erlauben keine Aussage über die CPU-Zeit im WoW-Client.

## Noch im WoW-Client zu prüfen

Je Durchlauf Client, Build, UI-Skalierung, Controller, Bildrate und Abweichungen notieren. Für den Vergleich dieselbe Szene und dieselben Einstellungen verwenden. Ein vorhandenes Profil vor dem Test sichern. Für die Neuinstallation ein separates Testprofil verwenden.

1. Mit gespeicherten Einstellungen und mit Standardwerten starten. Nach `/reload` Farben, Positionen, Geräte und Laufrichtung vergleichen. Auf der Positionsseite die Standardwerte laden und prüfen, dass andere Seiten unverändert bleiben.
2. In allen vier Richtungen schnell A bis F und mehrere lange Kombinationen drücken. Eine Taste mindestens zwei Sekunden halten und weitere Tasten antippen. Hintergrund, Schrift, Bewegung und Ausblenden prüfen. Geräte und Text an dieselbe Mauszeiger-Ecke hängen. Alle Bildschirmränder bei kleiner und großer UI-Skalierung abfahren.
3. Chat und Menüs während der Eingabe öffnen. Chattext darf nicht im Overlay erscheinen. Menüs müssen vor dem Overlay liegen. Im Kampf auf blockierte Aktionen und Lua-Fehler achten.
4. Xbox- und PlayStation-Controller wechseln. A gefolgt von B und danach A und B mit Überschneidung drücken. Nur im zweiten Fall darf eine Kombination erscheinen. Kurze Tastendrücke mit den sichtbaren Reaktionen vergleichen und fehlende oder doppelte Eingaben zählen.
5. Bei 30, 60 und 144 FPS je 30 Sekunden im Leerlauf, mit Eingaben und mit beiden Ausgaben aus messen. Im verfügbaren Add-on-Profiler die CPU-Zeit von InputMonitor für 1.1.3 und 1.1.4 vergleichen. Die tatsächlich erreichte Bildrate und die Lesbarkeit protokollieren.

Die lokalen HatedWoW-Daten für Mainline, Classic, Vanilla und Forever enthalten `EnableGamePadButton`, das UI-Schema enthält `OnGamePadButtonDown` und `OnGamePadButtonUp`. Das belegt keine zuverlässige Zustellung im Spiel. Die Ereignisse in einem separaten Testframe mit den normalen Spielbindungen vergleichen und auf abgefangene Eingaben achten. Die Version 1.1.4 fragt den Controllerzustand bis zu 40-mal pro Sekunde und höchstens einmal pro Frame ab. Eine Taste, die zwischen zwei Abfragen gedrückt und wieder losgelassen wird, kann fehlen.

## Veröffentlichung vom 12. Dezember 2026

[Version 1.1.4](https://github.com/simonjacknine/inputmonitor/releases/tag/v1.1.4) basiert auf Commit [cacb37c](https://github.com/simonjacknine/inputmonitor/commit/cacb37c05d3ff46a7c1a41d235943c8d62430c20). Die 60 automatisierten Tests bestanden. Alle 54 Add-on-Tests liefen zusätzlich mit dem entpackten ZIP. Der [GitHub-Build](https://github.com/simonjacknine/inputmonitor/actions/runs/48948319313) und der [CurseForge-Upload](https://github.com/simonjacknine/inputmonitor/actions/runs/48948371370) waren erfolgreich.

Das lokale ZIP, der Download von GitHub und die von CurseForge ausgelieferte Datei 10240241 waren bytegleich. Die SHA-256-Prüfsumme lautet `411d8c79f09fcd5a1c247b00f54f20391f6ff0c33aa9e53e0c2a55d0a5b2a855`.
