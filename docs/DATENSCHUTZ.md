# Datenschutzerklärung für InputMonitor

[English](../PRIVACY.md) · [Anleitung](README.de.md) · [Fehler melden](https://github.com/simonjacknine/inputmonitor/issues)

**Geltungsbereich** · Diese Hinweise betreffen das Addon InputMonitor im Entwicklungsstand 1.6.0. Neue Funktionen sind für Nutzer der Version 1.5.0 gekennzeichnet.

InputMonitor verarbeitet Eingaben lokal in World of Warcraft für die Anzeige, das Training und die optionale Statistik. Das Addon liest keine Chatnachrichten und sendet keine Eingaben an den Entwickler oder andere Spieler. Es enthält keine Telemetrie oder Werbung und überwacht keine anderen Anwendungen.

## Was auf dem Bildschirm sichtbar ist

- Aktivierte Quellen liefern Tastendrücke, Mausklicks, bestimmte Mausradaktionen beim Kamerazoom sowie Controllertasten und Achsenwerte. Das Addon kann Cursor und Namensplaketten zur Platzierung nutzen. Sichtbarkeitsregeln berücksichtigen Textfokus, Kampf, Instanz, Schlachtfeld, AFK und Aktivität.
- Gerätegrafiken, Laufschrift und der optionale Verlauf mit bis zu 16 Zeilen können im Stream Eingaben, eigene Beschriftungen und Uhrzeiten zeigen. Eingabefilter gelten nur für Text und Verlauf.
- **Ab 1.6.0** zeigt die optionale horizontale Tastenleiste die letzten 3 bis 6 unterschiedlichen Eingaben aus dem Arbeitsspeicher. Bei Textfokus leert sie sich für alle Geräte und bleibt bis zum Verlassen des Felds leer. Das gilt bei jeder Sichtbarkeitsregel.
- **Ab 1.6.0** verbirgt die Einstellung **Chat oder Textfeld → Privatsphärenmodus** unter `/inputmonitor visibility` bei erkanntem Textfokus die Eingabeanzeigen, Vorschau, Statistik, Messanzeige, Diagnose und das Training. Neue Standardprofile und neue Streaming-Vorlagen verwenden diesen Modus. Bestehende Profile behalten ihre Auswahl. Prüfe vor einem Stream alle verwendeten Profile. Das gerade bearbeitete Eingabefeld und die WoW-Oberfläche können sichtbar bleiben.
- **In 1.5.0** wähle für Textfelder **Währenddessen ausblenden** und schließe vor dem Stream Statistik und Training. Ein Profilwechsel kann `/inputmonitor hide` aufheben. Prüfe die Anzeige nach einem Spezialisierungswechsel und nach Kampfende erneut.
- **Ab 1.6.0** pausieren `/inputmonitor hide` und das Deaktivieren des Addons in den InputMonitor-Einstellungen die Anzeige und die Messung für alle Profile. WoW speichert die Pause mit den Accounteinstellungen. Sie bleibt beim Zurücksetzen und beim Profilwechsel bestehen. Mit `/inputmonitor show` oder durch bewusstes Aktivieren in den Einstellungen schaltest du die Anzeige wieder ein. Die Messung bleibt pausiert. Bei automatischer Ausblendung außerhalb der Texteingabe kann sie weiterlaufen.

## Was im Arbeitsspeicher bleibt

- Die Diagnose beginnt erst beim Öffnen von `/inputmonitor debug`. Sie zeigt Controllername, Geräte-ID, Achsen und maximal 256 Ereignisse aus zehn Sekunden. Beim Einfrieren bleibt der Ausschnitt länger erhalten. Textfokus, Schließen, Profilwechsel oder Kampfbeginn löschen die Zeitleiste.
- Die Statistik ist standardmäßig aus. Du startest sie unter `/inputmonitor stats`. Sie läuft nach dem Schließen des Fensters weiter, auch im Kampf und beim Training. Mit `/inputmonitor stats stop` oder **ab 1.6.0** über den Knopf oben am Bildschirm kannst du sie pausieren. Bei Textfokus pausiert die Messung für alle Geräte. Die simulierten Eingaben der Vorschau zählen nicht mit.
- Tastenhäufigkeiten und Kürzel aus der Sitzung bleiben vorübergehend im Speicher. Beim Schließen des Trainers werden Treffer und Fehler verworfen. **Ab 1.6.0** löscht ein Profilwechsel die Tastendetails und die Heatmap und pausiert die Messung. Du kannst ungespeicherte Summen ausdrücklich übernehmen oder neu beginnen. Ein Neuladen der Oberfläche verwirft ungespeicherte Summen und laufende Eingaben.

## Was WoW speichert

WoW schreibt die folgenden Daten beim Ausloggen oder Neuladen der Oberfläche lokal in die SavedVariables des Accounts. Sie gelten für die Charaktere und Profile derselben Installation. Einstellungen haben keine automatische Löschfrist.

| Variable | Inhalt |
| --- | --- |
| `InputMonitorDB` | Anzeigeoptionen, Positionen, eigene Tastenlisten, Filter, Beschriftungen und Profilnamen. Eine Zuordnung speichert die Charakterkennung (GUID) und gegebenenfalls die Kennung von Spezialisierung oder Talentgruppe. |
| `InputMonitorSessions` | Bis zu 20 ausdrücklich gespeicherte Zusammenfassungen. Jede enthält den Speicherzeitpunkt auf die Minute, die Zahl der Kombinationen sowie je Gerät die Anzahl der Eingaben und abgeschlossenen Tastendrücke, die Summe der Haltezeiten und die Messzeit. Einzelne Tastennamen und ihre Reihenfolge fehlen in den Zusammenfassungen. |
| `NextHelperDB` | Altdaten für die Migration einer früheren Installation. Das Addon leert diese Variable nach der Übernahme. |

Bei vollem Archiv sind weitere Speicherungen gesperrt. Ab 1.6.0 zeigt die Statistik die 20 neuesten gültigen Einträge und die Anzahl älterer Einträge an. **Bereinigen** entfernt die älteren Einträge nach Bestätigung. Beim Löschen eines einzelnen Eintrags rückt der nächste ältere nach.

## Steuern und löschen

- In `/inputmonitor stats` löscht **Zurücksetzen** die laufende Sitzung und die Heatmap. **B löschen** entfernt einen gespeicherten Eintrag. **Alle Statistiken löschen** leert das Archiv und die aktuelle Messung.
- Unter `/inputmonitor profiles` löst **Übernehmen** die aktuelle Charakter- oder Spezialisierungszuordnung. `/inputmonitor reset` setzt Einstellungen des aktiven Profils zurück. Archiv und andere Profile bleiben erhalten.
- **Ab 1.6.0** kannst du mit `/inputmonitor privacy` ein Profil samt Zuordnungen entfernen, Zuordnungen für ein Profil oder alle Profile lösen oder nach Bestätigung sämtliche lokalen Addon-Daten löschen. Die vollständige Löschung erstellt ein deaktiviertes Standardprofil. Mit `/inputmonitor show` aktivierst du das Addon wieder.
- Speichere Änderungen durch `/reload` oder reguläres Ausloggen. Andere Addons im selben UI-Kontext sowie Personen mit Dateizugriff können die Daten unter Umständen lesen. Backups und Kopien bleiben separat erhalten. Für die manuelle Entfernung bei beendetem Spiel gehören dazu je Installation die Dateien `InputMonitor.lua` und gegebenenfalls `InputMonitor.lua.bak` unter `WTF/Account/<Konto>/SavedVariables/`. Das Entfernen dieser Dateien löscht auch alle Profileinstellungen.

## Weitergabe

**Ab 1.6.0** erzeugt `/inputmonitor export` einen versionierten Code mit ausgewählten Darstellungsoptionen. Du entscheidest selbst, ob du ihn kopierst und weitergibst. Namen, eigene Tastenlisten, Kürzel, Filter, Bildschirmkoordinaten, Zuordnungen, Kennungen, Statistiken und Eingabeverläufe sind ausgeschlossen. Prüfe beim Import die Vorschau, bevor du ein neues Profil erstellst.

Beim Import bleiben deine lokalen Filter erhalten. Für Textfelder gilt der Privatsphärenmodus. Prüfe die Hinweise, bevor du weitere sichtbare Tasten, längere Verläufe oder Zeitangaben bestätigst. Im Modus **Name** übernimmt das neue Profil nach Bestätigung eine lokale Kopie deiner Beschriftungen. Dadurch bleiben die zugehörigen Kürzel verdeckt. Unbenannte Eingaben zeigen weiterhin die Taste. Wenn du eine Beschriftung in einem Profil änderst oder löschst, bleibt die Kopie im anderen Profil erhalten.

Die optionale Integration für Addon Gazette übergibt dem installierten Gazette-Addon mitgelieferte Versionshinweise und Katalogdaten. GitHub und CurseForge verteilen die Addon-Dateien separat. Für deren Websites, den Spielclient und andere Addons gelten die jeweiligen eigenen Datenschutzbestimmungen. Beschränke öffentliche Fehlermeldungen auf notwendige Schritte und anonymisierte Screenshots. Veröffentliche keine SavedVariables, persönlichen Kennungen oder Accountdaten.
