# Development

- `scripts/lint.sh [files]` — qmllint with the `qs.*` modules.
- `scripts/install-hooks.sh` — git hooks: pre-commit lints changed files and checks
  that every translation key exists in `i18n/en.json`, pre-push keeps everything
  except releases out of this repository.
- `scripts/release.sh X.Y.Z [--dry-run]` — publish `dev` as one release commit on
  `main` with a tag and a GitHub release.
- `scripts/i18n-check.py [--fix]` — check translations against the code.
- `scripts/wiki.sh [--dry-run]` — publish `wiki/` to the GitHub wiki; `release.sh` runs it.
- `scripts/format.sh [files]` — qmlformat.
- Hot reload does not pick up new services or new inline `component X:` in
  already loaded files — restart after such changes:
  `qs ipc call shell restart`.

## Structure

```
shell.qml        entry point: which windows are created
greeter.qml      entry point of the login screen
greeter/         its system part: launcher, Hyprland and greetd configs
config/          Config — user settings (city, avatar, commands…)
i18n/            UI translations: en.json (reference), ru.json
theme/           Theme — design tokens; WallustColors — palette
state/           PopupState — which panels are open (hover + pinning);
                 LauncherState, LockState, BarTooltip, DevState
services/        data singletons, no UI:
                 Audio, Backlight, BatteryInfo, BluetoothInfo, Wifi,
                 SystemStats, Weather, Time, HostInfo, KeyboardLayout, LockKeys,
                 Notifications, Session, NightLight, Caffeine, AgentActivity,
                 Media, Lyrics, Cava, Processes, Todo, Pomodoro,
                 ColorPicker, Keybinds, Wallpaper, MouseBattery, Persist, I18n,
                 LoginScreen, Launcher, HyprSettings, Wallust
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
  launcher/      app launcher at the bottom edge
  osd/           volume, brightness, Caps/Num Lock and layout OSD
  lock/          lock screen (ext-session-lock + PAM)
  greeter/       login screen for greetd
  settings/      settings window, its controls and pages (pages/)
  cheatsheet/    Hyprland keybind cheatsheet
  dev/           IPC for development
install.sh       fetches the installer, see Installation
scripts/         lock.sh, greeter.sh, lint.sh, format.sh, i18n-check.py, release.sh, git hooks
```

Imports go through the `qs` module (the config root): `import qs.services`,
`import qs.components` and so on. Widgets never poll the system themselves — they
only display service properties. Services that poll something run only while
something is showing them (`Watch { target: Cava; when: … }`).
