# InputMonitor

[Download the latest release](https://github.com/simonjacknine/inputmonitor/releases/latest) · [CurseForge](https://www.curseforge.com/wow/addons/inputmonitor) · [Deutsche Anleitung](docs/README.de.md)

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

## Patch notes in Addon Gazette

On WoW Forever, install [Addon Gazette](https://github.com/simonjacknine/addongazette) alongside InputMonitor to browse patch notes in the game. Open `/gazette` and select the star next to **InputMonitor** to subscribe to Daily News.

Gazette 1.0.0 supports filtering by change type and keeps your read status when you switch between English, German, French and Spanish. Run `/gazette check InputMonitor` to check the import. The integration shares only bundled release notes and catalog details. InputMonitor works on its own without Gazette.

## Chat commands

| Command | Action |
| --- | --- |
| `/inputmonitor` or `/inputmonitor options` | Open settings outside combat. |
| `/inputmonitor place keyboard` | Pick a fixed position outside combat. Replace `keyboard` with `mouse`, `controller` or `text` for another display. Left-click to save or right-click to cancel. |
| `/inputmonitor lock` | Cancel placement and keep the previous position. |
| `/inputmonitor show` or `/inputmonitor hide` | Show or hide the selected displays together. |
| `/inputmonitor alpha 30` | Set background transparency for devices and captions. The range is 0 (opaque) to 100 (fully transparent). |
| `/inputmonitor cursor bottomright` | Anchor the keyboard to the pointer, or the captions in text-only mode. Choose `bottomright`, `bottomleft`, `topright`, `topleft` or `fixed`. |
| `/inputmonitor reset` | Restore display settings and positions to their defaults. |

## Troubleshooting

- **A device is missing.** Check both **Input sources** and **Visible diagrams**. Disabling a source also removes its captions. Hiding just the diagram keeps captions available.
- **Keyboard captions stop while typing.** InputMonitor pauses keyboard tracking while a text field such as chat has focus.
- **A quick controller tap is missing.** InputMonitor checks the controller up to 40 times per second, at most once per frame. A tap that starts and ends between checks can be missed.

[Report an issue](https://github.com/simonjacknine/inputmonitor/issues/new) with your WoW client and build, add-on version, input device and steps to reproduce the problem.

## Project

[Changelog](CHANGELOG.md) · [Roadmap (German)](Roadmap.md) · [Release guide](docs/releasing.md) · [GNU GPL v3](LICENSE)
