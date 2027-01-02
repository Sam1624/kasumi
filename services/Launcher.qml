pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.state

// Search for the launcher: applications, open windows, links, a calculator,
// shell commands (">cmd") and a web search. results() ranks, activate() runs.
// Item: { kind, key, title, subtitle, icon, glyph, hl: [indices of title], data }
Singleton {
    id: root

    readonly property bool uwsm: !!Quickshell.env("UWSM_FINALIZE_VARNAMES")

    readonly property var apps: DesktopEntries.applications.values.filter(e => !e.noDisplay && !(Demo.active && Demo.hidesApp(e))).sort((a, b) => a.name.localeCompare(b.name))

    // { desktop id: [launch count, last launch in seconds] }
    readonly property var usage: Persist.get("launcher.usage", {})

    // ── Matching ──
    // Text typed in the other keyboard layout still finds the app: "ашкуащч" → firefox
    readonly property string ruKeys: "йцукенгшщзхъфывапролджэячсмитьбю.ё"
    readonly property string enKeys: "qwertyuiop[]asdfghjkl;'zxcvbnm,./`"

    function swapLayout(s, from, to) {
        let out = "";
        for (const c of s) {
            const i = from.indexOf(c);
            out += i >= 0 ? to[i] : c;
        }
        return out;
    }

    function variants(q) {
        const list = [q, swapLayout(q, ruKeys, enKeys), swapLayout(q, enKeys, ruKeys)];
        return list.filter((v, i) => list.indexOf(v) === i);
    }

    function isBoundary(t, i) {
        return i === 0 || " -_./".indexOf(t[i - 1]) >= 0;
    }

    // { score, hl } or null. fuzzy: letters in order with gaps match too ("ffx" → Firefox)
    function matchOne(text, q, fuzzy) {
        const t = (text || "").toLowerCase();
        if (t === "")
            return null;
        const i = t.indexOf(q);
        if (i >= 0) {
            let s = 400 - i;
            if (i === 0)
                s = t.length === q.length ? 1000 : 800;
            else if (isBoundary(t, i))
                s = 600;
            const hl = [];
            for (let k = i; k < i + q.length; k++)
                hl.push(k);
            return {
                score: s - t.length * 0.5,
                hl: hl
            };
        }
        if (!fuzzy)
            return null;
        const hl = [];
        let j = 0, gaps = 0;
        for (let k = 0; k < t.length && j < q.length; k++) {
            if (t[k] !== q[j])
                continue;
            if (hl.length > 0)
                gaps += k - hl[hl.length - 1] - 1;
            hl.push(k);
            j++;
        }
        if (j < q.length)
            return null;
        const starts = hl.filter(k => isBoundary(t, k)).length;
        return {
            score: 200 + starts * 30 - gaps * 4 - hl[0],
            hl: hl
        };
    }

    // fields: [[text, weight, fuzzy, isTitle]]
    function match(fields, query) {
        let best = null;
        const vs = variants(query);
        for (let v = 0; v < vs.length; v++) {
            const q = vs[v];
            for (const f of fields) {
                // Letters-with-gaps only for the text as typed: in the other layout it matches noise
                const m = matchOne(f[0], q, f[2] && v === 0);
                if (!m)
                    continue;
                const s = m.score * f[1];
                if (!best || s > best.score)
                    best = {
                        score: s,
                        hl: f[3] ? m.hl : []
                    };
            }
        }
        return best;
    }

    function frecency(id) {
        const u = usage[id];
        if (!u)
            return 0;
        const days = (Date.now() / 1000 - u[1]) / 86400;
        return Math.log2(1 + u[0]) * 40 + Math.max(0, 30 - days * 3);
    }

    // ── Sources ──
    function appItem(e, m) {
        return {
            kind: "app",
            key: "app:" + e.id,
            title: e.name,
            subtitle: e.genericName || e.comment || "",
            icon: e.icon,
            glyph: "",
            hl: m ? m.hl : [],
            data: e,
            score: (m ? m.score : 0) + frecency(e.id)
        };
    }

    // kasumi's own windows: the settings and the task manager
    function shellResults(q) {
        const entries = [
            {
                page: "",
                title: I18n.tr("prefs.entry.settings"),
                words: I18n.tr("prefs.entry.settingsKeywords") + " kasumi settings",
                glyph: "\uDB81\uDC93"
            },
            {
                page: "tasks",
                title: I18n.tr("prefs.entry.tasks"),
                words: I18n.tr("prefs.entry.tasksKeywords") + " task manager",
                glyph: "\uDB80\uDD27"
            }
        ];
        const out = [];
        for (const e of entries) {
            const m = match([[e.title, 1, true, true], [e.words, 0.6, false, false]], q);
            if (m)
                out.push({
                    kind: "settings",
                    key: "settings:" + e.page,
                    title: e.title,
                    subtitle: I18n.tr("prefs.entry.subtitle"),
                    icon: "",
                    glyph: e.glyph,
                    hl: m.hl,
                    data: e.page,
                    score: m.score
                });
        }
        return out;
    }

    function appResults(q) {
        if (q === "") {
            const used = apps.filter(e => usage[e.id]).sort((a, b) => frecency(b.id) - frecency(a.id));
            const rest = apps.filter(e => !usage[e.id]);
            return used.concat(rest).map(e => appItem(e, null));
        }
        const out = [];
        for (const e of apps) {
            const exec = e.command && e.command.length > 0 ? e.command[0].split("/").pop() : "";
            const m = match([[e.name, 1, true, true], [e.genericName, 0.6, false, false], [(e.keywords || []).join(" "), 0.55, false, false], [exec, 0.5, false, false], [e.comment, 0.3, false, false]], q);
            if (m)
                out.push(appItem(e, m));
        }
        return out;
    }

    function windowClass(t) {
        const o = t.lastIpcObject || {};
        return o.class || o.initialClass || "";
    }

    function windowResults(q, penalty) {
        const out = [];
        // Demo mode: only the windows in view, titles of the rest stay private
        const shown = Hyprland.focusedWorkspace;
        for (const t of Hyprland.toplevels.values) {
            if (Demo.active && t.workspace !== shown)
                continue;
            const cls = windowClass(t);
            const entry = cls !== "" ? DesktopEntries.heuristicLookup(cls) : null;
            const name = entry ? entry.name : cls;
            const m = q === "" ? {
                score: 0,
                hl: []
            } : match([[t.title, 1, true, true], [name, 0.8, true, false]], q);
            if (!m)
                continue;
            out.push({
                kind: "window",
                key: "window:" + t.address,
                title: t.title || name,
                subtitle: name,
                icon: entry ? entry.icon : cls.toLowerCase(),
                glyph: "",
                hl: m.hl,
                data: t,
                workspace: t.workspace ? t.workspace.name : "",
                score: m.score - penalty
            });
        }
        return out;
    }

    function linkResults(q, penalty) {
        const out = [];
        for (const l of (Demo.active ? Demo.links : Config.launcherLinks)) {
            const m = q === "" ? {
                score: 0,
                hl: []
            } : match([[l.name, 1, true, true], [l.url, 0.5, false, false]], q);
            if (!m)
                continue;
            out.push({
                kind: "link",
                key: "link:" + l.url,
                title: l.name,
                subtitle: l.url.replace(/^https?:\/\//, "").replace(/\/$/, ""),
                icon: "",
                glyph: l.icon || "󰖟",
                hl: m.hl,
                data: l,
                score: m.score - penalty
            });
        }
        return out;
    }

    // ── Calculator ──
    readonly property var mathNames: ({
            pi: "Math.PI",
            e: "Math.E",
            sqrt: "Math.sqrt",
            cbrt: "Math.cbrt",
            abs: "Math.abs",
            round: "Math.round",
            floor: "Math.floor",
            ceil: "Math.ceil",
            exp: "Math.exp",
            ln: "Math.log",
            log: "Math.log10",
            sin: "Math.sin",
            cos: "Math.cos",
            tan: "Math.tan",
            asin: "Math.asin",
            acos: "Math.acos",
            atan: "Math.atan",
            pow: "Math.pow",
            min: "Math.min",
            max: "Math.max"
        })

    // Only numbers, operators and the names above get through, so the
    // expression handed to Function cannot be anything but arithmetic.
    function calculate(src) {
        const expr = src.trim().toLowerCase();
        if (expr === "")
            return null;
        // A comma is a decimal point unless functions take several arguments
        const hasNames = /[a-z]/.test(expr);
        const re = hasNames ? /\s*(\d+(?:\.\d+)?|\.\d+|[-+*/%^(),]|[a-z]+)\s*/y : /\s*(\d+(?:[.,]\d+)?|[.,]\d+|[-+*/%^()]|[a-z]+)\s*/y;
        let js = "", pos = 0, m;
        while (pos < expr.length) {
            re.lastIndex = pos;
            if (!(m = re.exec(expr)))
                return null;
            const tok = m[1];
            pos = re.lastIndex;
            if (/^[a-z]+$/.test(tok)) {
                if (!mathNames[tok])
                    return null;
                js += mathNames[tok];
            } else if (tok === "^") {
                js += "**";
            } else {
                js += /\d/.test(tok) ? tok.replace(",", ".") : tok;
            }
        }
        try {
            const v = new Function("return (" + js + ");")();
            if (typeof v !== "number" || !isFinite(v))
                return null;
            return String(Number(v.toPrecision(12)));
        } catch (e) {
            return null;
        }
    }

    function calcItem(q) {
        const explicit = q.startsWith("=");
        const expr = explicit ? q.substring(1) : q;
        // Without "=", only something that is clearly a calculation: "2+2", "sqrt(2)"
        if (!explicit && !(/\d/.test(expr) && /[-+*/^%(]/.test(expr.replace(/^-/, ""))))
            return null;
        const value = calculate(expr);
        if (value === null || (!explicit && value === expr.trim()))
            return null;
        return {
            kind: "calc",
            key: "calc",
            title: "= " + value,
            subtitle: expr.trim(),
            icon: "",
            glyph: "󰃬",
            hl: [],
            data: value,
            score: 5000
        };
    }

    // ── All together ──
    function results(query, mode) {
        const raw = query.trim();
        const q = raw.toLowerCase();
        let out;
        if (mode === "windows")
            out = windowResults(q, 0);
        else if (mode === "links")
            out = linkResults(q, 0);
        else if (raw.startsWith(">")) {
            const cmd = raw.substring(1).trim();
            return cmd === "" ? [] : [{
                    kind: "cmd",
                    key: "cmd",
                    title: cmd,
                    subtitle: "",
                    icon: "",
                    glyph: "󰆍",
                    hl: [],
                    data: cmd,
                    score: 0
                }];
        } else {
            out = appResults(q);
            if (q !== "") {
                const calc = calcItem(q);
                if (calc)
                    out.push(calc);
                out = out.concat(shellResults(q), windowResults(q, 120), linkResults(q, 80));
            }
        }
        if (q !== "")
            out.sort((a, b) => b.score - a.score);
        out = out.slice(0, 200);
        if (mode === "apps" && q.length >= 2 && !raw.startsWith("="))
            out.push({
                kind: "web",
                key: "web",
                title: raw,
                subtitle: Config.searchUrl.replace(/^https?:\/\/(www\.)?/, "").split("/")[0],
                icon: "",
                glyph: "󰖟",
                hl: [],
                data: raw,
                score: -1e9
            });
        return out;
    }

    // ── Running ──
    function launch(e) {
        const u = Object.assign({}, usage);
        u[e.id] = [((u[e.id] || [0])[0]) + 1, Math.floor(Date.now() / 1000)];
        Persist.set("launcher.usage", u);
        if (uwsm)
            Quickshell.execDetached(["uwsm", "app"].concat(e.runInTerminal ? ["-T"] : []).concat(["--", e.id + ".desktop"]));
        else if (e.runInTerminal)
            Quickshell.execDetached([Config.terminal, "-e"].concat(e.command));
        else
            e.execute();
    }

    function focusWindow(t) {
        const a = String(t.address).replace(/^0x/, "");
        // After a moment: Hyprland keeps window focus while the launcher holds the keyboard.
        // The old dispatcher syntax fails under the Lua config, then the Lua one runs.
        Quickshell.execDetached(["sh", "-c", "sleep 0.1; hyprctl dispatch focuswindow address:0x$1 >/dev/null || hyprctl dispatch \"hl.dsp.focus({ window = \\\"address:0x$1\\\" })\"", "sh", a]);
    }

    function runCommand(cmd, inTerminal) {
        if (inTerminal)
            Quickshell.execDetached([Config.terminal, "-e", "sh", "-c", cmd + "; echo; printf '[%s] ' \"$?\"; read -r _"]);
        else
            Quickshell.execDetached(["sh", "-c", cmd]);
    }

    // alt: Shift+Enter. Returns false if the launcher should stay open.
    function activate(item, alt) {
        switch (item.kind) {
        case "app":
            launch(item.data);
            break;
        case "window":
            focusWindow(item.data);
            break;
        case "link":
            Qt.openUrlExternally(item.data.url);
            break;
        case "web":
            Qt.openUrlExternally(Config.searchUrl.replace("%s", encodeURIComponent(item.data)));
            break;
        case "calc":
            Quickshell.clipboardText = item.data;
            break;
        case "cmd":
            runCommand(item.data, alt);
            break;
        case "settings":
            PopupState.openSettings(item.data || "");
            break;
        }
        return true;
    }
}
