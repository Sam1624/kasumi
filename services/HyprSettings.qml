pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Hyprland options and monitor rules changed from the settings window.
// A change is applied at once with `hyprctl eval` and kept in state.json;
// Config.hyprOverridesFile is regenerated from it, so it survives a reload
// once hyprland.lua loads that file last:
//   pcall(dofile, os.getenv("HOME") .. "/.config/hypr/kasumi-settings.lua")
Singleton {
    id: root

    property int watchers: 0

    // { "input:touchpad:natural_scroll": true, ... }
    readonly property var options: Persist.get("hypr.options", {})
    // { "eDP-1": { mode, position, scale, transform } }
    readonly property var monitorRules: Persist.get("hypr.monitors", {})

    // Current values as Hyprland reports them
    property var values: ({})
    property var monitors: []
    property string lastError: ""

    readonly property var known: ["general:gaps_in", "general:gaps_out", "general:border_size", "general:layout", "general:resize_on_border", "decoration:rounding", "decoration:active_opacity", "decoration:inactive_opacity", "decoration:dim_inactive", "decoration:blur:enabled", "decoration:blur:size", "decoration:blur:passes", "decoration:shadow:enabled", "animations:enabled", "misc:vrr", "input:kb_layout", "input:kb_variant", "input:kb_options", "input:repeat_rate", "input:repeat_delay", "input:numlock_by_default", "input:sensitivity", "input:accel_profile", "input:natural_scroll", "input:left_handed", "input:follow_mouse", "input:scroll_factor", "input:touchpad:natural_scroll", "input:touchpad:tap-to-click", "input:touchpad:disable_while_typing", "input:touchpad:scroll_factor", "input:touchpad:clickfinger_behavior", "input:touchpad:drag_lock", "cursor:hide_on_key_press", "cursor:inactive_timeout"]

    function value(opt, def) {
        return values[opt] !== undefined ? values[opt] : def;
    }

    function isSet(opt) {
        return options[opt] !== undefined;
    }

    function set(opt, v) {
        const o = Object.assign({}, options);
        o[opt] = v;
        Persist.set("hypr.options", o);
        const vals = Object.assign({}, values);
        vals[opt] = v;
        values = vals;
        const one = {};
        one[opt] = v;
        evaluate(configLua(one));
        writeFile();
    }

    function reset(opt) {
        if (!isSet(opt))
            return;
        const o = Object.assign({}, options);
        delete o[opt];
        Persist.set("hypr.options", o);
        writeFile();
        reloadLater.restart();
    }

    // rule: { mode, position, scale, transform }; apply now without keeping it
    function previewMonitor(name, rule) {
        evaluate(monitorLua(name, rule));
        refreshLater.restart();
    }

    function keepMonitor(name, rule) {
        const m = Object.assign({}, monitorRules);
        m[name] = rule;
        Persist.set("hypr.monitors", m);
        writeFile();
    }

    function resetMonitor(name) {
        if (monitorRules[name] === undefined)
            return;
        const m = Object.assign({}, monitorRules);
        delete m[name];
        Persist.set("hypr.monitors", m);
        writeFile();
        Quickshell.execDetached(["hyprctl", "reload"]);
        refreshLater.restart();
    }

    // Rule describing how a monitor runs right now
    function ruleOf(mon) {
        return {
            mode: mon.width + "x" + mon.height + "@" + Number(mon.refreshRate).toFixed(2),
            position: mon.x + "x" + mon.y,
            scale: String(Math.round(mon.scale * 1e6) / 1e6),
            transform: mon.transform
        };
    }

    // ── Lua ──
    function luaValue(v) {
        if (typeof v === "boolean")
            return v ? "true" : "false";
        if (typeof v === "number")
            return String(v);
        return "\"" + String(v).replace(/\\/g, "\\\\").replace(/"/g, "\\\"") + "\"";
    }

    function luaTable(obj, indent) {
        const pad = "    ".repeat(indent + 1);
        const parts = [];
        for (const k of Object.keys(obj).sort()) {
            const v = obj[k];
            const key = /^[A-Za-z_][A-Za-z0-9_]*$/.test(k) ? k : "[\"" + k + "\"]";
            parts.push(pad + key + " = " + (v !== null && typeof v === "object" ? luaTable(v, indent + 1) : luaValue(v)));
        }
        return "{\n" + parts.join(",\n") + "\n" + "    ".repeat(indent) + "}";
    }

    function configLua(map) {
        const tree = {};
        for (const opt in map) {
            const path = opt.split(":");
            let node = tree;
            for (let i = 0; i < path.length - 1; i++)
                node = node[path[i]] = node[path[i]] || {};
            node[path[path.length - 1]] = map[opt];
        }
        return "hl.config(" + luaTable(tree, 0) + ")";
    }

    function monitorLua(name, rule) {
        const r = {
            output: name
        };
        for (const k of ["mode", "position", "scale", "transform"])
            if (rule[k] !== undefined && rule[k] !== "")
                r[k] = rule[k];
        return "hl.monitor(" + luaTable(r, 0) + ")";
    }

    function fileText() {
        let s = "-- Generated by kasumi (Settings window). Changes made here are overwritten:\n" + "-- change these values in the settings window (qs ipc call settings open).\n" + "-- Loaded last from hyprland.lua:\n--   pcall(dofile, os.getenv(\"HOME\") .. \"/.config/hypr/kasumi-settings.lua\")\n\n";
        if (Object.keys(options).length > 0)
            s += configLua(options) + "\n\n";
        for (const name of Object.keys(monitorRules).sort())
            s += monitorLua(name, monitorRules[name]) + "\n\n";
        return s;
    }

    function writeFile() {
        overrides.setText(fileText());
    }

    function evaluate(code) {
        evalProc.command = ["hyprctl", "eval", code];
        evalProc.running = true;
    }

    // ── Reading ──
    function refresh() {
        if (!readProc.running)
            readProc.running = true;
        if (!monProc.running)
            monProc.running = true;
    }

    function parseValue(o) {
        if (o.bool !== undefined)
            return o.bool;
        if (o.int !== undefined)
            return o.int;
        if (o.float !== undefined)
            return Math.round(o.float * 1000) / 1000;
        if (o.css !== undefined)
            return parseInt(String(o.css).split(" ")[0]) || 0;
        if (o.str !== undefined)
            return o.str === "[[EMPTY]]" ? "" : o.str;
        return undefined;
    }

    FileView {
        id: overrides
        path: Config.hyprOverridesFile
        printErrors: false
        blockLoading: false
    }

    Process {
        id: evalProc
        stdout: StdioCollector {
            id: evalOut
        }
        onExited: code => {
            root.lastError = code === 0 ? "" : evalOut.text.trim().replace(/^error: /, "");
            if (code !== 0)
                console.warn("HyprSettings:", root.lastError);
        }
    }

    Process {
        id: readProc
        command: ["hyprctl", "-j", "--batch", root.known.map(o => "getoption " + o).join("; ")]
        stdout: StdioCollector {
            onStreamFinished: {
                const vals = {};
                for (const chunk of text.split(/\n\s*\n/)) {
                    const t = chunk.trim();
                    if (t === "" || t[0] !== "{")
                        continue;
                    try {
                        const o = JSON.parse(t);
                        const v = root.parseValue(o);
                        if (v !== undefined)
                            vals[o.option] = v;
                    } catch (e) {}
                }
                root.values = vals;
            }
        }
    }

    Process {
        id: monProc
        command: ["hyprctl", "-j", "monitors", "all"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.monitors = JSON.parse(text);
                } catch (e) {
                    root.monitors = [];
                }
            }
        }
    }

    Timer {
        id: reloadLater
        interval: 300
        onTriggered: {
            Quickshell.execDetached(["hyprctl", "reload", "config-only"]);
            refreshLater.restart();
        }
    }

    Timer {
        id: refreshLater
        interval: 700
        onTriggered: root.refresh()
    }

    Timer {
        interval: 5000
        running: root.watchers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
