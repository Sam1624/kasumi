# Questions

## Questions

**Several monitors?** The bar and the frame are drawn on every monitor, or only on the one
picked in Settings → Bar. Panels open on the monitor you are using (where the pointer was last,
or the focused one when opened with a key) and stay there while open. Every bar shows all
workspaces for now.

**A desktop PC, not a laptop?** Fine. Battery and brightness controls hide themselves when
there is nothing to show. GPU load is read through the kernel's AMD interface
(`gpu_busy_percent`); with Intel or NVIDIA graphics that ring stays empty.

**The dashboard opens when I only pass the clock.** Settings → Interface → dashboard element
*None*: then it opens only with a key, e.g.
`hl.bind("SUPER + A", hl.dsp.exec_cmd("qs ipc call dashboard toggle"))`. It can also open at a
fixed place instead of under its element.

**Keys and terminal?** Keys are plain Hyprland binds that call `qs ipc call …` (see [IPC](IPC.md));
the installer writes suggested ones, commented out, into `~/.config/hypr/kasumi.lua`. Launcher
commands run in kitty unless another terminal is picked in Settings → Launcher.

**Does wallust recolour other apps?** kasumi adds only its own template. Your terminal, GTK
apps or editor follow the wallpaper once you add wallust templates for them; the author's
[dotfiles](https://github.com/Sam1624/dotfiles) have ones for kitty and cava.

**Does it go online?** Only for the weather (wttr.in, with your city or a guess from your IP)
and synced lyrics (LRCLIB, with the name of the playing track). Settings → Interface → Internet
turns either off; then kasumi makes no requests at all.
