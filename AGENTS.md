# Input Monitor

- Zu Beginn jeder Arbeitssitzung [Roadmap.md](Roadmap.md) lesen und das aktive Versionsziel mit dem aktuellen Stand im Repo abgleichen.
- Vor dem Abschluss die betroffenen Punkte und das Datum aktualisieren. Umsetzung, automatische Tests, Spieltests und Veröffentlichung getrennt dokumentieren. Offene Arbeiten in der Roadmap behalten.
- Bei Versionsänderungen [docs/releasing.md](docs/releasing.md) für Changelogs, Gazette und Paketprüfung verwenden.
- Vor jedem Release den [Addon Gazette Patch Notes Editor](https://github.com/simonjacknine/addongazette/blob/main/docs/PATCH_NOTES_EDITOR.md) **anwenden**, bevor Patchnotes generiert, das Paket gebaut, ein Tag gesetzt oder der Release veröffentlicht wird. Den finalen Stand mit der zuletzt veröffentlichten Version vergleichen. Nur bestätigte, spielersichtbare Änderungen aufnehmen, Dopplungen zusammenführen und nötige Spieleraktionen zuerst nennen. Unklare Angaben zurückstellen; bei rein internen Änderungen keine spielersichtbare Änderung erfinden. Englisch, Deutsch, Französisch und Spanisch in den vorhandenen Changelogs inhaltlich abgleichen. Gazette- und CurseForge-Vorschau prüfen (ggf. als Text); veröffentlichte Einträge und Release-IDs unverändert lassen.
- Dateien von Next! niemals ändern.

## JackNine development workflow

Apply the versioned [JackNine Development Standard](docs/DEVELOPMENT_WORKFLOW.md) on every task, including when Superpowers is unavailable. Follow existing project-specific checks and release instructions. Use GitHub Flow with scoped branches and pull requests. AI may merge only after authenticated Codex Code Review of the exact current PR head has completed without unresolved blocking findings, all required checks have passed, and no required in-game/manual test or other human approval is outstanding. Recheck after changes; never bypass protections. Do not publish, tag or upload a release without explicit maintainer authorization. Keep private captures, credentials and unrelated local data out of Git and release artifacts.
