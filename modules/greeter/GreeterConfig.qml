pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services

// Login screen settings and what was picked on the login screen itself.
//
// config.json in the data folder belongs to the user who installed the greeter
// and is changed by scripts/greeter.sh and by the running shell. The greeter
// cannot write there, so choices made on the login screen go to its own state
// file and win until the same setting is changed in config.json.
Singleton {
    id: root

    readonly property string dataDir: Quickshell.env("KASUMI_GREETER_DATA") || "/var/lib/kasumi-greeter"
    readonly property string thumbsDir: Quickshell.env("KASUMI_GREETER_THUMBS") || ""

    property var conf: ({})
    // { user, sessions: { login: session id }, picks: { key: { value, seen } } }
    property var memory: ({})
    property bool ready: false

    readonly property string theme: pick("theme", "auto")
    // Path inside the data folder or absolute. Empty = the scene of the theme.
    readonly property string background: pick("background", "")
    readonly property string language: pick("language", "")
    readonly property real dim: number("dim", 0.35)
    readonly property real blur: number("blur", 0)
    readonly property real videoSpeed: number("videoSpeed", 1)
    readonly property string defaultUser: conf.defaultUser || ""
    readonly property string defaultSession: conf.defaultSession || "hyprland-uwsm"

    // `greeter.sh preview FILE`
    readonly property string previewBackground: Quickshell.env("KASUMI_GREETER_BACKGROUND") || ""
    readonly property string backgroundPath: !picked("background") && previewBackground !== "" ? previewBackground : resolve(background)
    readonly property string kind: kindOf(backgroundPath)

    function kindOf(p) {
        if (p === "")
            return "";
        const ext = p.split(".").pop().toLowerCase();
        if (["mp4", "webm", "mkv", "mov", "m4v", "avi"].includes(ext))
            return "video";
        return ext === "gif" ? "animated" : "image";
    }

    function resolve(p) {
        return !p || p.startsWith("/") ? p : dataDir + "/" + p;
    }

    function fileUrl(p) {
        return p ? "file://" + p.split("/").map(encodeURIComponent).join("/") : "";
    }

    function number(key, def) {
        return typeof conf[key] === "number" ? conf[key] : def;
    }

    // Changes whenever the setting is changed outside the login screen
    function mark(key) {
        return (conf[key] ?? "") + "@" + ((conf._changed || {})[key] ?? "");
    }

    function picked(key) {
        const p = (memory.picks || {})[key];
        return p !== undefined && p.seen === mark(key);
    }

    function pick(key, def) {
        if (picked(key))
            return memory.picks[key].value;
        return typeof conf[key] === "string" ? conf[key] : def;
    }

    function choose(key, value) {
        const picks = Object.assign({}, memory.picks);
        picks[key] = {
            value: value,
            seen: mark(key)
        };
        remember({
            picks: picks
        });
    }

    function remember(changes) {
        memory = Object.assign({}, memory, changes);
        if (stateFile.path !== "")
            stateFile.setText(JSON.stringify(memory));
    }

    function parse(view) {
        try {
            return JSON.parse(view.text()) || {};
        } catch (e) {
            console.warn("GreeterConfig: failed to parse", view.path, e);
            return {};
        }
    }

    function applyLanguage() {
        if (Persist.loaded && language !== "" && language !== I18n.language)
            I18n.setLanguage(language);
    }

    onLanguageChanged: applyLanguage()
    Connections {
        target: Persist
        function onReady() {
            root.applyLanguage();
        }
    }

    FileView {
        id: configFile
        path: root.dataDir + "/config.json"
        blockLoading: true
        onLoaded: {
            root.conf = root.parse(configFile);
            if (root.conf.avatar)
                Config.avatarPath = root.resolve(root.conf.avatar);
        }
    }

    FileView {
        id: stateFile
        path: Quickshell.env("KASUMI_GREETER_STATE") || ""
        blockLoading: true
        blockWrites: true
        printErrors: false
        onLoaded: {
            root.memory = root.parse(stateFile);
            root.ready = true;
        }
        onLoadFailed: root.ready = true
        Component.onCompleted: if (path === "")
            root.ready = true
    }
}
