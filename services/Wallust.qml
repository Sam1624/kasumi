pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// wallust settings (the top-level keys of wallust.toml) and palette rebuilds.
// Only the edited key's line changes: templates and comments stay as they are.
Singleton {
    id: root

    // { backend, color_space, palette, check_contrast, saturation, threshold, ... }
    property var conf: ({})
    property string raw: ""
    property bool loaded: false
    property bool running: false
    property string lastError: ""

    readonly property var backends: ["fastresize", "resized", "full", "thumb", "wal", "kmeans"]
    readonly property var colorSpaces: ["lch", "lchmixed", "lchansi", "lab", "labmixed", "salience"]
    readonly property var palettes: ["dark", "dark16", "darkcomp", "darkcomp16", "harddark", "harddark16", "harddarkcomp", "harddarkcomp16", "softdark", "softdark16", "softdarkcomp", "softdarkcomp16", "ansidark", "ansidark16", "saliencedark", "saliencedark16", "saliencedarkbalanced", "saliencedarkdistributed", "saliencedarklow", "light", "light16", "lightcomp", "lightcomp16", "softlight", "softlight16", "softlightcomp", "softlightcomp16", "saliencelight", "saliencelight16", "saliencelightbalanced", "saliencelightdistributed", "saliencelightlow"]
    readonly property var fallbacks: ["interpolate", "complementary"]

    function get(key, def) {
        return conf[key] !== undefined ? conf[key] : def;
    }

    function parseValue(v) {
        v = v.trim();
        if (v.startsWith("\"") || v.startsWith("'"))
            return v.substring(1, v.length - 1);
        if (v === "true" || v === "false")
            return v === "true";
        const n = Number(v);
        return isNaN(n) ? v : n;
    }

    function parse(text) {
        const out = {};
        for (const line of text.split("\n")) {
            if (/^\s*\[/.test(line))
                break;
            const m = line.match(/^\s*([A-Za-z_]+)\s*=\s*("[^"]*"|'[^']*'|[^#]+?)\s*(#.*)?$/);
            if (m)
                out[m[1]] = parseValue(m[2]);
        }
        return out;
    }

    function tomlValue(v) {
        if (typeof v === "boolean" || typeof v === "number")
            return String(v);
        return "\"" + String(v) + "\"";
    }

    // value === undefined removes the key
    function set(key, value) {
        const lines = raw.split("\n");
        let section = lines.findIndex(l => /^\s*\[/.test(l));
        if (section < 0)
            section = lines.length;
        const re = new RegExp("^\\s*" + key + "\\s*=");
        const at = lines.slice(0, section).findIndex(l => re.test(l));
        if (value === undefined) {
            if (at >= 0)
                lines.splice(at, 1);
        } else if (at >= 0) {
            lines[at] = key + " = " + tomlValue(value);
        } else {
            // After the last top-level key, so it stays out of the tables
            let last = -1;
            for (let i = 0; i < section; i++)
                if (/^\s*[A-Za-z_]+\s*=/.test(lines[i]))
                    last = i;
            lines.splice(last + 1, 0, key + " = " + tomlValue(value));
        }
        raw = lines.join("\n");
        conf = parse(raw);
        file.setText(raw);
        regenLater.restart();
    }

    // Rebuild the palette (and every template) from the current wallpaper
    function regenerate() {
        if (Wallpaper.path === "" || proc.running)
            return;
        lastError = "";
        running = true;
        const args = ["wallust", "run", "-C", Config.wallustConfig];
        if (conf.threshold === undefined)
            args.push("--dynamic-threshold");
        args.push(Wallpaper.path);
        proc.command = args;
        proc.running = true;
    }

    Timer {
        id: regenLater
        interval: 600
        onTriggered: root.regenerate()
    }

    Process {
        id: proc
        stderr: StdioCollector {
            id: err
        }
        onExited: code => {
            root.running = false;
            if (code !== 0)
                root.lastError = err.text.trim().split("\n").pop() || ("wallust: " + code);
            else
                Quickshell.execDetached(["sh", "-c", "pkill -USR2 cava || true"]);
        }
    }

    FileView {
        id: file
        path: Config.wallustConfig
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            root.raw = text();
            root.conf = root.parse(root.raw);
            root.loaded = true;
        }
    }
}
