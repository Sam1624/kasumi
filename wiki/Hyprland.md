# Hyprland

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
