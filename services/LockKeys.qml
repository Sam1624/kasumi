pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Caps Lock / Num Lock state from the keyboard LEDs in /sys/class/leds.
Singleton {
    id: root

    property bool capsLock: false
    property bool numLock: false
    property string capsPath: ""
    property string numPath: ""
    readonly property bool available: capsPath !== ""

    Process {
        running: true
        command: ["sh", "-c", "ls -d /sys/class/leds/*::capslock 2>/dev/null | head -n1; ls -d /sys/class/leds/*::numlock 2>/dev/null | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n").filter(l => l !== "");
                for (const l of lines) {
                    if (l.endsWith("::capslock"))
                        root.capsPath = l + "/brightness";
                    else if (l.endsWith("::numlock"))
                        root.numPath = l + "/brightness";
                }
            }
        }
    }

    FileView {
        id: capsFile
        path: root.capsPath
        blockLoading: true
        onLoaded: root.capsLock = text().trim() !== "0"
    }

    FileView {
        id: numFile
        path: root.numPath
        blockLoading: true
        onLoaded: root.numLock = text().trim() !== "0"
    }

    Timer {
        interval: 250
        running: root.available
        repeat: true
        onTriggered: {
            capsFile.reload();
            if (root.numPath !== "")
                numFile.reload();
        }
    }
}
