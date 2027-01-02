pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Hyprland binds for the cheatsheet. With the Lua config `hyprctl binds -j`
// does not show commands, so a config file is parsed: hl.bind(keys, action, opts).
// Config.bindsFile, or the first of `candidates` that exists.
Singleton {
    id: root

    property var binds: []      // [{ mods: ["SUPER","SHIFT"], key, action, detail, group }]
    readonly property var groups: {
        const order = [];
        const map = {};
        for (const b of binds) {
            if (!map[b.group]) {
                map[b.group] = [];
                order.push(b.group);
            }
            map[b.group].push(b);
        }
        return order.map(g => ({
                    name: g,
                    items: map[g]
                }));
    }

    readonly property string hypr: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/hypr"
    readonly property var candidates: Config.bindsFile !== "" ? [Config.bindsFile] : [hypr + "/modules/binds.lua", hypr + "/hyprland.lua"]
    property int tried: 0
    onCandidatesChanged: tried = 0

    function reload() {
        tried = 0;
        file.reload();
    }

    // Strip Lua "--" comments but keep "--" inside strings (e.g. "kitty --class")
    function stripComments(src) {
        let out = "";
        let i = 0, q = "";
        while (i < src.length) {
            const c = src[i];
            if (q) {
                out += c;
                if (c === "\\" && i + 1 < src.length) {
                    out += src[++i];
                } else if (c === q) {
                    q = "";
                }
                i++;
                continue;
            }
            if (c === '"' || c === "'") {
                q = c;
                out += c;
                i++;
                continue;
            }
            if (c === "-" && src[i + 1] === "-") {
                while (i < src.length && src[i] !== "\n")
                    i++;
                continue;
            }
            out += c;
            i++;
        }
        return out;
    }

    function splitArgs(s) {
        const out = [];
        let depth = 0, q = "", cur = "";
        for (let i = 0; i < s.length; i++) {
            const c = s[i];
            if (q) {
                cur += c;
                if (c === q)
                    q = "";
                continue;
            }
            if (c === '"' || c === "'") {
                q = c;
            } else if (c === "(" || c === "{" || c === "[") {
                depth++;
            } else if (c === ")" || c === "}" || c === "]") {
                depth--;
            } else if (c === "," && depth === 0) {
                out.push(cur.trim());
                cur = "";
                continue;
            }
            cur += c;
        }
        if (cur.trim() !== "")
            out.push(cur.trim());
        return out;
    }

    function evalExpr(expr, vars) {
        return expr.split("..").map(part => {
            const p = part.trim();
            const m = p.match(/^["'](.*)["']$/);
            if (m)
                return m[1];
            if (vars[p] !== undefined)
                return vars[p];
            return "{" + p + "}";
        }).join("");
    }

    function describe(action, vars) {
        const a = action.trim();
        let m;
        if ((m = a.match(/^hl\.dsp\.exec_cmd\(([\s\S]*)\)$/))) {
            const cmd = root.evalExpr(m[1], vars).trim();
            const known = [["qs ipc call launcher links", "links"], ["qs ipc call launcher", "launcher"], ["qs ipc call power", "power"], ["qs ipc call rightSide toggle", "notifications"], ["qs ipc call dashboard toggle", "dashboard"], ["qs ipc call binds toggle", "cheatsheet"], ["qs ipc call settings open tasks", "taskManager"], ["qs ipc call settings", "settings"], ["lock.sh", "lock"], ["hyprlock", "lock"], ["wpctl set-volume", "volume"], ["wpctl set-mute @DEFAULT_AUDIO_SOURCE@", "micMute"], ["wpctl set-mute", "mute"], ["brightnessctl", "brightness"], ["playerctl next", "next"], ["playerctl previous", "previous"], ["playerctl play-pause", "playPause"], ["flameshot", "screenshot"], ["uwsm stop", "logout"]];
            for (const k of known)
                if (cmd.indexOf(k[0]) >= 0)
                    return {
                        action: I18n.tr("binds.action." + k[1]),
                        detail: cmd
                    };
            let name = cmd.split(/\s+/)[0].split("/").pop().replace(/\.sh$/, "");
            const cls = cmd.match(/--class\s+(\S+)/);
            if (cls)
                name = cls[1].replace(/['"]/g, "");
            return {
                action: I18n.tr("binds.action.launch", {
                    name: name
                }),
                detail: cmd
            };
        }
        const table = [[/window\.close/, "close"], [/window\.float/, "float"], [/window\.fullscreen/, "fullscreen"], [/window\.pin/, "pin"], [/window\.drag/, "drag"], [/window\.resize/, "resize"], [/window\.swap\(\{\s*prev/, "swapPrev"], [/window\.swap/, "swap"], [/window\.move\(\{\s*workspace\s*=\s*"special/, "toScratchpad"], [/window\.move.*follow\s*=\s*true/, "moveFollow"], [/window\.move/, "move"], [/toggle_special/, "scratchpad"], [/focus\(\{\s*direction\s*=\s*"(\w+)"/, "focusDir"], [/focus\(\{\s*workspace/, "workspace"], [/layout\("togglesplit"/, "togglesplit"], [/layout\(/, "layout"], [/exit/, "exit"]];
        for (const t of table) {
            const mm = a.match(t[0]);
            if (mm) {
                let txt = I18n.tr("binds.action." + t[1]);
                if (t[1] === "focusDir" || t[1] === "layout") {
                    txt += ": ";
                    const arg = a.match(/\(\{?\s*(?:direction\s*=\s*)?"([^"]+)"/);
                    const dirKey = arg ? "binds.dir." + arg[1] : "";
                    txt += arg ? (I18n.tr(dirKey) !== dirKey ? I18n.tr(dirKey) : arg[1]) : "";
                }
                const ws = a.match(/workspace\s*=\s*"?([^",}\s]+)"?/);
                return {
                    action: txt,
                    detail: ws ? I18n.tr("binds.workspace", {
                        n: ws[1]
                    }) : a.replace(/^hl\.dsp\./, "")
                };
            }
        }
        return {
            action: a.replace(/^hl\.dsp\./, ""),
            detail: ""
        };
    }

    function parse(src) {
        const text = stripComments(src);
        const vars = {};
        const reLocal = /local\s+(\w+)\s*=\s*["']([^"']*)["']/g;
        let m;
        while ((m = reLocal.exec(text)) !== null)
            vars[m[1]] = m[2];

        const out = [];
        const seen = {};
        let idx = 0;
        while ((idx = text.indexOf("hl.bind(", idx)) >= 0) {
            let depth = 0, q = "", j = idx + 7;
            for (; j < text.length; j++) {
                const c = text[j];
                if (q) {
                    if (c === q)
                        q = "";
                    continue;
                }
                if (c === '"' || c === "'")
                    q = c;
                else if (c === "(")
                    depth++;
                else if (c === ")") {
                    depth--;
                    if (depth === 0)
                        break;
                }
            }
            const args = splitArgs(text.substring(idx + 8, j));
            idx = j;
            if (args.length < 2)
                continue;

            // Inside a "for i = 1, 10" loop the key depends on the loop variable
            let combo = evalExpr(args[0], vars).replace(/\{key\}|\{i\}/g, "1…0");
            const parts = combo.split("+").map(p => p.trim()).filter(p => p !== "");
            const key = parts.pop() || "";
            const mods = parts.map(p => p.toUpperCase());
            const d = describe(args[1], vars);
            const descOpt = args[2] ? args[2].match(/description\s*=\s*["']([^"']+)["']/) : null;
            const isMouse = /mouse/i.test(key);
            const group = isMouse ? I18n.tr("binds.group.mouse") : (mods.length === 0 ? (key.startsWith("XF86") ? I18n.tr("binds.group.media") : I18n.tr("binds.group.none")) : mods.join(" + "));
            const sig = mods.join("+") + "|" + key;
            if (seen[sig])
                continue;
            seen[sig] = true;
            out.push({
                mods: mods,
                key: key.replace(/^XF86/, "").replace(/^mouse_down$/, I18n.tr("binds.key.wheelDown")).replace(/^mouse_up$/, I18n.tr("binds.key.wheelUp")).replace(/^mouse:272$/, I18n.tr("binds.key.lmb")).replace(/^mouse:273$/, I18n.tr("binds.key.rmb")).replace(/^mouse:275$/, I18n.tr("binds.key.back")).replace(/^mouse:276$/, I18n.tr("binds.key.forward")),
                action: descOpt ? descOpt[1] : d.action,
                detail: d.detail,
                group: group
            });
        }
        const rank = g => g === "SUPER" ? 0 : (g.startsWith("SUPER") ? 1 : (g === I18n.tr("binds.group.media") ? 3 : (g === I18n.tr("binds.group.mouse") ? 4 : 2)));
        out.sort((a, b) => rank(a.group) - rank(b.group) || a.group.localeCompare(b.group));
        binds = out;
    }

    FileView {
        id: file
        path: root.candidates[Math.min(root.tried, root.candidates.length - 1)]
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoadFailed: {
            if (root.tried < root.candidates.length - 1) {
                root.tried++;
                // The new path is not read by itself after a failed load
                Qt.callLater(file.reload);
            } else
                root.binds = [];
        }
        onLoaded: root.parse(text())
    }

    Connections {
        target: I18n
        function onStringsChanged() {
            if (file.loaded)
                root.parse(file.text());
        }
    }
}
