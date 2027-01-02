pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// ATK / VXE wireless mouse battery (dongle 373B:1216) via scripts/mouse-battery.py.
// A sleeping mouse does not answer, so the last value is kept for 30 minutes.
Singleton {
    id: root

    // ok | asleep | noaccess | absent | error | unknown
    property string status: "unknown"
    property int percent: -1
    property bool charging: false
    property string name: ""
    property date lastSeen: new Date(0)

    readonly property bool present: status !== "absent" && status !== "unknown"
    readonly property bool hasValue: percent >= 0 && (Date.now() - lastSeen.getTime()) < graceMs
    readonly property bool stale: status !== "ok" && hasValue
    readonly property bool low: hasValue && !charging && percent <= 20
    readonly property int graceMs: 30 * 60 * 1000

    readonly property string icon: {
        if (charging)
            return "󰂄";
        if (!hasValue)
            return "󰍽";
        if (percent >= 80)
            return "󰁹";
        if (percent >= 50)
            return "󰁾";
        if (percent >= 25)
            return "󰁼";
        return "󰁺";
    }

    function refresh() {
        if (!proc.running)
            proc.running = true;
    }

    // Demo mode: a made-up mouse
    function applyDemo() {
        status = "ok";
        name = Demo.mouseName;
        percent = Demo.mousePercent;
        charging = false;
        lastSeen = new Date();
    }

    Connections {
        target: Demo
        function onActiveChanged() {
            if (Demo.active)
                root.applyDemo();
            else
                root.refresh();
        }
    }
    Component.onCompleted: if (Demo.active)
        applyDemo()

    Process {
        id: proc
        command: ["python3", Quickshell.shellDir + "/scripts/mouse-battery.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (Demo.active)
                    return;
                let d;
                try {
                    d = JSON.parse(text.trim());
                } catch (e) {
                    root.status = "error";
                    return;
                }
                root.status = d.status;
                if (d.name)
                    root.name = d.name.replace(/ ?NANO dongle| ?dongle/i, "").trim();
                if (d.status === "ok") {
                    root.percent = d.percent;
                    root.charging = d.charging;
                    root.lastSeen = new Date();
                } else if (d.status === "absent") {
                    root.percent = -1;
                    root.charging = false;
                }
            }
        }
    }

    Timer {
        interval: root.charging || root.status === "asleep" ? 20000 : 60000
        running: root.status !== "noaccess"
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        interval: 30000
        running: root.status === "noaccess"
        repeat: true
        onTriggered: root.refresh()
    }

    property int _lastWarn: 100
    onPercentChanged: {
        if (percent < 0 || charging) {
            _lastWarn = 100;
            return;
        }
        for (const l of [20, 10]) {
            if (percent <= l && _lastWarn > l) {
                _lastWarn = l;
                Quickshell.execDetached(["notify-send", "-a", I18n.tr("mouse.app"), "-u", l <= 10 ? "critical" : "normal", "-i", "input-mouse", I18n.tr("mouse.low", {
                        n: percent
                    }), I18n.tr("mouse.charge")]);
                break;
            }
        }
    }
    onChargingChanged: if (charging)
        _lastWarn = 100
}
