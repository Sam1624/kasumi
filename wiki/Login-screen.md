# Login screen

kasumi has its own login screen, so it can replace SDDM, GDM and the like:

- a **video, GIF or image** as the background, or an animated scene drawn by the theme;
- **11 themes** with different palettes, layouts and clocks;
- theme, background and language are switched **right on the login screen**, and the shell
  starts in the language you picked.

![Login screen](../docs/screenshots/greeter.jpg)

![Background picker](../docs/screenshots/greeter-backgrounds.jpg)

The wallpapers in the screenshots are only an example and are not part of the repository.

It is a greeter for [greetd](https://sr.ht/~kennylevinsen/greetd/): greetd checks the password
through PAM and starts the session, Quickshell only draws the screen, inside a minimal Hyprland
of its own. No X11 involved.

> [!WARNING]
> This is new and replaces the program that lets you into the system. Keep your current display
> manager installed, and read [If something goes wrong](#if-something-goes-wrong) first.

## Try it

Runs in a window and changes nothing. The password is `demo`, `Esc` closes it:

```sh
cd ~/.config/quickshell
scripts/greeter.sh preview                      # gradient background
scripts/greeter.sh preview ~/Videos/night.mp4   # with your own file
```

## Install

Run the script as your normal user, it asks for `sudo` when needed. The
[installer](../README.md#installation) does steps 1–3 for you if you ticked the login screen there.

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

## If something goes wrong

- If the graphical part fails to start twice, a plain text login appears instead.
- If the screen stays black, press `Ctrl + Alt + F3`, log in and go back to the previous display manager:

  ```sh
  ~/.config/quickshell/scripts/greeter.sh disable
  sudo reboot
  ```

- Logs: `journalctl -b -t kasumi-greeter` (login screen), `journalctl -b -u greetd` (greetd),
  `journalctl -b -t kasumi-session` (start of the session).

## Background, theme and language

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

A theme is a small JSON file; how to make your own is in [greeter/themes/README.md](../greeter/themes/README.md).

**Language.** The language picked on the login screen becomes the language of the shell after login.
If you change it later in the dashboard, the login screen follows.

## Settings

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
