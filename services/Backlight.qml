pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen brightness: read from sysfs, written through brightnessctl (throttled).
Singleton {
    id: root

    property string device: ""
    property int maxBrightness: 0
    property int rawBrightness: 0

    readonly property bool available: device !== "" && maxBrightness > 0
    property real _pending: -1
    readonly property real brightness: _pending >= 0 ? _pending : (available ? rawBrightness / maxBrightness : 0)

    function setBrightness(v) {
        _pending = Math.max(0.01, Math.min(1, v));
        applyTimer.restart();
    }

    function changeBrightness(delta) {
        setBrightness(brightness + delta);
    }

    Process {
        running: true
        command: ["sh", "-c", "ls -d /sys/class/backlight/* 2>/dev/null | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: root.device = text.trim()
        }
    }

    FileView {
        path: root.device !== "" ? root.device + "/max_brightness" : ""
        printErrors: false
        onLoaded: root.maxBrightness = parseInt(text()) || 0
    }

    FileView {
        id: curFile
        path: root.device !== "" ? root.device + "/brightness" : ""
        printErrors: false
        onLoaded: root.rawBrightness = parseInt(text()) || 0
    }

    // sysfs sends no inotify events for brightness, but udev emits a "change"
    // event for the backlight subsystem, so the file is reread only then
    Process {
        id: udevMon
        running: root.available
        // pdeathsig: dies with quickshell instead of outliving a killed instance
        command: ["setpriv", "--pdeathsig", "KILL", "--", "udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        stdout: SplitParser {
            onRead: data => {
                if (data.indexOf("change") >= 0)
                    curFile.reload();
            }
        }
        onExited: restartMon.start()
    }
    Timer {
        id: restartMon
        interval: 3000
        onTriggered: if (root.available)
            udevMon.running = true
    }

    Timer {
        interval: 10000
        running: root.available
        repeat: true
        onTriggered: curFile.reload()
    }

    Process {
        id: setProc
        onExited: {
            curFile.reload();
            if (!applyTimer.running)
                root._pending = -1;
        }
    }

    Timer {
        id: applyTimer
        interval: 40
        onTriggered: {
            if (setProc.running) {
                restart();
                return;
            }
            setProc.command = ["brightnessctl", "-q", "set", Math.max(1, Math.round(root._pending * 100)) + "%"];
            setProc.running = true;
        }
    }
}
