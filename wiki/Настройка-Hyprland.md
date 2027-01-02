# Настройка Hyprland

## Hyprland

Панели анимируются самим Quickshell, поэтому анимацию слоёв для них лучше
выключить, иначе Hyprland накладывает на выезд своё затухание:

```lua
hl.layer_rule({
	name = "quickshell-no-anim",
	match = { namespace = "^qs-.*" },
	no_anim = true,
})
```

Окну настроек нужны своё правило и клавиши:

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

Параметры Hyprland, изменённые там (Окна, Клавиатура, Мышь, Экран), применяются через
`hyprctl eval` и записываются в `~/.config/hypr/kasumi-settings.lua`. Подключите его в
самом конце `hyprland.lua`, чтобы они переживали перезагрузку (установщик добавляет эту строку):

```lua
pcall(dofile, os.getenv("HOME") .. "/.config/hypr/kasumi-settings.lua")
```

Кнопка сброса у такого параметра убирает его из файла и перезагружает Hyprland.
Для этих параметров нужен Lua-конфиг (`hyprland.lua`).
