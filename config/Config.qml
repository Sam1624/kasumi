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
    // The only requests to the internet: weather from wttr.in and lyrics from
    // LRCLIB. Turn them off for an offline or private setup.
    property bool weatherEnabled: true
    property bool lyricsEnabled: true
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

    // Top bar: which elements sit in each section, in order (ids from
    // modules/bar/elements.js), how they are drawn ("pills", "islands",
    // "outline", "flat") and "full" or "compact" size
    // Monitor with the bar and the screen frame, by name (see hyprctl
    // monitors); empty = every monitor
    property string barScreen: ""
    property var barLeft: ["workspaces", "temp", "ram", "cpu"]
    property var barCenter: ["clock"]
    property var barRight: ["agent", "tray", "status", "notifications", "volume", "layout", "mouse", "battery"]
    property string barStyle: "pills"
    property string barSize: "full"
    // Colour of bar icons ("accent" or "text"), tooltips on bar elements,
    // the date sliding out of the clock under the pointer
    property string barIconColor: "accent"
    property bool barTooltips: true
    property bool clockDateOnHover: true
    // The dashboard opens on hover over this bar element ("" for none) and
    // drops down under it, or at a fixed place: "element", "center",
    // "left" or "right"
    property string dashboardElement: "clock"
    property string dashboardPosition: "element"

    // Workspace icons: "animals", "apps", "arabic", "roman", "japanese",
    // "dots"; workspaceIconOrder maps a pack to the order of its icons
    property string workspaceIcons: "animals"
    property var workspaceIconOrder: ({})
    // Workspaces 1..N stay in the bar even while empty (0: only those that
    // exist); the wheel over them switches workspaces
    property int workspaceMinCount: 0
    property bool workspaceScroll: true

    // Shell font: family ("" = the built-in one), base size in px and weight
    // of ordinary text ("normal", "medium", "bold")
    property string fontFamily: ""
    property int fontSize: 14
    property string fontWeight: "normal"

    // Tray in the bar: shown at all, how its icons are coloured ("mono": the
    // bar's text colour, "accent", "color": as the apps draw them) and the
    // ids of apps left out (kasumi has its own Wi-Fi and Bluetooth pages)
    property bool trayShown: true
    property string trayStyle: "mono"
    property var trayHidden: ["nm-applet", "blueman"]

    // Mirror tasks to a todo.txt file (empty = off),
    // e.g. home + "/Documents/todo.txt"
    property string todoTxtPath: ""

    // Hyprland binds file for the cheatsheet (qs ipc call binds toggle).
    // Empty: hypr/modules/binds.lua if there is one, else hyprland.lua
    property string bindsFile: ""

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

    // ── Glass ──
    // Frosted, see-through cards and panels tinted with the wallust colours
    property bool glass: true
    // Tint over the glass of the bar, frame and panels, and of desktop widgets
    property real glassTint: 0.78
    property real glassWidgetTint: 0.55
    // Blur radius (px), saturation and brightness of the frosted wallpaper
    property real glassBlur: 32
    property real glassSaturation: 0.2
    property real glassBrightness: 0
    // Light sheen across the top of desktop widgets
    property bool glassHighlight: true
    // Panels blur the windows behind them through Hyprland instead of
    // frosting the wallpaper (they fade into the frame's frost where they meet it)
    property bool glassLiveBlur: false
    // Seconds after a wallpaper change before the glass is redrawn, so the
    // wallpaper's own transition has finished
    property real glassRedrawDelay: 1

    // ── Desktop widgets ──
    // Drag a widget to move it, drag its corner to resize it; spots and
    // sizes are kept in the state file.
    property bool desktopWidgets: true
    // Options of each widget: { "<id>": { "<option>": value } }; see
    // modules/desktop/widgets.js for the options and their defaults
    property var widgetOptions: ({})
    property bool widgetBigClock: true
    property bool widgetClock: false
    property bool widgetAnalogClock: false
    property bool widgetStats: true
    property bool widgetBars: false
    property bool widgetMusic: true
    property bool widgetLyrics: true
    property bool widgetVisualizer: false
    property bool widgetTodo: false
    property bool widgetWeather: false
    property bool widgetCalendar: true
    property bool widgetProgress: false
    property bool widgetPomodoro: false
    property bool widgetFetch: false
    property bool widgetGreeting: false
    property bool widgetNetwork: false
    property bool widgetBattery: false
    property bool widgetNote: false
    property bool widgetCountdown: false
    property bool widgetSky: false
    property bool widgetPhoto: false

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
