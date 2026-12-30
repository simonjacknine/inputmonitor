# InputMonitor privacy notice

[Deutsch](docs/DATENSCHUTZ.md) · [Player guide](README.md) · [Report an issue](https://github.com/simonjacknine/inputmonitor/issues)

**Scope** · This notice covers the InputMonitor addon. It describes the 1.6.0 source tree. Commands and protections introduced in 1.6.0 are marked below for users of 1.5.0.

InputMonitor processes input locally in World of Warcraft to show your controls, help you practice and calculate optional statistics. It does not read chat messages, send inputs to other players or the developer, or include analytics or advertising. It does not monitor other applications.

## What appears on screen

- Enabled sources supply keyboard events, mouse presses, some camera wheel actions, controller buttons and axes. The addon can use cursor and nameplate positions to place its displays. Visibility rules check text focus, combat, instance, battleground, AFK and activity state.
- Diagrams, captions and the optional history of up to 16 lines can reveal controls, custom labels and times to anyone who can see your screen or recording. Caption filters affect text only.
- **From 1.6.0**, the optional horizontal key bar shows the last 3–6 distinct inputs in memory. All entries disappear at text focus and the bar stays empty until you leave the field, even with other visibility rules.
- **From 1.6.0**, choose **Chat or text field → Privacy mode** under `/inputmonitor visibility`. It hides input displays, preview, statistics, the recording indicator, diagnostics and training while WoW reports text focus. Fresh profiles and new streaming templates use it by default. Existing profiles keep their selected rule. Check each profile you stream with. The field you are editing and the game's own UI may still be visible.
- **In 1.5.0** choose **Hide during** for text fields and close statistics and training before streaming. A profile change can undo `/inputmonitor hide`. Check the display again after changing specialization or leaving combat.
- **From 1.6.0**, `/inputmonitor hide` or disabling InputMonitor pauses displays and counting across profiles. WoW saves the pause with your account settings. It survives resets and profile changes. Use `/inputmonitor show` or explicitly enable InputMonitor to resume the display. Counting stays paused. Automatic visibility rules alone do not stop counting outside text entry.

## What stays in memory

- Diagnostics start only when you open `/inputmonitor debug`. They can show the controller name, device ID, axes and up to 256 input events over ten seconds. Freezing keeps that view until you resume or clear it. Text focus, closing diagnostics, switching profiles or entering combat clears the timeline.
- Statistics are off by default. Start them in `/inputmonitor stats`. Closing the window keeps the session running, including during combat and training. Pause with `/inputmonitor stats stop` or, from 1.6.0, click the status button at the top of the screen. Text focus pauses measurement for all devices. The simulation in the preview is excluded.
- Key frequencies and shortcut names from the session are temporary. Training scores are discarded on close. **From 1.6.0** switching profiles removes per-key details, clears the heatmap and pauses counting. You can explicitly carry over unsaved totals or start fresh. Reloading the UI discards unsaved totals and live input details.

## What WoW saves

WoW writes account-wide SavedVariables locally on logout or UI reload. They are shared across your characters and profiles within the same installation. Settings have no expiry date.

| Variable | Contents |
| --- | --- |
| `InputMonitorDB` | Display settings, positions, custom key lists, filters, shortcut labels and profile names. Assigning a profile to a character or specialization saves that character's GUID and, where applicable, a specialization or talent group identifier. |
| `InputMonitorSessions` | Up to 20 summaries you explicitly save. Each contains the save date and time to the minute, a combination count and per-device counts, completed presses, combined hold time and measured duration. No individual key names or order of presses are stored in the summaries. |
| `NextHelperDB` | Legacy settings used only when migrating an older installation. The old variable is cleared. |

New saves stop when the archive is full. From 1.6.0, the statistics panel shows the 20 most recent valid saves and the number of older entries. **Clean up** removes those older entries after confirmation. Deleting a single entry brings the next older one into view.

## Control and deletion

- In `/inputmonitor stats`, use **Reset session** for live counts and heatmap, **Delete B** for one saved summary or **Delete all statistics** for both current and archived statistics.
- In `/inputmonitor profiles`, choose **Inherit** to remove the current character or specialization assignment. `/inputmonitor reset` restores active profile settings. It leaves the archive and other profiles intact.
- **From 1.6.0**, `/inputmonitor privacy` lets you delete a selected profile and its assignments, clear assignments for one or all profiles, or erase all local addon data after confirmation. Erasing everything recreates a disabled Default profile. Use `/inputmonitor show` to re-enable it.
- After a change, reload the UI or log out normally to write it to disk. Other addons in the same UI and anyone with access to local files may be able to read these values. Backups and copies are separate. To remove files manually, exit WoW first and remove only the relevant `InputMonitor.lua` and `InputMonitor.lua.bak` under `WTF/Account/<account>/SavedVariables/` for each installation. This also removes the settings for all profiles.

## Sharing

**From 1.6.0**, `/inputmonitor export` prepares a versioned code with selected appearance options. Sharing requires copying it yourself. Names, custom key lists, shortcuts, filters, screen coordinates, assignments, identifiers, statistics and input history are excluded. Review imported values before creating a new profile.

An import keeps your local filters and enables privacy mode for text fields. Review the warnings before confirming extra visible controls, longer history or timestamps. In **Name** mode, confirming the import copies existing labels locally to keep those shortcuts masked. Keys without a name stay visible. Changing or deleting a label in one profile leaves the copy in the other profile intact.

Optional Addon Gazette integration gives the installed Gazette addon bundled release notes and catalog metadata. GitHub and CurseForge distribute the addon separately. Their websites, the game client and other addons have their own data practices. For support, provide minimal reproduction steps and redact screenshots. Do not post SavedVariables, personal identifiers or account information in public issues.
