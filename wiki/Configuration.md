# Configuration

Everything meant to be tweaked lives in [`config/Config.qml`](../config/Config.qml); most of it
can be changed in the [settings window](Settings-window.md).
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
| `weatherEnabled`, `lyricsEnabled` | the only requests kasumi makes: weather from wttr.in, lyrics from LRCLIB |
| `barScreen` | monitor with the bar and the frame (empty = every monitor) |
| `dashboardElement` | bar element the dashboard opens from on hover (empty = only with a key) |
| `bindsFile` | Hyprland binds file for the cheatsheet (`hl.bind(...)` format; empty = `hypr/modules/binds.lua` or `hyprland.lua`) |
| `screenshotDir` | where screenshots are saved |
| `useBuiltinLock`, `lockPamConfig` | built-in lock screen and its PAM service |
| `language` | UI language (empty = system locale) |
| `launcherLinks`, `searchUrl` | links tab of the launcher and the web search |
| `terminal` | terminal for `>` commands run with `Shift + Enter` |

Colours and sizes are in [`theme/Theme.qml`](../theme/Theme.qml).
