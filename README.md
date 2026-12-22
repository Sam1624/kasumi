# kasumi

**English** | [Русский](README.ru.md)

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Quickshell](https://img.shields.io/badge/Quickshell-QML-41cd52)](https://quickshell.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-Lua%20config-58e1ff)](https://hyprland.org)

*kasumi* (Japanese for "mist") is a [Quickshell](https://quickshell.org) config for Hyprland: a screen frame with a bar,
slide-out panels, notifications, OSD, a lock screen and a [login screen](#login-screen). Colours come from wallust
(`~/.cache/wallust/colors.json`) and blend smoothly when the wallpaper changes.

My Hyprland setup around kasumi (kitty, Neovim, wallust…) lives in [dotfiles](https://github.com/Sam1624/dotfiles).

**[Website and gallery](https://sam1624.github.io/kasumi/)** · [Releases](https://github.com/Sam1624/kasumi/releases)

<a href="https://sam1624.github.io/kasumi/#tour"><img src="docs/screenshots/tour.jpg" alt="Watch the two-minute tour of kasumi"></a>
<p align="center"><sub><b><a href="https://sam1624.github.io/kasumi/#tour">Watch the two-minute tour</a></b> on the website: one take on a real laptop, no sound.</sub></p>

<table>
  <tr>
    <td valign="top" width="50%"><img src="docs/gifs/dashboard.gif" alt="Dashboard"><br><sub>Dashboard: the tabs, tasks and quick settings</sub></td>
    <td valign="top" width="50%"><img src="docs/gifs/launcher.gif" alt="Launcher"><br><sub>Launcher: links, apps, a calculator</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/gifs/settings.gif" alt="Settings window"><br><sub>Settings window</sub></td>
    <td valign="top"><img src="docs/gifs/colours.gif" alt="A new wallpaper recolours the shell"><br><sub>A new wallpaper, and the shell takes its colours</sub></td>
  </tr>
</table>

![Bar](docs/screenshots/bar.png)

<table>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-0.png" alt="Overview"><br><sub>Overview</sub></td>
    <td valign="top"><img src="docs/screenshots/dashboard-1.png" alt="Media"><br><sub>Media</sub></td>
    <td valign="top"><img src="docs/screenshots/dashboard-2.png" alt="System"><br><sub>System</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-3.png" alt="Tasks"><br><sub>Tasks</sub></td>
    <td valign="top"><img src="docs/screenshots/dashboard-4.png" alt="Settings"><br><sub>Quick settings</sub></td>
    <td valign="top"><img src="docs/screenshots/notifications.png" alt="Notification centre" width="60%"><br><sub>Notification centre</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td><img src="docs/screenshots/launcher.png" alt="Launcher"><br><sub>Launcher</sub></td>
    <td><img src="docs/screenshots/launcher-links.png" alt="Links tab"><br><sub>Links tab</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/lockscreen.jpg" alt="Lock screen"><br><sub>Lock screen</sub></td>
    <td><img src="docs/screenshots/cheatsheet.png" alt="Keybind cheatsheet"><br><sub>Keybind cheatsheet</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/settings.png" alt="Settings window"><br><sub>Settings window</sub></td>
    <td><img src="docs/screenshots/settings-tasks.png" alt="Task manager"><br><sub>Task manager</sub></td>
  </tr>
</table>

## Features

- **Bar and frame**: a thin frame around the screen with a bar; panels slide out from its edges.
- **Dashboard** under the clock: music with synced lyrics, weather, calendar, tasks and pomodoro,
  a system monitor and quick settings.
- **Launcher** at the bottom edge: apps, windows, links, a calculator and commands. A word typed
  in the wrong keyboard layout still finds the app.
- **Settings window**: Wi‑Fi, Bluetooth, sound, display, keyboard, mouse, power, wallpaper and
  colours, plus a task manager.
- **Notifications**, volume and brightness OSD, a power menu, a keybind cheatsheet.
- **Lock screen** and a **login screen** for greetd with 11 themes and video backgrounds.
- **Colours from the wallpaper** through wallust, blended smoothly on every change.
- English and Russian, switched on the fly.

## Installation

For Arch Linux, CachyOS and other Arch-based systems:

```sh
bash <(curl -fsSL https://raw.githubusercontent.com/Sam1624/kasumi/main/install.sh)
```

Tick what you need and press Enter. The script finds out what is already installed and where the
rest comes from, shows the full plan, and changes nothing until you agree to it.

| Component | | What it installs | From |
| --- | --- | --- | --- |
| kasumi | **required** | `quickshell` `hyprland` `networkmanager` `upower` `pipewire` `wireplumber` `pipewire-pulse` `pipewire-jack` `ttf-jetbrains-mono-nerd` `python` `curl` `git` | repositories |
| Start with Hyprland | recommended | a few lines in the Hyprland config | – |
| Colours from the wallpaper | recommended | [`wallust`](https://codeberg.org/explosion-mental/wallust) and a template for it | **AUR**, or cargo if the build fails |
| Wallpaper picker | recommended | `skwd-wall-v2-bin`, linked to wallust | **AUR** |
| Lock when idle and before sleep | recommended | `swayidle` | repositories |
| Music spectrum | recommended | `cava` | repositories |
| Screenshots and colour picker | recommended | `grim` `slurp` `wl-clipboard` `hyprpicker` `libnotify` | repositories |
| Screen brightness | recommended | `brightnessctl` | repositories |
| Bluetooth | recommended | `bluez` `bluez-utils` | repositories |
| Night light | recommended | `hyprsunset` | repositories |
| Wallpaper search by description | optional | `skwd-lens-bin` (downloads a 430 MB model) | **AUR** |
| [Login screen](#login-screen) | optional | `greetd` `greetd-agreety` `qt6-multimedia-ffmpeg` `ffmpeg` | repositories |
| ATK / VXE mouse battery | optional | a udev rule | – |
| Dotfiles: the whole desktop setup | optional | [dotfiles](https://github.com/Sam1624/dotfiles) and the programs they configure | repositories, `clipse` from the **AUR** |

Recommended components are ticked from the start, optional ones are not. Without a recommended
one kasumi still works, only that feature is missing. If there is no AUR helper, the script
installs `yay`.

- Run it again at any time to add a component: what is already done is skipped.
- Files it changes are copied next to the original as `*.bak-<date>`. An unrelated
  `~/.config/quickshell` is moved aside in the same way.
- The login screen does not replace your display manager until you confirm that separately.
- `install.sh --dry-run` only shows what would be done, `--yes` asks nothing, `--lang ru`
  switches to Russian (so does the `l` key in the list).

> [!NOTE]
> Hyprland must be configured in Lua (`hyprland.lua`): since version 0.57 it no longer reads
> `hyprland.conf`. If you have only the old file, the script leaves it alone and starts
> `hyprland.lua` from Hyprland's example, so you will have to move your own settings over.

<details>
<summary><b>Installing by hand</b></summary>

1. Packages from the table above. On Arch `quickshell` is in `extra`, so for the required part
   an AUR helper is not needed:

   ```sh
   sudo pacman -Syu --needed quickshell hyprland networkmanager upower pipewire wireplumber \
       pipewire-pulse pipewire-jack ttf-jetbrains-mono-nerd python curl git
   yay -S wallust        # optional: colours from the wallpaper
   ```

2. The config itself:

   ```sh
   # back up an existing config
   [ -d ~/.config/quickshell ] && mv ~/.config/quickshell ~/.config/quickshell.bak

   git clone https://github.com/Sam1624/kasumi ~/.config/quickshell
   qs        # test run from a terminal
   ```

3. Autostart in `hyprland.lua`:

   ```lua
   hl.on("hyprland.start", function()
   	hl.exec_cmd("uwsm app -- quickshell")   -- or just "qs" without uwsm
   	-- lock on idle and before sleep using the built-in lock screen
   	hl.exec_cmd([[uwsm app -- swayidle -w timeout 300 '~/.config/quickshell/scripts/lock.sh' before-sleep '~/.config/quickshell/scripts/lock.sh']])
   end)
   ```

4. Colours: wallust 3.x has to write `~/.cache/wallust/colors.json`, a flat JSON with
   `background`, `foreground`, `cursor` and `color0`…`color15`. Until the file exists the default
   colours are used.

5. ATK / VXE wireless mouse battery needs hidraw access:

   ```sh
   sudo cp ~/.config/quickshell/scripts/udev/70-atk-mouse.rules /etc/udev/rules.d/
   sudo udevadm control --reload && sudo udevadm trigger --subsystem-match=hidraw
   ```

`hyprlock` is needed only if the built-in lock screen is turned off.

</details>

## Updating

`main` only moves when there is a new
[release](https://github.com/Sam1624/kasumi/releases), the notes there say what changed:

```sh
git -C ~/.config/quickshell pull
qs ipc call shell restart
~/.config/quickshell/scripts/greeter.sh install   # only if you use the login screen
```

## Launcher

`Super + D` opens the launcher from the bottom edge: your wallpaper on the left, search and
results on the right. Frequently used apps come first, and a word typed in the wrong keyboard
layout still finds the app (`ашкуащч` → Firefox).

| Type | What happens |
| --- | --- |
| a name | apps, open windows and links; letters may skip (`ffx` → Firefox) |
| `2+2*2`, `=sqrt(2)` | calculator, `Enter` copies the result |
| `>htop` | runs a command, `Shift + Enter` runs it in a terminal |
| anything else | the last line searches the web |

`↑`/`↓` select, `Enter` opens, `Tab` switches between Apps, Windows and Links, `Esc` clears
the search and then closes. Volume and brightness changes are shown in the search field while
the launcher is open. Hyprland binds:

```lua
hl.bind("SUPER + D", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind("SUPER + I", hl.dsp.exec_cmd("qs ipc call launcher links"))
hl.bind("SUPER + P", hl.dsp.exec_cmd("qs ipc call power toggle"))   -- power menu, arrows and Enter
```

## Settings window

`Super + Shift + I` (or the gear in the dashboard header, or "settings" in the launcher)
opens an ordinary window with every setting in one place. Changes apply at once and stay:
kasumi's own settings go to `config/user.json`, Hyprland options to
`~/.config/hypr/kasumi-settings.lua` (see [Hyprland](#hyprland)).

| Section | What is there |
| --- | --- |
| Wallpaper & colours | wallpaper gallery, the wallust palette, `wallust.toml` options |
| Interface, Launcher, Lock & files | profile and avatar, panels, OSD, links, terminal, screenshots |
| Windows | gaps, borders, rounding, blur, shadows, opacity, animations |
| Wi‑Fi, Bluetooth, Sound | networks, devices, outputs and inputs, app volumes |
| Display | brightness, night light, resolution, refresh rate and scale (with a 15 s undo) |
| Power & battery | battery health, power profiles, Caffeine |
| Keyboard, Mouse & touchpad | layouts and how to switch them, repeat, pointer speed, tap and scrolling |
| Notifications, Date, time & language | toasts, time zone, 24-hour clock, UI language |
| Task manager | processes (sort, search, end or kill), CPU, memory, network and disk graphs |

`Ctrl + F` searches all settings, `Ctrl + Tab` / `Ctrl + Shift + Tab` switch sections, `Ctrl + W` closes.
`Ctrl + Shift + Esc` opens the task manager directly.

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

## Configuration

Everything meant to be tweaked lives in [`config/Config.qml`](config/Config.qml); most of it
can be changed in the [settings window](#settings-window).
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
| `launcherLinks`, `searchUrl` | links tab of the launcher and the web search |
| `terminal` | terminal for `>` commands run with `Shift + Enter` |

Colours and sizes are in [`theme/Theme.qml`](theme/Theme.qml).

## Login screen

kasumi has its own login screen, so it can replace SDDM, GDM and the like:

- a **video, GIF or image** as the background, or an animated scene drawn by the theme;
- **11 themes** with different palettes, layouts and clocks;
- theme, background and language are switched **right on the login screen**, and the shell
  starts in the language you picked.

![Login screen](docs/screenshots/greeter.jpg)

<table>
  <tr>
    <td><img src="docs/screenshots/greeter-tokyo-night.jpg" alt="Tokyo Night"><br><sub>Tokyo Night</sub></td>
    <td><img src="docs/screenshots/greeter-catppuccin.jpg" alt="Catppuccin Mocha"><br><sub>Catppuccin Mocha</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/greeter-sakura.jpg" alt="Sakura"><br><sub>Sakura</sub></td>
    <td><img src="docs/screenshots/greeter-kanagawa.jpg" alt="Kanagawa"><br><sub>Kanagawa</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/greeter-gruvbox.jpg" alt="Gruvbox"><br><sub>Gruvbox</sub></td>
    <td><img src="docs/screenshots/greeter-dracula.jpg" alt="Dracula"><br><sub>Dracula</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/greeter-nord.jpg" alt="Nord"><br><sub>Nord</sub></td>
    <td><img src="docs/screenshots/greeter-rose-pine.jpg" alt="Rosé Pine"><br><sub>Rosé Pine</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/greeter-everforest.jpg" alt="Everforest"><br><sub>Everforest</sub></td>
    <td><img src="docs/screenshots/greeter-themes.jpg" alt="Theme picker"><br><sub>Theme picker</sub></td>
  </tr>
</table>

![Background picker](docs/screenshots/greeter-backgrounds.jpg)

The wallpapers in the screenshots are only an example and are not part of the repository.

It is a greeter for [greetd](https://sr.ht/~kennylevinsen/greetd/): greetd checks the password
through PAM and starts the session, Quickshell only draws the screen, inside a minimal Hyprland
of its own. No X11 involved.

> [!WARNING]
> This is new and replaces the program that lets you into the system. Keep your current display
> manager installed, and read [If something goes wrong](#if-something-goes-wrong) first.

### Try it

Runs in a window and changes nothing. The password is `demo`, `Esc` closes it:

```sh
cd ~/.config/quickshell
scripts/greeter.sh preview                      # gradient background
scripts/greeter.sh preview ~/Videos/night.mp4   # with your own file
```

### Install

Run the script as your normal user, it asks for `sudo` when needed. The
[installer](#installation) does steps 1–3 for you if you ticked the login screen there.

1. Packages (Arch). `qt6-multimedia-ffmpeg` is needed only for video:

   ```sh
   sudo pacman -S greetd greetd-agreety qt6-multimedia-ffmpeg
   ```

2. Copy the login screen into the system. The display manager stays as it is:

   ```sh
   scripts/greeter.sh install
   scripts/greeter.sh background ~/Videos/night.mp4
   ```

3. Optional: unlock KWallet or GNOME Keyring with the login password. This edits `/etc/pam.d/greetd`:

   ```sh
   scripts/greeter.sh keyring
   ```

4. Test it with the real greetd on tty8, next to the current display manager. From a running
   desktop it only checks the password and starts nothing. For a complete login, log out first
   and run this from a TTY (`Ctrl + Alt + F3`):

   ```sh
   scripts/greeter.sh test
   sudo systemctl stop kasumi-greeter-test      # when done
   ```

   If you logged in through the test, stopping it ends that session: save your work first, or just reboot.

5. Works? Switch to it and reboot:

   ```sh
   scripts/greeter.sh enable
   ```

### If something goes wrong

- If the graphical part fails to start twice, a plain text login appears instead.
- If the screen stays black, press `Ctrl + Alt + F3`, log in and go back to the previous display manager:

  ```sh
  ~/.config/quickshell/scripts/greeter.sh disable
  sudo reboot
  ```

- Logs: `journalctl -b -t kasumi-greeter` (login screen), `journalctl -b -u greetd` (greetd),
  `journalctl -b -t kasumi-session` (start of the session).

### Background, theme and language

The buttons at the top of the login screen change all three, and the choice is remembered.

**Backgrounds.** Everything in `/var/lib/kasumi-greeter/backgrounds` shows up under the *Background*
button. The folder is yours, so just drop files there, or use the script (no `sudo`):

```sh
scripts/greeter.sh background ~/Videos/*.mp4      # add several, use the first one
scripts/greeter.sh background night.mp4           # switch to one that is already there
scripts/greeter.sh background none                # animated scene of the theme
scripts/greeter.sh background                     # list
```

Supported: mp4, webm, mkv, mov, m4v, avi, gif, png, jpg, webp. Short 1080p loops work best, the sound is
never played. Files must be readable by everyone (`chmod 644`), the script takes care of that.
Thumbnails of videos need `ffmpeg`.

**Themes.** *From wallpaper* follows the colours of the shell, the others are fixed: Catppuccin Mocha,
Dracula, Everforest, Gruvbox, Kanagawa, Kasumi, Nord, Rosé Pine, Sakura, Tokyo Night.

```sh
scripts/greeter.sh theme sakura                   # set, no argument lists them
```

A theme is a small JSON file; how to make your own is in [greeter/themes/README.md](greeter/themes/README.md).

**Language.** The language picked on the login screen becomes the language of the shell after login.
If you change it later in the dashboard, the login screen follows.

### Settings

| File | What is in it |
| --- | --- |
| `/var/lib/kasumi-greeter/config.json` | the settings below; yours, no `sudo` needed |
| `/etc/kasumi-greeter/local.lua` | keyboard layouts and monitors, in Hyprland's Lua syntax; copied from your session on the first install |

| Key | Default | What it is |
| --- | --- | --- |
| `theme`, `background`, `language` | `auto`, scene, from the shell | see above |
| `dim` | `0.35` | how much a video or image is darkened, 0–1 |
| `blur` | `0` | background blur, 0–1 |
| `videoSpeed` | `1` | playback speed |
| `defaultUser` | you | selected on the first run, then the last one is remembered |
| `defaultSession` | `"hyprland-uwsm"` | file name from `/usr/share/wayland-sessions` without `.desktop` |

Wallpaper colours, avatar and language are copied from the shell by themselves while it is running.

| Command | What it does |
| --- | --- |
| `greeter.sh install` | also updates it: run after every `git pull` |
| `greeter.sh sync` | copy colours, avatar and language now |
| `greeter.sh status` | what is installed and which display manager is on |
| `greeter.sh disable` | back to the previous display manager |
| `greeter.sh uninstall` | remove everything, backgrounds included |

Keys: `Enter` — log in, `Esc` — clear, `Tab` — next session, `↑`/`↓` — user. Only Wayland sessions are listed.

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

The settings window floats at its own size with this rule and these keys:

```lua
hl.window_rule({
	name = "kasumi-settings",
	match = { class = "org.quickshell", title = "^kasumi$" },
	float = true,
	center = true,
	size = { 1120, 740 },
})
hl.bind("SUPER + SHIFT + I", hl.dsp.exec_cmd("qs ipc call settings toggle"))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("qs ipc call settings open tasks"))
```

Hyprland options changed there (Windows, Keyboard, Mouse, Display) are applied with
`hyprctl eval` and written to `~/.config/hypr/kasumi-settings.lua`. Load it at the very end
of `hyprland.lua` so they outlive a reload (the installer adds this line):

```lua
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/kasumi-settings.lua")
```

The reset button next to such an option removes it from that file and reloads Hyprland.
These options need the Lua config (`hyprland.lua`).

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
qs ipc call launcher toggle           # launcher; links | windows — open on that tab
qs ipc call launcher search "fire"    # open with a search
qs ipc call power toggle              # power menu, keyboard-driven
qs ipc call settings open display     # settings window on a section (pages — list them)
qs ipc call settings search "blur"    # settings window with a search
qs ipc call settings toggle | close
qs ipc call media toggle | next | previous
qs ipc call picker pick               # colour picker with history
qs ipc call osd trigger volume        # volume | brightness | caps | num | layout
qs ipc call todo add "Buy bread"
qs ipc call todo list
qs ipc call i18n set en               # UI language: en | ru (list — available)
qs ipc call shell reload | restart | bounds   # development
```

In the dashboard: `1`–`5` or `Ctrl + Tab` switch tabs, `Esc` unpins the panel.

`qs ipc call rightSide toggle` is kept for compatibility with old binds.

## Languages

The UI is translated into English and Russian. The language is chosen in the settings
window (Date, time & language) or in the dashboard's Settings tab; the default comes from
`Config.language`, or the system locale if that is empty. Strings live in `i18n/<code>.json`
and edits apply live. How to add a language or a new string — see
[i18n/README.md](i18n/README.md); `scripts/i18n-check.py` reports missing and untranslated keys.

## Development

- `scripts/lint.sh [files]` — qmllint with the `qs.*` modules.
- `scripts/install-hooks.sh` — git hooks: pre-commit lints changed files and checks
  that every translation key exists in `i18n/en.json`, pre-push keeps everything
  except releases out of this repository.
- `scripts/release.sh X.Y.Z [--dry-run]` — publish `dev` as one release commit on
  `main` with a tag and a GitHub release.
- `scripts/i18n-check.py [--fix]` — check translations against the code.
- `scripts/format.sh [files]` — qmlformat.
- Hot reload does not pick up new services or new inline `component X:` in
  already loaded files — restart after such changes:
  `qs ipc call shell restart`.

### Structure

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
install.sh       installer, see Installation
scripts/         lock.sh, greeter.sh, lint.sh, format.sh, i18n-check.py, release.sh, git hooks
```

Imports go through the `qs` module (the config root): `import qs.services`,
`import qs.components` and so on. Widgets never poll the system themselves — they
only display service properties. Services that poll something run only while
something is showing them (`Watch { target: Cava; when: … }`).

## Credits

- [Quickshell](https://quickshell.org) — the framework
- [wallust](https://codeberg.org/explosion-mental/wallust) — wallpaper colours
- [wttr.in](https://wttr.in) — weather, [LRCLIB](https://lrclib.net) — synced lyrics
- [cava](https://github.com/karlstav/cava) — spectrum
- The mouse battery protocol is based on Wireless-Device-Battery-Monitor

## License

[MIT](LICENSE)
