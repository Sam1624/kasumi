pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Bluetooth through bluetoothctl, polled only while shown (watchers > 0).
Singleton {
    id: root

    property bool enabled: false
    property string device: ""
    property int watchers: 0

    readonly property string icon: enabled ? (device !== "" ? "󰂱" : "󰂯") : "󰂲"
    readonly property string subtitle: !enabled ? I18n.tr("common.off") : (device !== "" ? device : I18n.tr("common.on"))

    function refresh() {
        if (!stateProc.running)
            stateProc.running = true;
    }

    function setEnabled(on) {
        enabled = on;
        if (!on)
            device = "";
        if (Demo.active) {
            device = on ? Demo.bluetoothDevice : "";
            return;
        }
        if (on)
            Quickshell.execDetached(["sh", "-c", "rfkill unblock bluetooth 2>/dev/null; sleep 0.3; bluetoothctl power on"]);
        else
            Quickshell.execDetached(["bluetoothctl", "power", "off"]);
        lateRefresh.restart();
    }

    function toggle() {
        setEnabled(!enabled);
    }

    property int listWatchers: 0
    property var devices: []          // [{ mac, name, icon, paired, connected, battery }]
    property bool discovering: false
    property string busyMac: ""

    function iconFor(kind) {
        if (kind.indexOf("headset") >= 0 || kind.indexOf("headphone") >= 0 || kind.indexOf("audio") >= 0)
            return "󰋋";
        if (kind.indexOf("phone") >= 0)
            return "󰄜";
        if (kind.indexOf("keyboard") >= 0)
            return "󰌌";
        if (kind.indexOf("mouse") >= 0)
            return "󰍽";
        if (kind.indexOf("gaming") >= 0 || kind.indexOf("joystick") >= 0)
            return "󰊴";
        if (kind.indexOf("computer") >= 0)
            return "󰟀";
        return "󰂯";
    }

    function refreshDevices() {
        if (!devProc.running)
            devProc.running = true;
    }

    // Demo mode: made-up devices, and bluetoothctl is left alone
    function applyDemo() {
        enabled = true;
        device = Demo.bluetoothDevice;
        devices = Demo.bluetoothDevices.map(d => Object.assign({}, d, {
                icon: iconFor(d.icon)
            }));
        discovering = false;
        busyMac = "";
    }

    Connections {
        target: Demo
        function onActiveChanged() {
            if (Demo.active) {
                root.applyDemo();
            } else {
                root.refresh();
                root.refreshDevices();
            }
        }
    }
    function run(action, mac) {
        if (Demo.active)
            return;
        busyMac = mac;
        actionProc.command = ["sh", "-c", action === "connect" ? "bluetoothctl --timeout 15 pair \"$1\" >/dev/null 2>&1; bluetoothctl trust \"$1\" >/dev/null; bluetoothctl --timeout 15 connect \"$1\"" : "bluetoothctl " + action + " \"$1\"", "sh", mac];
        actionProc.running = true;
    }

    function connectDevice(mac) {
        run("connect", mac);
    }
    function disconnectDevice(mac) {
        run("disconnect", mac);
    }
    function forgetDevice(mac) {
        run("remove", mac);
    }

    function discover() {
        if (Demo.active || !enabled || discoverProc.running)
            return;
        discovering = true;
        discoverProc.running = true;
    }

    Process {
        id: devProc
        command: ["sh", "-c", "bluetoothctl devices | while read -r _ mac _; do " + "info=$(bluetoothctl info \"$mac\"); " + "name=$(printf '%s' \"$info\" | sed -n 's/^\\s*Alias: //p' | head -n1); " + "icon=$(printf '%s' \"$info\" | sed -n 's/^\\s*Icon: //p' | head -n1); " + "paired=$(printf '%s' \"$info\" | sed -n 's/^\\s*Paired: //p' | head -n1); " + "conn=$(printf '%s' \"$info\" | sed -n 's/^\\s*Connected: //p' | head -n1); " + "bat=$(printf '%s' \"$info\" | sed -n 's/.*Battery Percentage: 0x[0-9a-fA-F]* (\\([0-9]*\\)).*/\\1/p' | head -n1); " + "printf '%s\\t%s\\t%s\\t%s\\t%s\\t%s\\n' \"$mac\" \"$name\" \"$icon\" \"$paired\" \"$conn\" \"$bat\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (Demo.active)
                    return;
                const list = [];
                for (const l of text.split("\n")) {
                    const f = l.split("\t");
                    if (f.length < 6 || f[0] === "")
                        continue;
                    list.push({
                        mac: f[0],
                        name: f[1] || f[0],
                        icon: root.iconFor(f[2] || ""),
                        paired: f[3] === "yes",
                        connected: f[4] === "yes",
                        battery: f[5] !== "" ? parseInt(f[5]) : -1
                    });
                }
                list.sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name));
                root.devices = list;
            }
        }
    }

    Process {
        id: actionProc
        onExited: {
            root.busyMac = "";
            root.refresh();
            root.refreshDevices();
        }
    }

    Process {
        id: discoverProc
        command: ["bluetoothctl", "--timeout", "12", "scan", "on"]
        onExited: {
            root.discovering = false;
            root.refreshDevices();
        }
    }

    Timer {
        interval: 2500
        running: root.listWatchers > 0 && root.enabled
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshDevices()
    }

    Process {
        id: stateProc
        command: ["sh", "-c", "bluetoothctl show 2>/dev/null | grep -m1 Powered; bluetoothctl devices Connected 2>/dev/null | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (Demo.active)
                    return;
                const lines = text.trim().split("\n");
                root.enabled = lines[0].indexOf("yes") >= 0;
                if (root.enabled && lines.length > 1 && lines[1].indexOf("Device") === 0)
                    root.device = lines[1].split(" ").slice(2).join(" ");
                else
                    root.device = "";
            }
        }
    }

    Timer {
        id: lateRefresh
        interval: 1500
        onTriggered: root.refresh()
    }

    Timer {
        interval: 3000
        running: root.watchers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: {
        refresh();
        if (Demo.active)
            applyDemo();
    }
}
