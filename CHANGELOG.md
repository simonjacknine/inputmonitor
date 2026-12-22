# InputMonitor changelog

## [1.5.0] - 2026-12-22

### Added

- Open /inputmonitor stats and click Start to see input counts, inputs per minute, average hold time and active session time for each device.
- Turn on the keyboard heatmap to see which keys you use most. The statistics window also shows your three most frequent combinations.
- Save up to 20 summaries locally, compare two sessions side by side and delete individual entries or clear all statistics.
- Use /inputmonitor train to practice preset or custom shortcuts. The trainer shows missing keys, unexpected presses and early releases.

### Important

- Statistics are off by default. Counting continues when you close the window and pauses during text entry. Use /inputmonitor stats stop to pause even in combat.
- Only summaries you choose to save persist. Key frequencies and shortcut names stay in memory for the current session.
- Your normal game bindings remain active during training. The trainer closes when combat starts.

## [1.4.0] - 2026-12-18

### Added

- Open /inputmonitor profiles to create or copy profiles and assign them to characters and specializations. Your existing settings become the Default profile.
- Start with a template for streaming, gaming, debugging, PvP or raids. Automatic profile switches wait until combat ends.
- Use /inputmonitor visibility to show a device when you use it, follow the last device used or show a connected controller. The first input after a pause wakes the display.
- Set visibility rules for combat, instances, battlegrounds, text entry, AFK and inactivity.
- Open /inputmonitor debug to inspect the last 10 seconds of input. Freeze the timeline to check hold times, overlaps, filter reasons and controller axes.
- Optionally check the controller every frame to catch shorter presses. This uses more CPU time above 40 FPS.

### Important

- Diagnostics run only while the window is open. Focusing a text field clears the timeline and pauses recording. Closing the window clears the data. The timeline is never saved.

## [1.3.0] - 2026-12-16

### Added

- Filter scrolling text and history separately for each device. Keep movement keys, camera clicks or stick directions visible only on the device overlay.
- Choose all inputs, combinations only, or held modifiers with the current key. Your existing settings still work by default.
- Name keys and combinations. Show the key, its name or both. Different inputs with the same name keep separate repeat counts.
- Preview a shortcut while running, Shift with mouse button 4, or Q followed by E. These examples stay out of your history.

### Changed

- Show combinations is now under Input filters. Open the page with /inputmonitor filters.

## [1.2.1] - 2026-12-15

### Added

- Choose 3, 5, 8, 12 or 17 mouse buttons and hide extra rows below the mouse. The live preview follows your selection. Hidden buttons still appear in captions and history.
- InputMonitor now has a built-in WoW icon in the AddOns list.

### Changed

- The mouse input tooltip explains when camera zoom lets InputMonitor detect wheel movement.

## [1.2.0] - 2026-12-14

### Added

- Open /inputmonitor preview to try layouts, effects and captions with sample inputs that stay out of your history.
- Choose a 75%, 65%, 60% or WASD keyboard view, or pick your own keys with /inputmonitor keys W A S D SPACE.
- Scale each device from 50% to 200% and choose its highlight color. Customize keyboard labels, borders and rounded corners.
- Group displays, snap them to a grid or enter exact coordinates. Ungrouping restores each display's own position.
- Show stick movement and trigger pressure when the game client provides axis data.
- Switch to a temporary history of up to 16 lines with optional timestamps. Merge repeated inputs into a single entry such as W × 4.

### Changed

- Choose the font, outline, speed, device colors and number of lanes for scrolling text. Wheel inputs detected through camera zoom now include held modifiers.

### Fixed

- Opening chat clears pending keyboard combinations. Disconnecting a controller no longer repeats inputs or completes a combination.
- Changing layouts updates held key labels. Entering combat cancels placement, and resetting the addon makes it visible again.

## [1.1.5] - 2026-12-12

### Added

- Browse InputMonitor updates in /gazette on WoW Forever. Select the star next to InputMonitor to subscribe to Daily News.
- Filter changes by type in Gazette 1.0.0. Switching between English, German, French and Spanish preserves your read status.

## [1.1.4] - 2026-12-12

### Changed

- Five lanes keep rapid inputs and long combinations apart in all four scroll directions.

### Fixed

- Displays at the same cursor corner now group together. Resetting positions restores the default coordinates.
- Switching controller buttons no longer creates false combinations. Xbox and PlayStation buttons no longer overlap.

### Changed

- Input monitoring pauses when both the device overlay and scrolling text are off.

## [1.1.3] - 2026-12-11

### Fixed

- Settings stay closed during combat. Captions stay behind the Options and Escape menus.
- Corrected the Brazilian ABNT2, Greek and Hindi InScript layouts and restored missing mouse wheel captions.

### Changed

- Disabled devices stop listening for input. Incomplete controller data is handled safely.

## [1.1.2] - 2026-12-09

### Changed

- The release ZIP contains the InputMonitor folder ready to extract into Interface/AddOns.

## [1.1.1] - 2026-12-09

### Added

- InputMonitor now supports Mists of Pandaria Classic 5.5.4.

### Fixed

- Small stick movements near the dead zone no longer repeat captions.

### Changed

- Visible overlays share one cursor lookup per frame. Hidden overlays skip position updates.
