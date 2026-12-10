pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Laptop battery from /sys/class/power_supply (not tied to BAT0).
Singleton {
    id: root

    property string device: ""
    property int percent: -1
    property string status: ""

    readonly property bool available: device !== "" && percent >= 0
    readonly property bool charging: status === "Charging"
    readonly property bool full: status === "Full" || status === "Not charging"
    readonly property bool plugged: charging || full
    readonly property bool low: available && !plugged && percent <= 15

    property real powerW: 0            // current draw or charge rate, W
    property real energyNow: 0         // Wh
    property real energyFull: 0
    property real energyDesign: 0
    property int cycles: -1
    readonly property int health: energyDesign > 0 ? Math.round(energyFull / energyDesign * 100) : -1
    // Estimated minutes until empty / full (-1 = unknown)
    readonly property int minutesLeft: {
        if (powerW < 0.5)
            return -1;
        if (charging)
            return Math.round(Math.max(0, energyFull - energyNow) / powerW * 60);
        if (!plugged)
            return Math.round(energyNow / powerW * 60);
        return -1;
    }
    readonly property string timeText: {
        if (minutesLeft < 0)
            return "";
        const h = Math.floor(minutesLeft / 60), m = minutesLeft % 60;
        return (h > 0 ? I18n.tr("units.hours", {
                n: h
            }) + " " : "") + I18n.tr("units.minutes", {
            n: m
        });
    }

    readonly property string statusText: !available ? I18n.tr("battery.none") : (charging ? I18n.tr("battery.charging") : (full ? I18n.tr("battery.full") : I18n.tr("battery.discharging")))

    readonly property string icon: {
        if (charging)
            return "󰂄";
        if (percent >= 90)
            return "󰁹";
        if (percent >= 70)
            return "󰂀";
        if (percent >= 50)
            return "󰁾";
        if (percent >= 30)
            return "󰁼";
        if (percent >= 10)
            return "󰁺";
        return "󰂃";
    }

    Process {
        running: true
        command: ["sh", "-c", "for b in /sys/class/power_supply/*; do [ \"$(cat $b/type 2>/dev/null)\" = Battery ] && { echo $b; exit; }; done"]
        stdout: StdioCollector {
            onStreamFinished: root.device = text.trim()
        }
    }

    FileView {
        id: capFile
        path: root.device !== "" ? root.device + "/capacity" : ""
        printErrors: false
        onLoaded: root.percent = parseInt(text()) || 0
    }

    FileView {
        id: statusFile
        path: root.device !== "" ? root.device + "/status" : ""
        printErrors: false
        onLoaded: root.status = text().trim()
    }

    FileView {
        id: ueventFile
        path: root.device !== "" ? root.device + "/uevent" : ""
        printErrors: false
        onLoaded: {
            const t = text();
            const num = key => {
                const m = t.match(new RegExp("POWER_SUPPLY_" + key + "=(-?\\d+)"));
                return m ? parseInt(m[1]) : NaN;
            };
            // Values are µW / µWh, or µA / µAh on some laptops
            let p = num("POWER_NOW"), e = num("ENERGY_NOW"), ef = num("ENERGY_FULL"), ed = num("ENERGY_FULL_DESIGN");
            if (isNaN(e) && !isNaN(num("CHARGE_NOW"))) {
                const v = num("VOLTAGE_NOW") / 1e6;
                p = Math.abs(num("CURRENT_NOW")) * v;
                e = num("CHARGE_NOW") * v;
                ef = num("CHARGE_FULL") * v;
                ed = num("CHARGE_FULL_DESIGN") * v;
            }
            root.powerW = isNaN(p) ? 0 : Math.abs(p) / 1e6;
            root.energyNow = isNaN(e) ? 0 : e / 1e6;
            root.energyFull = isNaN(ef) ? 0 : ef / 1e6;
            root.energyDesign = isNaN(ed) ? 0 : ed / 1e6;
            const c = num("CYCLE_COUNT");
            root.cycles = isNaN(c) ? -1 : c;
        }
    }

    property int _lastWarn: 100
    onPercentChanged: {
        if (!available || plugged) {
            _lastWarn = 100;
            return;
        }
        const levels = [20, 10, 5];
        for (const l of levels) {
            if (percent <= l && _lastWarn > l) {
                _lastWarn = l;
                Quickshell.execDetached(["notify-send", "-a", I18n.tr("battery.app"), "-u", l <= 10 ? "critical" : "normal", "-i", "battery-caution", I18n.tr("battery.low", {
                        n: percent
                    }), l <= 10 ? I18n.tr("battery.plugIn") : I18n.tr("battery.left", {
                        time: timeText || I18n.tr("battery.littleLeft")
                    })]);
                break;
            }
        }
    }
    property string _prevStatus: ""
    onStatusChanged: {
        if (_prevStatus !== "" && status !== _prevStatus && (status === "Charging" || status === "Discharging"))
            Quickshell.execDetached(["notify-send", "-a", I18n.tr("battery.app"), "-i", status === "Charging" ? "battery-good-charging" : "battery-good", status === "Charging" ? I18n.tr("battery.pluggedIn") : I18n.tr("battery.onBattery"), percent + "%"]);
        _prevStatus = status;
    }

    Timer {
        interval: 5000
        running: root.device !== ""
        repeat: true
        onTriggered: {
            capFile.reload();
            statusFile.reload();
            ueventFile.reload();
        }
    }
}
