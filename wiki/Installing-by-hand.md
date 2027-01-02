# Installing by hand

This is for Arch Linux. On Ubuntu use the [installer](https://github.com/Sam1624/kasumi-installer): Hyprland and Quickshell come from PPAs there, and kasumi runs from its `ubuntu` branch.

1. Packages. On Arch `quickshell` is in `extra`, so an AUR helper is not needed for the
   required part:

   ```sh
   sudo pacman -Syu --needed quickshell hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk networkmanager upower pipewire wireplumber \
       pipewire-pulse pipewire-jack ttf-jetbrains-mono-nerd python curl git
   yay -S wallust        # optional: colours from the wallpaper
   ```

2. The config itself:

   ```sh
   # back up an existing config
   [ -d ~/.config/quickshell ] && mv ~/.config/quickshell ~/.config/quickshell.bak

   git clone --depth 1 https://github.com/Sam1624/kasumi ~/.config/quickshell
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

To update by hand: `git -C ~/.config/quickshell pull && qs ipc call shell restart`, and
`~/.config/quickshell/scripts/greeter.sh install` if you use the login screen.
`hyprlock` is needed only if the built-in lock screen is turned off.
