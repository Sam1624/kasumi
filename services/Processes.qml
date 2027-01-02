pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int watchers: 0
    property int count: 6
    property string sortBy: "cpu"          // "cpu" | "mem"
    property string filter: ""
    property var expanded: ({})

    property int interval: 3000
    // [{ pid, ppid, name, cpu, mem, state, rss (KiB), threads, user, cmd }]
    property var all: []

    readonly property var rows: {
        const key = sortBy === "mem" ? "mem" : "cpu";
        const byParent = {};
        for (const p of all) {
            (byParent[p.ppid] = byParent[p.ppid] || []).push(p);
        }
        const q = filter.trim().toLowerCase();
        let top = all.slice();
        if (q !== "")
            top = top.filter(p => p.name.toLowerCase().indexOf(q) >= 0 || String(p.pid) === q);
        top.sort((a, b) => b[key] - a[key]);
        const out = [];
        const addChildren = (p, depth) => {
            if (!expanded[p.pid])
                return;
            const kids = (byParent[p.pid] || []).slice().sort((a, b) => b[key] - a[key]);
            for (const k of kids) {
                if (out.length >= count)
                    return;
                out.push(Object.assign({
                    depth: depth,
                    children: (byParent[k.pid] || []).length
                }, k));
                addChildren(k, depth + 1);
            }
        };
        for (const p of top) {
            if (out.length >= count)
                break;
            out.push(Object.assign({
                depth: 0,
                children: (byParent[p.pid] || []).length
            }, p));
            addChildren(p, 1);
        }
        return out;
    }

    function toggleExpanded(pid) {
        const e = Object.assign({}, expanded);
        if (e[pid])
            delete e[pid];
        else
            e[pid] = true;
        expanded = e;
    }

    function kill(pid, sig) {
        // The made-up pids of demo mode belong to real processes
        if (Demo.active)
            return;
        Quickshell.execDetached(["kill", "-" + (sig || "TERM"), "" + pid]);
        refreshSoon.restart();
    }

    onWatchersChanged: if (watchers === 0) {
        filter = "";
        expanded = {};
    }

    // Two top samples 0.5 s apart: the second reflects current load rather
    // than the lifetime average ps reports. Parent PIDs come from ps.
    Process {
        id: proc
        command: ["sh", "-c", "LC_ALL=C top -b -n 2 -d 0.5 -w 256 | awk '/^ *PID/{n++; next} n==2 && $1 ~ /^[0-9]+$/ {printf \"%s\\t%s\\t%s\\t%s\\t\", $1, $9, $10, $8; for (i = 12; i <= NF; i++) printf \"%s \", $i; print \"\"}'; echo '@@ps@@'; LC_ALL=C ps -eo pid=,ppid=,rss=,nlwp=,user:32=,args="]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("@@ps@@");
                const info = {};
                for (const l of (parts[1] || "").trim().split("\n")) {
                    const m = l.match(/^\s*(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\S+)\s?(.*)$/);
                    if (m)
                        info[m[1]] = {
                            ppid: parseInt(m[2]),
                            rss: parseInt(m[3]),
                            threads: parseInt(m[4]),
                            user: m[5],
                            cmd: m[6]
                        };
                }
                const res = [];
                for (const line of parts[0].trim().split("\n")) {
                    const p = line.split("\t");
                    if (p.length < 5 || p[4].trim() === "top")
                        continue;
                    const i = info[p[0]] || {};
                    res.push({
                        pid: parseInt(p[0]),
                        ppid: i.ppid || 0,
                        name: p[4].trim(),
                        cpu: parseFloat(p[1].replace(",", ".")) || 0,
                        mem: parseFloat(p[2].replace(",", ".")) || 0,
                        state: p[3],
                        rss: i.rss || 0,
                        threads: i.threads || 1,
                        user: i.user || "",
                        cmd: i.cmd || p[4].trim()
                    });
                }
                // Demo mode: made-up processes instead of what really runs
                root.all = Demo.active ? Demo.processes : res;
            }
        }
    }

    Timer {
        interval: root.interval
        running: root.watchers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!proc.running)
            proc.running = true
    }

    Timer {
        id: refreshSoon
        interval: 600
        onTriggered: proc.running = true
    }
}
