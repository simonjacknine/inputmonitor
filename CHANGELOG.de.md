# InputMonitor – Änderungen

## [1.5.0] - 2026-12-22

### Added

- Öffne /inputmonitor stats und klicke auf Starten. Für jedes Gerät siehst du die Anzahl der Eingaben, Eingaben pro Minute, die mittlere Haltedauer und die Messzeit.
- Aktiviere die Heatmap auf der Tastatur, um deine meistgenutzten Tasten zu sehen. Das Statistikfenster zeigt auch deine drei häufigsten Kombinationen.
- Speichere bis zu 20 Zusammenfassungen lokal, vergleiche zwei Sitzungen nebeneinander und lösche einzelne Einträge oder alle Statistiken.
- Übe mit /inputmonitor train vorgegebene oder eigene Tastenkombinationen. Der Trainer zeigt fehlende und falsche Tasten sowie zu frühes Loslassen an.

### Important

- Die Statistik ist standardmäßig aus. Nach dem Schließen des Fensters läuft die Messung weiter. Bei Texteingabe pausiert sie. Mit /inputmonitor stats stop kannst du sie auch im Kampf pausieren.
- Nur ausdrücklich gespeicherte Zusammenfassungen bleiben erhalten. Tastenhäufigkeiten und Kürzel bleiben im Arbeitsspeicher der aktuellen Sitzung.
- Deine Tastenbelegung im Spiel bleibt beim Üben aktiv. Bei Kampfbeginn schließt sich der Trainer.

## [1.4.0] - 2026-12-18

### Added

- Erstelle oder kopiere mit /inputmonitor profiles Profile und ordne sie Charakteren und Spezialisierungen zu. Deine bisherigen Einstellungen findest du im Profil Default.
- Nutze eine Vorlage für Streaming, Gaming, Debugging, PvP oder Raids. Automatische Profilwechsel erfolgen nach Kampfende.
- Zeige mit /inputmonitor visibility aktive Geräte, das zuletzt genutzte Gerät oder einen verbundenen Controller an. Nach einer Pause weckt die erste Eingabe die Anzeige.
- Lege Regeln für Kampf, Instanzen, Schlachtfelder, Texteingabe, AFK und Inaktivität fest.
- Öffne mit /inputmonitor debug die letzten 10 Sekunden deiner Eingaben. Friere die Zeitleiste ein, um Haltedauer, Überschneidungen, Filtergründe und Controller-Achsen zu prüfen.
- Frage den Controller optional pro Bild ab, um kürzere Tastendrücke zu erfassen. Über 40 FPS benötigt das mehr CPU-Zeit.

### Important

- Die Diagnose läuft nur bei geöffnetem Fenster. Bei Textfokus wird die Zeitleiste gelöscht und die Aufzeichnung pausiert. Das Schließen des Fensters löscht alle Diagnosedaten. Die Zeitleiste wird nie gespeichert.

## [1.3.0] - 2026-12-16

### Added

- Filtere Laufschrift und Verlauf pro Gerät. Bewegungstasten, Kameraklicks und Stickrichtungen kannst du nur auf der Gerätegrafik anzeigen.
- Wähle alle Eingaben, nur Kombinationen oder gehaltene Modifikatoren mit der aktuellen Taste. Deine bisherigen Einstellungen bleiben der Standard.
- Gib Tasten und Kombinationen eigene Namen. Zeige die Taste, den Namen oder beides an. Verschiedene Eingaben mit gleichem Namen zählen getrennt.
- Probiere in der Vorschau ein Kürzel beim Laufen, Umschalt mit Maustaste 4 oder Q gefolgt von E aus. Die Beispiele verändern deinen Verlauf nicht.

### Changed

- Du findest „Tastenkombinationen anzeigen“ jetzt unter „Eingabefilter“. Mit /inputmonitor filters öffnest du die Seite direkt.

## [1.2.1] - 2026-12-15

### Added

- Wähle 3, 5, 8, 12 oder 17 Maustasten und blende Zusatzreihen unter der Maus aus. Die Live-Vorschau folgt deiner Auswahl. Ausgeblendete Tasten erscheinen weiterhin in Laufschrift und Verlauf.
- InputMonitor hat jetzt ein eigenes WoW-Symbol in der Add-on-Liste.

### Changed

- Der Tooltip zur Mauseingabe erklärt, wann InputMonitor das Mausrad über den Kamerazoom erkennt.

## [1.2.0] - 2026-12-14

### Added

- Probiere mit /inputmonitor preview Layouts, Effekte und Laufschrift aus. Die Beispiele erscheinen nicht in deinem Eingabeverlauf.
- Wähle eine Tastaturansicht mit 75 %, 65 %, 60 % oder WASD. Mit /inputmonitor keys W A S D SPACE stellst du deine eigene Auswahl zusammen.
- Stelle für jedes Gerät die Größe von 50 bis 200 % und die Hervorhebungsfarbe ein. Passe Beschriftung, Rahmen und abgerundete Ecken der Tasten an.
- Gruppiere Anzeigen, lass sie am Raster einrasten oder gib genaue Koordinaten ein. Nach dem Aufheben der Gruppierung gelten wieder die Einzelpositionen.
- Zeige Stickbewegungen und den Druck auf die Trigger an, wenn der Spielclient Achsenwerte liefert.
- Wechsle zu einem temporären Verlauf mit bis zu 16 Zeilen und optionaler Uhrzeit. Wiederholungen lassen sich zu einem Eintrag wie W × 4 bündeln.

### Changed

- Wähle Schriftart, Kontur, Geschwindigkeit, Gerätefarben und Anzahl der Textbahnen. Beim Kamerazoom erkannte Mausradeingaben zeigen auch gedrückte Modifikatortasten.

### Fixed

- Beim Öffnen des Chats werden ausstehende Tastenkombinationen verworfen. Ein getrennter Controller löst keine Wiederholungen oder Kombinationen mehr aus.
- Beim Layoutwechsel aktualisieren sich die Beschriftungen gehaltener Tasten. Kampfbeginn bricht die Platzierung ab. Ein Zurücksetzen blendet das Addon wieder ein.

## [1.1.5] - 2026-12-12

### Added

- Lies die InputMonitor-Updates auf WoW Forever mit /gazette. Wähle den Stern neben InputMonitor, um die Daily News zu abonnieren.
- Filtere in Gazette 1.0.0 nach Änderungstyp. Beim Wechsel zwischen Deutsch, Englisch, Französisch und Spanisch bleibt dein Lesestatus erhalten.

## [1.1.4] - 2026-12-12

### Changed

- Fünf Textbahnen trennen schnelle Eingaben und lange Kombinationen in allen vier Laufrichtungen.

### Fixed

- Anzeigen an derselben Mauszeiger-Ecke gruppieren sich. Beim Zurücksetzen gelten wieder die Standardpositionen.
- Der Wechsel zwischen Controller-Tasten erzeugt keine falschen Kombinationen mehr. Xbox- und PlayStation-Tasten überlappen sich nicht mehr.

### Changed

- Sind Geräteansicht und Laufschrift ausgeschaltet, pausiert die Eingabeerfassung.

## [1.1.3] - 2026-12-11

### Fixed

- Im Kampf bleiben die Einstellungen geschlossen. Die Laufschrift bleibt hinter den Optionen und dem Esc-Menü.
- Die Layouts für ABNT2, Griechisch und Hindi InScript sind korrigiert. Fehlende Mausradtexte erscheinen wieder.

### Changed

- Deaktivierte Geräte erfassen keine Eingaben mehr. Unvollständige Controller-Daten werden abgefangen.

## [1.1.2] - 2026-12-09

### Changed

- Das Release-ZIP enthält den Ordner InputMonitor zum direkten Entpacken nach Interface/AddOns.

## [1.1.1] - 2026-12-09

### Added

- InputMonitor unterstützt jetzt Mists of Pandaria Classic 5.5.4.

### Fixed

- Kleine Stickbewegungen an der Totzone erzeugen keine doppelten Texte mehr.

### Changed

- Sichtbare Anzeigen fragen die Mausposition gemeinsam ab. Ausgeblendete Anzeigen überspringen die Positionsberechnung.
