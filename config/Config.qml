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
    property var logoutCommand: ["hyprctl", "dispatch", "exit"]

    // ── Agent indicator (hypruse) ──
    // Seconds the indicator stays visible after the agent's last action
    property int agentActiveWindowSec: 30

    // ── Volume / brightness OSD ──
    property bool osdEnabled: true
    property int osdTimeout: 1400
    // Also show the OSD for Caps/Num Lock and keyboard layout changes
    property bool osdLockKeys: true
    property bool osdLayout: true

    // ── config/user.json overrides ──
    function expand(v) {
        if (typeof v === "string" && v.startsWith("~/"))
            return home + v.substring(1);
        if (Array.isArray(v))
            return v.map(expand);
        return v;
    }

    function applyUser(raw) {
        if (!raw)
            return;
        try {
            const data = JSON.parse(raw);
            for (const key in data) {
                if (key === "home" || key.startsWith("_"))
                    continue;
                if (root.hasOwnProperty(key))
                    root[key] = expand(data[key]);
                else
                    console.warn("Config: unknown key in user.json:", key);
            }
        } catch (e) {
            console.warn("Config: failed to parse user.json:", e);
        }
    }

    FileView {
        path: Quickshell.shellDir + "/config/user.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.applyUser(text())
    }
}
