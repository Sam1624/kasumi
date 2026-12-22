# Login screen themes

One JSON file per theme; the file name is the id used by `scripts/greeter.sh theme ID`.
Your own themes go to `/var/lib/kasumi-greeter/themes/` (no `sudo`), a file with the
same name replaces the built-in theme.

```json
{
    "name": "Tokyo Night",
    "layout": "split",
    "clock": "stack",
    "scene": "stars",
    "colors": {
        "background": "#1a1b26",
        "text": "#c0caf5",
        "muted": "#a9b1d6",
        "accent": "#7aa2f7",
        "accent2": "#bb9af7",
        "red": "#f7768e",
        "green": "#9ece6a",
        "yellow": "#e0af68"
    }
}
```

| Key | Values |
| --- | --- |
| `layout` | `center` — clock above the form, `side` — panel on the left, `split` — clock on the left, form on the right |
| `clock` | `bold`, `thin`, `stack` (minutes under hours) |
| `scene` | shown when no background is set: `mist`, `stars`, `fireflies`, `petals`, `snow`, `rain`, `none` |
| `colors` | any that are left out come from the default palette |

The palettes of Catppuccin, Tokyo Night, Nord, Rosé Pine, Gruvbox, Everforest, Dracula and
Kanagawa belong to their authors; Kasumi and Sakura are made for this project.
