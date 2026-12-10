# kasumi

**English** | [Русский](README.ru.md)

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Quickshell](https://img.shields.io/badge/Quickshell-QML-41cd52)](https://quickshell.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-Lua%20config-58e1ff)](https://hyprland.org)

*kasumi* (Japanese for "mist") is a [Quickshell](https://quickshell.org) config for Hyprland: a screen frame with a bar,
slide-out panels, notifications, OSD and a lock screen. Colours come from wallust
(`~/.cache/wallust/colors.json`) and blend smoothly when the wallpaper changes.

My Hyprland setup around kasumi (kitty, Neovim, rofi, wallust…) lives in [dotfiles](https://github.com/Sam1624/dotfiles).

![Bar](docs/screenshots/bar.png)

<table>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-0.png" alt="Overview"></td>
    <td valign="top"><img src="docs/screenshots/dashboard-1.png" alt="Media"></td>
    <td valign="top"><img src="docs/screenshots/dashboard-2.png" alt="System"></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-3.png" alt="Tasks"></td>
    <td valign="top"><img src="docs/screenshots/dashboard-4.png" alt="Settings"></td>
    <td valign="top"><img src="docs/screenshots/notifications.png" alt="Notification centre" width="60%"></td>
  </tr>
</table>

![Lock screen](docs/screenshots/lockscreen.jpg)
![Keybind cheatsheet](docs/screenshots/cheatsheet.png)

## Dependencies

Required:

- [Quickshell](https://quickshell.org) (the `qs` command)
- [Hyprland](https://hyprland.org) with a Lua config
- [wallust](https://codeberg.org/explosion-mental/wallust) for the wallpaper palette
  (without `~/.cache/wallust/colors.json` the default colours are used)
- PipeWire, NetworkManager (`nmcli`), UPower
- JetBrainsMono Nerd Font

Optional, per feature:

| Package | Used for |
| --- | --- |
| `brightnessctl` | brightness control and OSD |
| `bluez-utils` (`bluetoothctl`) | Bluetooth tile |
| `hyprsunset` | night light |
| `cava` | spectrum in the media pill |
| `grim`, `slurp`, `wl-clipboard` | area screenshot from the power menu |
| `libnotify` (`notify-send`) | screenshot and other notifications |
| `curl` | weather ([wttr.in](https://wttr.in)) and lyrics ([LRCLIB](https://lrclib.net)) |
| `python3` | ATK / VXE mouse battery, translation checks |
| `hyprlock` | only if the built-in lock screen is turned off |

Arch Linux:

```sh
yay -S quickshell hyprland wallust networkmanager upower pipewire ttf-jetbrains-mono-nerd \
       brightnessctl bluez-utils hyprsunset cava grim slurp wl-clipboard libnotify curl python
```

## Installation

```sh
# back up an existing config
[ -d ~/.config/quickshell ] && mv ~/.config/quickshell ~/.config/quickshell.bak

git clone https://github.com/Sam1624/kasumi ~/.config/quickshell
qs        # test run from a terminal
```

Autostart in Hyprland (`autostart.lua`):

```lua
hl.on("hyprland.start", function()
	hl.exec_cmd("uwsm app -- quickshell")   -- or just "qs" without uwsm
	-- lock on idle and before sleep using the built-in lock screen
	hl.exec_cmd([[uwsm app -- swayidle -w timeout 300 '~/.config/quickshell/scripts/lock.sh' before-sleep '~/.config/quickshell/scripts/lock.sh']])
end)
```

ATK / VXE wireless mouse battery (optional) needs hidraw access:

```sh
sudo cp ~/.config/quickshell/scripts/udev/70-atk-mouse.rules /etc/udev/rules.d/
sudo udevadm control --reload && sudo udevadm trigger --subsystem-match=hidraw
```

## Configuration

Everything meant to be tweaked lives in [`config/Config.qml`](config/Config.qml).
Don't edit it directly for personal values — put them into `config/user.json`
(git-ignored, applied live, `~/` is expanded):

```sh
cp ~/.config/quickshell/config/user.example.json ~/.config/quickshell/config/user.json
```

```json
{
    "avatarPath": "~/Pictures/avatar.png",
    "musicDefaultArts": ["~/Pictures/covers/1.png", "~/Pictures/covers/2.png"]
}
```

No images ship with the config: the avatar and default covers are empty until you
point them at your own files (a placeholder icon is shown meanwhile).
Any property from `Config.qml` can be overridden this way. Start with:

| Setting | What it is |
| --- | --- |
| `avatarPath` | avatar in the dashboard and on the lock screen |
| `musicDefaultArts` | fallback covers when the player sends no artwork |
| `weatherLocation` | city for the weather (empty = detected from IP) |
| `bindsFile` | Hyprland binds file for the cheatsheet (`hl.bind(...)` format) |
| `screenshotDir` | where screenshots are saved |
| `useBuiltinLock`, `lockPamConfig` | built-in lock screen and its PAM service |
| `language` | UI language (empty = system locale) |

Colours and sizes are in [`theme/Theme.qml`](theme/Theme.qml).

## Structure

```
shell.qml        entry point: which windows are created
config/          Config — user settings (city, avatar, commands…)
i18n/            UI translations: en.json (reference), ru.json
theme/           Theme — design tokens; WallustColors — palette
state/           PopupState — which panels are open (hover + pinning);
                 LockState, BarTooltip, DevState
services/        data singletons, no UI:
                 Audio, Backlight, BatteryInfo, BluetoothInfo, Wifi,
                 SystemStats, Weather, Time, HostInfo, KeyboardLayout, LockKeys,
                 Notifications, Session, NightLight, Caffeine, AgentActivity,
                 Media, Lyrics, Cava, Processes, Todo, Pomodoro,
                 ColorPicker, Keybinds, Wallpaper, MouseBattery, Persist, I18n
components/      reusable pieces: BarPill, Ear, StyledText, Card,
                 IconButton, QuickTile, QuickSlider, Sparkline, CoverArt,
                 BlurredArt, WaveSeek, PlayButton, EqBars, Watch, DebugFrame…
modules/
  bar/           top bar, its widgets (widgets/) and tooltip window
  frame/         frame edges and rounded screen corners
  dashboard/     dashboard under the clock: header, Overview, Media,
                 System, Tasks and Settings tabs, cards (cards/)
  notifications/ notification centre, toasts, notification card
  session/       power menu on the left edge
  osd/           volume, brightness, Caps/Num Lock and layout OSD
  lock/          lock screen (ext-session-lock + PAM)
  cheatsheet/    Hyprland keybind cheatsheet
  dev/           IPC for development
scripts/         lock.sh, lint.sh, format.sh, i18n-check.py, git hooks
```

Imports go through the `qs` module (the config root): `import qs.services`,
`import qs.components` and so on. Widgets never poll the system themselves — they
only display service properties. Services that poll something run only while
something is showing them (`Watch { target: Cava; when: … }`).

## Controls

| Where | Action |
| --- | --- |
| Clock | hover — dashboard (hides itself when the cursor leaves) |
| Pin button in the dashboard header | pin the dashboard |
| Pencil in the header (Overview) | hide card rows and reorder them |
| CPU / RAM / temperature | tooltip on hover, click — System tab |
| Media pill (while playing) | LMB — pause, MMB — next, RMB — Media tab, wheel — player volume |
| Right edge / bell | notification centre (LMB on the bell — pin, RMB — Do Not Disturb) |
| Icons next to the bell | active Caffeine, Night light, microphone |
| Left edge | power menu (logout/reboot/shutdown — press twice) |
| Workspaces | click — switch, wheel — next/previous, 󰘸 icon — scratchpad |
| Wi‑Fi / Bluetooth tiles | click — on/off, arrow or RMB — network / device list |
| Weather | click — toggle the hourly forecast |

Tasks: `!`, `!!`, `!!!` set priority; `@today`, `@tomorrow`, `@fri`, `@25.12` set a due date
(keywords follow the UI language, e.g. `@сегодня` in Russian). Reorder by dragging the handle on the right.

## IPC

```sh
qs ipc call dashboard toggle          # pin/unpin the dashboard
qs ipc call dashboard open 1          # tab: 0 overview, 1 media, 2 system, 3 tasks, 4 settings
qs ipc call notifications toggle      # notification centre
qs ipc call notifications toggleDnd
qs ipc call notifications clear
qs ipc call lock lock                 # lock the screen (or scripts/lock.sh)
qs ipc call lock preview              # preview the lock screen without locking
qs ipc call binds toggle              # keybind cheatsheet
qs ipc call media toggle | next | previous
qs ipc call picker pick               # colour picker with history
qs ipc call osd trigger volume        # volume | brightness | caps | num | layout
qs ipc call todo add "Buy bread"
qs ipc call todo list
qs ipc call i18n set en               # UI language: en | ru (list — available)
qs ipc call shell reload | restart | bounds   # development
```

In the dashboard: `1`–`5` or `Ctrl+Tab` switch tabs, `Esc` unpins the panel.

## Languages

The UI is translated into English and Russian. The language is chosen in the
dashboard's Settings tab; the default comes from `Config.language`, or the system
locale if that is empty. Strings live in `i18n/<code>.json` and edits apply live.
How to add a language or a new string — see [i18n/README.md](i18n/README.md);
`scripts/i18n-check.py` reports missing and untranslated keys.

## Hyprland

Panels are animated by Quickshell itself, so turn off layer animations for them,
otherwise Hyprland adds its own fade on top:

```lua
hl.layer_rule({
	name = "quickshell-no-anim",
	match = { namespace = "^qs-.*" },
	no_anim = true,
})
```

## Development

- `scripts/lint.sh [files]` — qmllint with the `qs.*` modules.
- `scripts/install-hooks.sh` — pre-commit hook: lints changed files and checks
  that every translation key exists in `i18n/en.json`.
- `scripts/i18n-check.py [--fix]` — check translations against the code.
- `scripts/format.sh [files]` — qmlformat.
- Hot reload does not pick up new services or new inline `component X:` in
  already loaded files — restart after such changes:
  `qs -p ~/.config/quickshell kill`, then `setsid -f qs -p ~/.config/quickshell -d`.

Ideas for further work are in [IDEAS.md](IDEAS.md) (in Russian).

`qs ipc call rightSide toggle` is kept for compatibility with old binds.

## Credits

- [Quickshell](https://quickshell.org) — the framework
- [wallust](https://codeberg.org/explosion-mental/wallust) — wallpaper colours
- [wttr.in](https://wttr.in) — weather, [LRCLIB](https://lrclib.net) — synced lyrics
- [cava](https://github.com/karlstav/cava) — spectrum
- The mouse battery protocol is based on Wireless-Device-Battery-Monitor

## License

[MIT](LICENSE)
