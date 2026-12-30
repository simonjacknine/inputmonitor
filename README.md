# InputMonitor

[Download the latest release](https://github.com/simonjacknine/inputmonitor/releases/latest) · [CurseForge](https://www.curseforge.com/wow/addons/inputmonitor) · [Privacy](PRIVACY.md) · [Deutsche Anleitung](docs/README.de.md)

InputMonitor shows your keyboard, mouse and controller inputs in World of Warcraft. Highlight buttons on device diagrams, show scrolling captions, or use both together. For example, viewers can see `CTRL + G` as a single caption while both keys light up on the keyboard.

**WoW clients** · Retail, Classic Era, The Burning Crusade Classic, Mists of Pandaria Classic and Forever. See the [client version list](tools/client-versions.json) for exact builds.

## Install

Install **Input Monitor** through [CurseForge](https://www.curseforge.com/wow/addons/inputmonitor) or install it manually.

1. Open the [latest GitHub release](https://github.com/simonjacknine/inputmonitor/releases/latest) and download `InputMonitor-<version>.zip` under **Assets**. Skip the automatically generated source archives.
2. Extract the `InputMonitor` folder into your WoW client's `Interface/AddOns/` directory. Check that the file is at `Interface/AddOns/InputMonitor/InputMonitor.toc`.
3. Start WoW, enable **InputMonitor** in the AddOns list and enter the game. Type `/inputmonitor` outside combat to open the settings.

## Set up your display

- **Device overlay** highlights pressed keys and buttons. Choose a keyboard layout, hide the number pad, select a mouse skin or switch between Xbox and PlayStation graphics.
- **Scrolling Combat Text** shows individual inputs or combinations. Adjust the scroll direction, fade duration, text color and background.
- **Position** lets you place each display separately or anchor several to the same corner of the pointer. Captions can also follow your character or target.

**Try a captions-only setup.** Leave **Keyboard** enabled under **Input sources**, turn off **Device overlay** and enable **Scrolling Combat Text**. With **Show combinations** enabled, close the settings, hold Ctrl and tap G. The combination appears when you release G. Use `/inputmonitor place text` to move it.

## Filter inputs and name shortcuts

Open **Input filters** with `/inputmonitor filters`. These settings affect scrolling text and fixed history. The device graphics still highlight every enabled input. The default **All inputs** mode preserves your existing combination setting.

1. For **Keyboard**, choose **Hide selection**. The initial selection is `W A S D`.
2. Leave **Show combinations** enabled. Under **Manage names**, enter `CTRL+Q` and `Interrupt`. Choose **Key and name**.
3. In **Live preview → Text**, select **Run + Ctrl+Q**. In the game, hold W and press Ctrl+Q. W stays lit. Releasing either Ctrl or Q shows `CTRL + Q · Interrupt` once. Releasing W adds no text.

Use **Edit selection** to enter space-separated inputs. Choose **Only selection** to keep just those inputs or **Device only** to omit a whole device from the text. Include modifiers in the selection when you want them in shortcuts.

| Device | Initial selection | Other examples |
| --- | --- | --- |
| Keyboard | `W A S D` | `CTRL SHIFT ALT SPACE Q E` |
| Mouse | `M1 M2` (left and right click) | `M3 M4 M5 WHEELUP WHEELDOWN` |
| Gamepad | `STICKS` (all stick directions) | `PAD1 PAD2 LSTICKUP RSTICKRIGHT` |

**Combinations only** hides individual presses. **Modifiers + current key** pairs each new key with held modifiers. For example, hold Ctrl and tap Q then E to show two shortcuts. Both modes enable **Show combinations**. Turning that option off returns to **All inputs** and shows presses individually.

**Manage names** accepts a single key or a combination such as `SHIFT+M4`. Use the arrows to edit or delete a name and **New** to add another. Names can contain up to 40 characters. **Name** falls back to the key for unnamed inputs. Repeats of different inputs stay separate even if their names match. Changing filters or names clears the current captions and history.

## Customize your display

Open **Live preview** from settings or type `/inputmonitor preview`. Drag the window beside the settings and switch between devices and sample captions. Preview inputs stay out of your history. Press Escape to close the window.

- **Device overlay** lets you scale each device from 50 to 200% and set separate highlights. Active labels automatically switch between black and white for contrast. Choose Full/TKL, 75%, 65%, 60%, WASD or Custom. Under **Choose keys**, enter a list such as `Q W E R SPACE LCTRL` in display order. Keys outside the diagram still appear in captions. Adjust keyboard label size, borders and rounded corners independently.
- **Mouse** lets you show 3, 5, 8, 12 or 17 buttons, including wheel click. Both scroll directions stay visible. Turn off **Show extra rows** to keep only the buttons on the mouse body. In the button diagram this leaves the three main buttons. Use **Input filters** to choose which buttons appear in captions and history independently of the diagram.
- **Stick and trigger travel** displays moving dots and trigger bars when the client supplies mapped axes. Digital highlights remain available.
- **Position** supports a grid, snapping and numeric coordinates. X and Y locate the center in UI units from the bottom left of the screen. Select **Group** for each member and position any member to move the group. Ungrouping restores the individual anchor. **Reset position** removes only that member from the group.
- **Scrolling Combat Text** supports font, size, outline, speed and 1 to 9 lanes. Disable the global text color to use separate device colors. Merge repeats within 0.65 seconds into captions such as `W × 4`. With combinations enabled, modifiers also work with wheel input detected through camera zoom.
- **Fixed history** shows 1 to 16 rows with optional timestamps. Switching modes or hiding the display clears the list. Keyboard entries disappear when an edit box gains focus. History is never saved.
- In the **1.6.0 development build**, enable **Horizontal key bar** with **Fixed history**. **History rows** sets the size, limited to 3–6 distinct inputs. The newest input appears on the left. Repeats move to the front without a count or timestamp. Focusing a text field clears the entire bar and stops new entries until focus ends, regardless of the visibility rule.

## Profiles, visibility and diagnostics

Open `/inputmonitor profiles`. Your existing settings become **Default**. Choose **New profile** for a fresh setup or **Copy active profile** to keep your current positions, filters and shortcut names. Each template creates a separate profile. Choose Streaming, Gaming, Debugging, Compact PvP or Compact raid and enter a unique name.

**Active profile** switches the selection at the most specific level in use. The current specialization takes priority over the character, followed by the account. Choose **Inherit** to remove an override. Clients without specialization IDs can use their active talent group if available. Changes during combat take effect once combat ends. Switching profiles clears pending inputs and captions.

Under `/inputmonitor visibility`, choose **During activity** to show a diagram while you use that device, or **Last used device** to switch between diagrams. Set the delay after release from 1 to 60 seconds. A controller can also appear whenever it is connected. These choices only affect diagrams. Combat, instance, battleground, chat, AFK and idle rules apply to both displays. All selected conditions must match. Set idle time to zero to disable the timeout. The first input after a pause wakes the displays.

With InputMonitor enabled, open `/inputmonitor debug` outside combat to inspect the last 10 seconds of input, up to 256 events. The window shows enabled sources, detected controllers, axis values, presses, releases, hold times, overlaps and reasons why a caption was filtered. Freeze the timeline to page through it. Text focus clears the timeline and pauses recording. Closing the window, switching profiles or entering combat clears the data. The timeline stays in memory and excludes preview samples. The Debugging template requires you to open the window to start recording.

While the timeline is live, InputMonitor checks the controller once per frame. Enable **Check gamepad every frame** in the device settings to keep that behavior outside diagnostics. It can catch shorter presses above 40 FPS at the cost of more CPU time. A press that starts and ends between frames can still be missed.

## Privacy and profile sharing in the 1.6.0 development build

**Upgrading an existing profile?** Open `/inputmonitor visibility` and choose **Chat or text field → Privacy mode** before streaming. Your saved rule is preserved. Fresh profiles and new streaming templates use privacy mode by default. It hides the input displays, preview, diagnostics, statistics, training and the recording indicator when WoW reports text focus. Check your stream before typing. The game itself and the field you are editing can still be visible.

- Use `/inputmonitor privacy` to remove a profile and its assignments. **Detach profile** clears its character and specialization assignments and keeps the profile. **Clear all assignments** applies to all profiles. **Erase all local data** also resets Default, deletes every saved session and disables the display after confirmation. Use `/inputmonitor show` to turn it on again. Backups are separate. See the [privacy notice](PRIVACY.md) for storage and deletion details.
- Use `/inputmonitor export` to copy a code starting with `IM1;`. It includes selected appearance options such as sizes, colors, effects and fonts. Profile names, assignments, key lists, filters, shortcut names, positions, identifiers and input data are excluded.
- Use `/inputmonitor import` to paste the code and click **Review**. Check the highlighted changes first. Other keys and buttons may light up, captions may last longer and history can show timestamps. **Create profile** asks you to confirm these changes before you name and activate the profile. Editing the code requires a fresh review.
- Imports keep your input sources, filters and display settings for options missing from the code. Text fields use privacy mode. In **Name** mode you can confirm copying local labels to keep named shortcuts masked. Unnamed shortcuts still show their keys. The code itself never includes those labels.
- Use `/inputmonitor hide` or turn off **Enable InputMonitor** to pause all profiles, including after a specialization switch, combat or a UI reload. Use `/inputmonitor show` or enable InputMonitor again to restore the display. Start statistics separately.
- Check older profiles after updating. InputMonitor removes invalid character assignments and unsupported values. If an existing custom key list has no usable keys, the affected diagram or caption output is disabled. Choose a new list before enabling it again.
- The button at the top pauses an active statistics session even when the statistics window is closed. Training shows a reminder when exercises count toward a session. Switching profiles clears the heatmap and individual shortcut counts. Use **Resume totals** to carry over unsaved totals or **New session** to discard them after confirmation.
- If an older archive contains more than 20 valid saves, Statistics shows the 20 most recent. **Clean up** deletes the older entries after confirmation. New saves require fewer than 20 entries.

## Session statistics and training

Open `/inputmonitor stats` outside combat and click **Start**. Counting is off by default. You can close the window and keep counting during play. Use **Pause** or `/inputmonitor stats stop` to pause, including during combat. Hiding InputMonitor or switching profiles also pauses the session.

- **Heatmap** colors the keys on your keyboard diagram from blue to red relative to the most frequently pressed key. Normal highlights take priority while you press a key.
- Each device row shows presses or clicks, the average per minute, mean hold time in milliseconds and measured time. The clock runs while that source is enabled, including idle time. Gamepad time requires an active connected device. The mouse wheel and analog stick directions do not count as clicks or button presses.
- The three most frequent combinations appear below the comparison. A simultaneous combination counts once on the first release. Caption filters and automatic display rules do not change the counts.
- **Save & stop** stores a local summary. **Reset session** clears the current counters and heatmap so you can start a separate session. A shows the current session and B the latest save. With two or more saves, use the arrows to compare older sessions. **Delete B** removes the selected save. **Delete all statistics** clears both the live session and all saves after confirmation.

**Privacy** · Focusing a text field pauses measurement and cancels pending holds. Preview samples are excluded. Only an explicit save writes data to disk, up to 20 summaries shared across profiles. These contain the save date and time to the minute, device totals, measured time, combined hold time, completed holds and the number of combinations. Key frequencies and shortcut names stay in memory for the current session. Reloading the UI discards unsaved data.

Open `/inputmonitor train` to practice without starting a statistics session. Try **Ctrl+Q**, use the arrows for other exercises or choose **Custom shortcut** to enter a combination such as `SHIFT+M4`. The trainer shows missing or unexpected keys and early releases. Release all keys between attempts. Normal game bindings remain active. Combat closes the trainer. Practice scores are temporary.

## Patch notes in Addon Gazette

On WoW Forever, install [Addon Gazette](https://github.com/simonjacknine/addongazette) alongside InputMonitor to browse patch notes in the game. Open `/gazette` and select the star next to **InputMonitor** to subscribe to Daily News.

Gazette 1.0.0 supports filtering by change type and keeps your read status when you switch between English, German, French and Spanish. Run `/gazette check InputMonitor` to check the import. The integration shares only bundled release notes and catalog details. InputMonitor works on its own without Gazette.

## Chat commands

| Command | Action |
| --- | --- |
| `/inputmonitor` or `/inputmonitor options` | Open settings outside combat. |
| `/inputmonitor place keyboard` | Pick a fixed position outside combat. Replace `keyboard` with `mouse`, `controller` or `text` for another display. Left-click to save. Right-click or press Escape to cancel. Entering combat cancels placement. |
| `/inputmonitor filters` | Open input filters and custom names. |
| `/inputmonitor profiles` | Manage profiles, templates and assignments. |
| `/inputmonitor privacy` | Manage or erase local data (1.6.0). |
| `/inputmonitor export` | Preview and copy appearance settings (1.6.0). |
| `/inputmonitor import` | Review a code and create a new profile (1.6.0). |
| `/inputmonitor visibility` | Set automatic display rules. |
| `/inputmonitor debug` | Toggle the temporary diagnostic timeline. |
| `/inputmonitor stats` | Open or close session statistics, comparison and the keyboard heatmap. |
| `/inputmonitor stats stop` | Pause counting even during combat. |
| `/inputmonitor train` | Open or close shortcut training. |
| `/inputmonitor preview text` | Toggle a preview for `keyboard`, `mouse`, `controller` or `text`. |
| `/inputmonitor keys W A S D SPACE` | Select and show a custom set of keys. |
| `/inputmonitor pos mouse 400 300` | Center the mouse or its group at X 400 and Y 300. |
| `/inputmonitor reset mouse` | Reset only the mouse position. Also accepts `keyboard`, `controller` and `text`. |
| `/inputmonitor lock` | Cancel placement and keep the previous position. |
| `/inputmonitor show` or `/inputmonitor hide` | Resume the display or pause it across all profiles in 1.6.0. |
| `/inputmonitor alpha 30` | Set background transparency for devices and captions. The range is 0 (opaque) to 100 (fully transparent). |
| `/inputmonitor cursor bottomright` | Anchor the keyboard to the pointer, or the captions in text-only mode. Choose `bottomright`, `bottomleft`, `topright`, `topleft` or `fixed`. |
| `/inputmonitor reset` | Reset names, filters, displays and positions in the active profile. In 1.6.0 a manual pause stays active. |

## Troubleshooting

- **A device is missing.** Check both **Input sources** and **Visible diagrams**. Disabling a source also removes its captions. Hiding just the diagram keeps captions available.
- **Keyboard captions stop while typing.** InputMonitor pauses keyboard tracking while a text field such as chat has focus.
- **Wheel scrolling is missing.** In the game world, InputMonitor detects wheel movement through camera zoom. If you bind the wheel to another action, scrolling may not appear. InputMonitor leaves your bindings unchanged.
- **A quick controller tap is missing.** InputMonitor checks the controller up to 40 times per second, at most once per frame. A tap that starts and ends between checks can be missed.

[Report an issue](https://github.com/simonjacknine/inputmonitor/issues/new) with your WoW client and build, add-on version, input device and steps to reproduce the problem.

## Project

[Changelog](CHANGELOG.md) · [Roadmap (German)](Roadmap.md) · [Release guide](docs/releasing.md) · [GNU GPL v3](LICENSE)
