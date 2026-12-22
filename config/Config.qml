pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// User settings: everything that is meant to be tweaked.
// Personal values (paths to your own images etc.) go into config/user.json,
// which is git-ignored and overrides any property below.
// See config/user.example.json.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")

    // Interface language: code of a file in i18n/ ("en", "ru"). Empty = system locale.
    // The choice made in Dashboard → Settings overrides this.
    property string language: ""

    // Name in the dashboard greeting. Empty = login name.
    property string displayName: ""

    // ── Overview ──
    // City for the weather. Empty = detected from IP. Example: "Tashkent"
    property string weatherLocation: ""
    // Avatar in the dashboard header and on the lock screen.
    // Empty = placeholder icon. Set your own in config/user.json.
    property string avatarPath: ""
    // Covers used when the player sends no artwork. Empty = placeholder.
    // Set your own in config/user.json, e.g. ["~/Pictures/cover1.png"]
    property var musicDefaultArts: []
    // "Month Year" title above the calendar
    property bool showMonthTitle: true

    // ── Quick settings ──
    // Night light colour temperature (hyprsunset), K
    property int nightTemp: 4000
    // Where screenshots are saved
    property string screenshotDir: home + "/Pictures/Screenshots"

    // Bar clock: 24-hour time and seconds
    property bool clock24h: true
    property bool clockSeconds: true

    // Live mini spectrum in the bar media pill (runs cava while music plays)
    property bool barSpectrum: true

    // Mirror tasks to a todo.txt file (empty = off),
    // e.g. home + "/Documents/todo.txt"
    property string todoTxtPath: ""

    // Hyprland binds file for the cheatsheet (qs ipc call binds toggle)
    property string bindsFile: home + "/.config/hypr/modules/binds.lua"

    // ── Session ──
    // Built-in lock screen (false = run lockCommand instead, e.g. hyprlock)
    property bool useBuiltinLock: true
    property var lockCommand: ["hyprlock"]
    // PAM service from /etc/pam.d used to check the password
    property string lockPamConfig: "login"
    // Lock screen background; empty = current wallpaper (detected automatically)
    property string lockWallpaper: ""
    // The old dispatcher syntax fails under the Lua config (0.55+), then the Lua one runs
    property var logoutCommand: ["sh", "-c", "hyprctl dispatch exit || hyprctl dispatch 'hl.dsp.exit()'"]

    // ── Agent indicator (hypruse) ──
    // Seconds the indicator stays visible after the agent's last action
    property int agentActiveWindowSec: 30

    // ── Launcher (qs ipc call launcher toggle) ──
    // Terminal for commands run with Shift+Enter and for terminal apps without uwsm
    property string terminal: "kitty"
    // %s is replaced by the search text
    property string searchUrl: "https://www.google.com/search?q=%s"
    // Links tab (qs ipc call launcher links); icon is a Nerd Font glyph
    property var launcherLinks: [
        {
            name: "Google",
            url: "https://www.google.com/",
            icon: "󰊭"
        },
        {
            name: "Gmail",
            url: "https://mail.google.com/",
            icon: "󰊫"
        },
        {
            name: "YouTube",
            url: "https://www.youtube.com/",
            icon: "󰗃"
        },
        {
            name: "GitHub",
            url: "https://github.com/",
            icon: "󰊤"
        },
        {
            name: "Reddit",
            url: "https://www.reddit.com/",
            icon: "󰑍"
        }
    ]

    // ── Notifications ──
    // How long a normal toast stays on screen, ms (low urgency: at most this)
    property int toastTimeout: 6000

    // ── Settings window (qs ipc call settings open) ──
    // Hyprland options changed in Settings are written here; hyprland.lua loads it last
    property string hyprOverridesFile: home + "/.config/hypr/kasumi-settings.lua"
    // wallust config edited by Settings → Appearance
    property string wallustConfig: home + "/.config/wallust/wallust.toml"
    // Wallpaper gallery folder
    property string wallpaperDir: home + "/Wallpapers/Pictures"
    // Command that sets a wallpaper, %s = image path. It is expected to run
    // wallust itself (skwd-wall does); e.g. ["swww", "img", "%s"] otherwise
    property var wallpaperCommand: ["skwd-helm", "apply", "%s"]
    // Run wallust after wallpaperCommand (for daemons that do not)
    property bool wallustAfterWallpaper: false

    // ── Volume / brightness OSD ──
    property bool osdEnabled: true
    property int osdTimeout: 1400
    // Also show the OSD for Caps/Num Lock and keyboard layout changes
    property bool osdLockKeys: true
    property bool osdLayout: true

    // ── config/user.json overrides ──
    readonly property string userFile: Quickshell.shellDir + "/config/user.json"
    // Parsed user.json as written on disk, and the built-in value of every key
    // it overrides (to reset a key without restarting)
    property var user: ({})
    property var defaults: ({})

    function expand(v) {
        if (typeof v === "string" && v.startsWith("~/"))
            return home + v.substring(1);
        if (Array.isArray(v))
            return v.map(expand);
        return v;
    }

    // Inverse of expand() for paths, so user.json stays portable
    function contract(v) {
        if (typeof v === "string" && v.startsWith(home + "/"))
            return "~" + v.substring(home.length);
        if (Array.isArray(v))
            return v.map(contract);
        return v;
    }

    function applyUser(raw) {
        if (!raw)
            return;
        try {
            const data = JSON.parse(raw);
            const defs = Object.assign({}, defaults);
            for (const key in data) {
                if (key === "home" || key.startsWith("_"))
                    continue;
                if (root.hasOwnProperty(key)) {
                    if (!(key in defs))
                        defs[key] = root[key];
                    root[key] = expand(data[key]);
                } else
                    console.warn("Config: unknown key in user.json:", key);
            }
            // Keys removed from the file go back to their built-in value
            for (const key in user) {
                if (!(key in data) && key in defs)
                    root[key] = defs[key];
            }
            defaults = defs;
            user = data;
        } catch (e) {
            console.warn("Config: failed to parse user.json:", e);
        }
    }

    // Change a setting now and keep it in user.json
    function set(key, value) {
        if (!root.hasOwnProperty(key) || key === "home")
            return;
        if (!(key in defaults)) {
            const defs = Object.assign({}, defaults);
            defs[key] = root[key];
            defaults = defs;
        }
        root[key] = value;
        const data = Object.assign({}, user);
        data[key] = contract(value);
        save(data);
    }

    function reset(key) {
        if (!(key in user))
            return;
        if (key in defaults)
            root[key] = defaults[key];
        const data = Object.assign({}, user);
        delete data[key];
        save(data);
    }

    function isSet(key) {
        return key in user;
    }

    function save(data) {
        user = data;
        file.setText(JSON.stringify(data, null, 4) + "\n");
    }

    FileView {
        id: file
        path: root.userFile
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.applyUser(text())
    }
}
