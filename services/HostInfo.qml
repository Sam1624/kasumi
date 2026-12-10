pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string osName: "Linux"
    property int uptimeSec: -1
    readonly property string uptimeText: {
        if (uptimeSec < 0)
            return "—";
        const d = Math.floor(uptimeSec / 86400);
        const h = Math.floor((uptimeSec % 86400) / 3600);
        const m = Math.floor((uptimeSec % 3600) / 60);
        return (d > 0 ? I18n.tr("units.days", {
                n: d
            }) + " " : "") + I18n.tr("units.hoursShort", {
            n: h
        }) + " " + I18n.tr("units.minutesShort", {
            n: m
        });
    }
    readonly property string wmName: Quickshell.env("XDG_CURRENT_DESKTOP") || "Hyprland"
    readonly property string userName: Quickshell.env("USER") || ""
    readonly property string osIcon: osName.toLowerCase().indexOf("arch") >= 0 || osName.toLowerCase().indexOf("cachy") >= 0 ? "" : ""

    Process {
        running: true
        command: ["sh", "-c", ". /etc/os-release; echo \"$NAME\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const t = text.trim();
                if (t !== "")
                    root.osName = t;
            }
        }
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: {
            root.uptimeSec = Math.floor(parseFloat(text().split(" ")[0]));
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: uptimeFile.reload()
    }
}
