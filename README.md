<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/logo/kasumi-logo-dark.svg">
  <img src="docs/logo/kasumi-logo-light.svg" alt="kasumi" width="360">
</picture>

**A desktop shell for Hyprland, built with Quickshell.**<br>
*kasumi* is Japanese for "mist": a frosted frame around the screen that takes its colours from the wallpaper.

[![Release](https://img.shields.io/github/v/release/Sam1624/kasumi?color=a78bfa&label=release)](https://github.com/Sam1624/kasumi/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-6ee7d8.svg)](LICENSE)
[![Quickshell](https://img.shields.io/badge/Quickshell-QML-41cd52)](https://quickshell.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-0.57%2B-58e1ff)](https://hyprland.org)

**[Website](https://sam1624.github.io/kasumi/)** · **[Installer](https://github.com/Sam1624/kasumi-installer)** · [Releases](https://github.com/Sam1624/kasumi/releases) · [Dotfiles](https://github.com/Sam1624/dotfiles) · **English** | [Русский](README.ru.md)

</div>

<a href="https://sam1624.github.io/kasumi/#tour"><img src="docs/media/tour-poster.jpg" alt="Watch the two-minute tour of kasumi"></a>

<p align="center"><sub>Two minutes, one take on a real laptop, no sound. The data on the screen is made up: kasumi has a demo mode for screenshots.</sub></p>

## Colours follow the wallpaper

Pick a wallpaper and the whole shell blends into its palette: the frame, the panels, the
widgets and the login screen. [wallust](https://codeberg.org/explosion-mental/wallust) makes
the palette, kasumi fades to it.

<table>
  <tr>
    <td width="33%"><img src="docs/screenshots/desktop.webp" alt="kasumi with a teal palette"></td>
    <td width="33%"><img src="docs/screenshots/desktop-purple.webp" alt="kasumi with a purple palette"></td>
    <td width="33%"><img src="docs/screenshots/desktop-pink.webp" alt="kasumi with a pink palette"></td>
  </tr>
</table>

<p align="center"><img src="docs/media/colours.gif" alt="A new wallpaper recolours the shell" width="720"></p>

## A look around

<table>
  <tr>
    <td valign="top" width="50%"><img src="docs/screenshots/dashboard-0.webp" alt="Dashboard overview"><br><sub><b>Dashboard</b>: music, weather, calendar and tasks under the clock</sub></td>
    <td valign="top" width="50%"><img src="docs/screenshots/dashboard-1.webp" alt="Media tab"><br><sub><b>Media</b>: the player, synced lyrics and a volume mixer</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-2.webp" alt="System tab"><br><sub><b>System</b>: load, network, disks and processes</sub></td>
    <td valign="top"><img src="docs/screenshots/dashboard-3.webp" alt="Tasks tab"><br><sub><b>Tasks</b> with due dates and a pomodoro timer</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/dashboard-4.webp" alt="Quick settings"><br><sub><b>Quick settings</b>: Wi‑Fi, Bluetooth, sliders, power mode</sub></td>
    <td valign="top"><img src="docs/screenshots/notifications.webp" alt="Notification centre"><br><sub><b>Notification centre</b>, grouped by app</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/launcher-calc.webp" alt="Launcher with the calculator"><br><sub><b>Launcher</b>: apps, windows, links, a calculator and commands</sub></td>
    <td valign="top"><img src="docs/screenshots/launcher-links.webp" alt="Links in the launcher"><br><sub>Your own <b>links</b>, one key away</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/settings-widgets.webp" alt="Widget settings"><br><sub><b>Desktop widgets</b>: 21 of them, each with its own options</sub></td>
    <td valign="top"><img src="docs/screenshots/settings-glass.webp" alt="Glass settings"><br><sub><b>Glass</b>: how frosted and tinted everything is</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/settings-appearance.webp" alt="Wallpaper and colours"><br><sub><b>Settings window</b>: wallpaper gallery and the palette</sub></td>
    <td valign="top"><img src="docs/screenshots/settings-display.webp" alt="Display settings"><br><sub>Display, sound, Wi‑Fi, Bluetooth, keyboard and 14 more pages</sub></td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/screenshots/lockscreen.webp" alt="Lock screen"><br><sub><b>Lock screen</b> with the player and the weather</sub></td>
    <td valign="top"><img src="docs/screenshots/cheatsheet.webp" alt="Keybind cheatsheet"><br><sub><b>Keybind cheatsheet</b>, read from your Hyprland config</sub></td>
  </tr>
</table>

More screenshots, the video tour and short clips of every part are on the
**[website](https://sam1624.github.io/kasumi/)**.

## Features

- **Bar and frame**: a thin frame around the screen with a bar; panels slide out from its edges.
- **Dashboard** under the clock: music with synced lyrics, weather, calendar, tasks and pomodoro,
  a system monitor and quick settings.
- **Desktop widgets**: clocks, the player, lyrics, a music spectrum, tasks, weather, a note, a
  photo frame, the sun and moon and more. Drag to move, drag a corner to resize; every widget
  has its own options and every monitor its own layout.
- **Launcher** at the bottom edge: apps, windows, links, a calculator and commands. A word typed
  in the wrong keyboard layout still finds the app.
- **Settings window** with 19 pages, from Wi‑Fi and displays to keyboard layouts and a task manager.
- **Glass**: frosted, tinted panels and widgets over the blurred wallpaper, tuned in Settings.
- **Notifications**, volume and brightness OSD, a power menu, a keybind cheatsheet.
- **Lock screen** and a **login screen** for greetd with 11 themes and video backgrounds.
- **Colours from the wallpaper** through wallust, blended smoothly on every change.
- English and Russian, switched on the fly.

## Installation

kasumi is installed by **[kasumi-installer](https://github.com/Sam1624/kasumi-installer)**, one
program that installs it, keeps it up to date and takes it back:

```sh
curl -fsSL https://raw.githubusercontent.com/Sam1624/kasumi-installer/main/get.sh | sh
```

The script downloads the newest release of the installer, checks its checksum, puts it in
`~/.local/bin/kasumi` and starts `kasumi install` ([read the script first](https://github.com/Sam1624/kasumi-installer/blob/main/get.sh)).
With Go 1.26 or newer you can build it yourself instead:
`go install github.com/Sam1624/kasumi-installer/cmd/kasumi@latest && "$(go env GOPATH)/bin/kasumi" install`.
Without the installer at all: [Installing by hand](https://github.com/Sam1624/kasumi/wiki/Installing-by-hand).

<p align="center"><img src="docs/screenshots/installer.webp" alt="The installer: choosing components" width="860"></p>

- **You choose what to install.** The components are listed with what each one is for; the
  recommended ones are ticked, and what is installed already is marked and skipped.
- **You see every change first.** Before anything happens, the review screen lists every
  package, command and file, with a diff for each file it edits. `--dry-run` prints the same
  plan and changes nothing.
- **Everything can be undone.** Each run keeps what it replaces in a snapshot: `kasumi restore`
  puts back the last run, `kasumi restore --all` returns the system to how it was before kasumi.

### System requirements

| | Arch Linux and Arch-based | Ubuntu (experimental) |
| --- | --- | --- |
| System | Arch Linux, CachyOS, EndeavourOS and other systems based on Arch | **Ubuntu 26.04** or newer |
| Processor | x86_64 | x86_64 |
| Hyprland | 0.57 or newer, configured in Lua (the installer sets it up) | 0.57 or newer from a PPA (the installer adds it) |
| Graphics | a GPU with a Vulkan driver, for the wallpaper picker | the same: `mesa-vulkan-drivers` for AMD and Intel |
| Memory | 4 GB; 8 GB if wallust has to be built with cargo | 8 GB recommended: wallust is always built with cargo |
| Disk | about 2 GB for the packages | about 3 GB: the Rust toolchain comes too |
| Also | a user with `sudo` (not root), systemd, an internet connection during the install | the same |

kasumi is made for laptop and desktop screens from 1366×768 up. The installer itself runs in
any terminal; a terminal with true colour shows it best.

> [!IMPORTANT]
> **Ubuntu support is experimental, and anyone can try it.** Ubuntu ships a Hyprland that is
> too old and no Quickshell, so the installer takes them from community PPAs
> ([cppiber/hyprland](https://launchpad.net/~cppiber/+archive/ubuntu/hyprland),
> [duxlabs/dux-repo](https://launchpad.net/~duxlabs/+archive/ubuntu/dux-repo)), the wallpaper
> picker from its GitHub releases, the font from Nerd Fonts and builds wallust with cargo. It
> runs on the `ubuntu` branch of kasumi, which carries the fixes Ubuntu needs. The whole cycle
> (install, login screen, wallpaper change, `restore --all`) has been tested on a clean Ubuntu
> 26.04, but not everything has been: if something goes wrong, please
> [open an issue](https://github.com/Sam1624/kasumi-installer/issues). The author's dotfiles
> work there too, with Nautilus as the file manager.

> [!NOTE]
> Hyprland has to be configured in Lua (`hyprland.lua`): since version 0.57 it no longer reads
> `hyprland.conf`. If you have only the old file, the installer leaves it alone and starts
> `hyprland.lua` from Hyprland's example, so you will have to move your own settings over.

### Updating

```sh
kasumi update
```

It updates kasumi, the installer itself and the author's dotfiles (if you have them) from
GitHub; `--check` only looks. kasumi's `main` branch only moves when there is a new
[release](https://github.com/Sam1624/kasumi/releases), and the notes there say what changed.
The shell and the dotfiles are updated only when that cannot touch changes of yours.

### Uninstalling

```sh
kasumi uninstall
```

It shows what it will take back and asks first. The screen offers two ways: take kasumi off
and keep the rest (the packages, the dotfiles), or put the whole system back the way it was
before kasumi: your old configs, services, the previous display manager and, if you say so,
the packages kasumi installed. Nothing of yours is deleted. `kasumi restore --all` does the
second without the screen.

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
> manager installed, and read [If something goes wrong](https://github.com/Sam1624/kasumi/wiki/Login-screen#if-something-goes-wrong) first.

The installer sets it up if you tick it. How to try it in a window first, install it by hand,
add backgrounds and pick a theme: **[Login screen](https://github.com/Sam1624/kasumi/wiki/Login-screen)** in the wiki.

## Documentation

The rest is in the **[wiki](https://github.com/Sam1624/kasumi/wiki)**:

| | |
| --- | --- |
| [Launcher](https://github.com/Sam1624/kasumi/wiki/Launcher) · [Settings window](https://github.com/Sam1624/kasumi/wiki/Settings-window) · [Controls](https://github.com/Sam1624/kasumi/wiki/Controls) | using kasumi day to day |
| [Configuration](https://github.com/Sam1624/kasumi/wiki/Configuration) · [Hyprland](https://github.com/Sam1624/kasumi/wiki/Hyprland) · [IPC](https://github.com/Sam1624/kasumi/wiki/IPC) | your own settings, rules and binds |
| [Login screen](https://github.com/Sam1624/kasumi/wiki/Login-screen) · [Languages](https://github.com/Sam1624/kasumi/wiki/Languages) · [Installing by hand](https://github.com/Sam1624/kasumi/wiki/Installing-by-hand) | setting things up yourself |
| [Questions](https://github.com/Sam1624/kasumi/wiki/FAQ) · [Development](https://github.com/Sam1624/kasumi/wiki/Development) | answers, and how the code is laid out |

## Credits

- [Quickshell](https://quickshell.org) — the framework
- [wallust](https://codeberg.org/explosion-mental/wallust) — wallpaper colours
- [wttr.in](https://wttr.in) — weather, [LRCLIB](https://lrclib.net) — synced lyrics
- [cava](https://github.com/karlstav/cava) — spectrum
- The mouse battery protocol is based on Wireless-Device-Battery-Monitor

## License

[MIT](LICENSE)
