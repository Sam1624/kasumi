# Launcher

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
