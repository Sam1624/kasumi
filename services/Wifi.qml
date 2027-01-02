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
    // Saved profiles by SSID: { ssid: [uuid, ...] }. A profile's name need
    // not be its SSID ("Home 1"), so profiles are addressed by UUID.
    property var profiles: ({})

    function iconFor(signal) {
        if (signal >= 75)
            return "󰤨";
        if (signal >= 50)
            return "󰤥";
        if (signal >= 25)
            return "󰤢";
        return "󰤟";
    }

    // Demo mode: made-up networks, and nmcli is left alone
    function applyDemo() {
        enabled = true;
        ssid = Demo.wifiName;
        strength = Demo.wifiStrength;
        networks = Demo.wifiNetworks;
        knownNames = Demo.wifiNetworks.filter(n => n.known).map(n => n.ssid);
        profiles = ({});
        scanning = false;
        connectingTo = "";
        lastError = "";
    }

    Connections {
        target: Demo
        function onActiveChanged() {
            if (Demo.active) {
                root.applyDemo();
            } else {
                root.refresh();
                root.scan();
            }
        }
    }
    Component.onCompleted: if (Demo.active)
        applyDemo()

    function scan() {
        if (Demo.active)
            return;
        if (!enabled || listProc.running)
            return;
        scanning = true;
        listProc.running = true;
    }

    function connectTo(ssidName, password) {
        if (Demo.active)
            return;
        lastError = "";
        connectingTo = ssidName;
        const uuids = profiles[ssidName] || [];
        if (uuids.length > 0 && !password)
            connectProc.command = ["nmcli", "-w", "20", "connection", "up", "uuid", uuids[0]];
        else if (password)
            connectProc.command = ["nmcli", "-w", "20", "dev", "wifi", "connect", ssidName, "password", password];
        else
            connectProc.command = ["nmcli", "-w", "20", "dev", "wifi", "connect", ssidName];
        connectProc.running = true;
    }

    // The active Wi-Fi profile, whatever it is called
    function disconnect() {
        if (ssid !== "" && !Demo.active)
            Quickshell.execDetached(["sh", "-c", "u=$(LANG=C nmcli -t -f UUID,TYPE connection show --active | grep ':802-11-wireless$' | head -n1 | cut -d: -f1); [ -n \"$u\" ] && nmcli connection down uuid \"$u\""]);
    }

    // Every saved profile of this network
    function forget(ssidName) {
        if (Demo.active)
            return;
        const uuids = profiles[ssidName] || [];
        if (uuids.length > 0)
            Quickshell.execDetached(["nmcli", "connection", "delete"].concat(uuids.reduce((a, u) => a.concat(["uuid", u]), [])));
        knownNames = knownNames.filter(n => n !== ssidName);
        const left = Object.assign({}, profiles);
        delete left[ssidName];
        profiles = left;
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
        // Saved Wi-Fi profiles as "connection.uuid:<uuid>" / "802-11-wireless.ssid:<ssid>"
        // pairs, then the networks in range
        command: ["sh", "-c", "u=$(LANG=C nmcli -t -f UUID,TYPE connection show | grep ':802-11-wireless$' | cut -d: -f1); [ -n \"$u\" ] && LANG=C nmcli -t -f connection.uuid,802-11-wireless.ssid connection show $u; echo '@@kasumi-wifi@@'; LANG=C nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan auto"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (Demo.active)
                    return;
                const parts = text.split("@@kasumi-wifi@@");
                const profiles = {};
                let uuid = "";
                for (const l of (parts[0] || "").split("\n")) {
                    const i = l.indexOf(":");
                    const key = l.substring(0, i);
                    const value = l.substring(i + 1);
                    if (key === "connection.uuid")
                        uuid = value;
                    else if (key === "802-11-wireless.ssid" && uuid !== "" && value !== "")
                        (profiles[value] = profiles[value] || []).push(uuid);
                }
                const known = Object.keys(profiles);
                root.profiles = profiles;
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
        if (Demo.active) {
            ssid = on ? Demo.wifiName : "";
            return;
        }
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
                if (Demo.active)
                    return;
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
