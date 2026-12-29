pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Wi‑Fi through nmcli, refreshed on `nmcli monitor` events instead of polling.
Singleton {
    id: root

    property bool enabled: false
    property string ssid: ""
    property int strength: 0

    readonly property bool connected: enabled && ssid !== ""
    readonly property string icon: {
        if (!enabled)
            return "󰤭";
        if (!connected)
            return "󰤯";
        if (strength >= 75)
            return "󰤨";
        if (strength >= 50)
            return "󰤥";
        if (strength >= 25)
            return "󰤢";
        return "󰤟";
    }
    readonly property string subtitle: !enabled ? I18n.tr("common.off") : (connected ? ssid : I18n.tr("wifi.disconnected"))

    property var networks: []        // [{ ssid, signal, secure, active, known }]
    property bool scanning: false
    property string connectingTo: ""
    property string lastError: ""
    property var knownNames: []

    function iconFor(signal) {
        if (signal >= 75)
            return "󰤨";
        if (signal >= 50)
            return "󰤥";
        if (signal >= 25)
            return "󰤢";
        return "󰤟";
    }

    function scan() {
        if (!enabled || listProc.running)
            return;
        scanning = true;
        listProc.running = true;
    }

    function connectTo(ssidName, password) {
        lastError = "";
        connectingTo = ssidName;
        const known = knownNames.indexOf(ssidName) >= 0;
        if (known && !password)
            connectProc.command = ["nmcli", "-w", "20", "connection", "up", "id", ssidName];
        else if (password)
            connectProc.command = ["nmcli", "-w", "20", "dev", "wifi", "connect", ssidName, "password", password];
        else
            connectProc.command = ["nmcli", "-w", "20", "dev", "wifi", "connect", ssidName];
        connectProc.running = true;
    }

    function disconnect() {
        if (ssid !== "")
            Quickshell.execDetached(["nmcli", "connection", "down", "id", ssid]);
    }

    function forget(ssidName) {
        Quickshell.execDetached(["nmcli", "connection", "delete", "id", ssidName]);
        knownNames = knownNames.filter(n => n !== ssidName);
        rescanSoon.restart();
    }

    // Split an nmcli -t line where ":" inside a value is escaped as "\:"
    function splitTerse(line) {
        const out = [];
        let cur = "";
        for (let i = 0; i < line.length; i++) {
            const c = line[i];
            if (c === "\\" && i + 1 < line.length) {
                cur += line[++i];
            } else if (c === ":") {
                out.push(cur);
                cur = "";
            } else {
                cur += c;
            }
        }
        out.push(cur);
        return out;
    }

    Process {
        id: listProc
        command: ["sh", "-c", "LANG=C nmcli -t -f NAME,TYPE connection show | grep ':802-11-wireless$'; echo '---'; LANG=C nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan auto"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("---");
                const known = (parts[0] || "").trim().split("\n").filter(l => l !== "").map(l => {
                    const f = root.splitTerse(l);
                    return f.slice(0, f.length - 1).join(":");
                });
                root.knownNames = known;
                const seen = {};
                const nets = [];
                for (const l of (parts[1] || "").trim().split("\n")) {
                    if (l === "")
                        continue;
                    const f = root.splitTerse(l);
                    const name = f.slice(3).join(":");
                    if (name === "")
                        continue;
                    const n = {
                        ssid: name,
                        signal: parseInt(f[1]) || 0,
                        secure: (f[2] || "") !== "" && f[2] !== "--",
                        active: f[0] === "*",
                        known: known.indexOf(name) >= 0
                    };
                    if (seen[name] !== undefined) {
                        const prev = nets[seen[name]];
                        if (n.active || (!prev.active && n.signal > prev.signal))
                            nets[seen[name]] = n;
                        continue;
                    }
                    seen[name] = nets.length;
                    nets.push(n);
                }
                nets.sort((a, b) => (b.active - a.active) || (b.known - a.known) || (b.signal - a.signal));
                root.networks = nets;
                root.scanning = false;
            }
        }
        onExited: root.scanning = false
    }

    Process {
        id: connectProc
        stderr: StdioCollector {
            id: connectErr
        }
        onExited: code => {
            if (code !== 0) {
                const msg = connectErr.text.trim();
                root.lastError = msg.indexOf("Secrets were required") >= 0 || msg.indexOf("802-11-wireless-security") >= 0 ? I18n.tr("wifi.wrongPassword") : (msg.replace(/^Error: /, "") || I18n.tr("wifi.connectFailed"));
            }
            root.connectingTo = "";
            root.refresh();
            rescanSoon.restart();
        }
    }

    Timer {
        id: rescanSoon
        interval: 1200
        onTriggered: root.scan()
    }

    function refresh() {
        if (!stateProc.running)
            stateProc.running = true;
        else
            refreshAgain.restart();
    }

    function setEnabled(on) {
        enabled = on;
        if (!on)
            ssid = "";
        Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"]);
    }

    function toggle() {
        setEnabled(!enabled);
    }

    Process {
        id: stateProc
        command: ["sh", "-c", "LANG=C nmcli radio wifi; LANG=C nmcli -t -f ACTIVE,SIGNAL,SSID dev wifi 2>/dev/null | grep '^yes' | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                root.enabled = lines[0].trim() === "enabled";
                if (root.enabled && lines.length > 1) {
                    const parts = lines[1].split(":");
                    root.strength = parseInt(parts[1]) || 0;
                    root.ssid = parts.slice(2).join(":").replace(/\\:/g, ":");
                } else {
                    root.ssid = "";
                    root.strength = 0;
                }
            }
        }
    }

    // pdeathsig: dies with quickshell instead of outliving a killed instance
    Process {
        running: true
        command: ["setpriv", "--pdeathsig", "KILL", "--", "nmcli", "monitor"]
        stdout: SplitParser {
            onRead: debounce.restart()
        }
    }

    Timer {
        id: debounce
        interval: 400
        onTriggered: root.refresh()
    }

    Timer {
        id: refreshAgain
        interval: 300
        onTriggered: root.refresh()
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
