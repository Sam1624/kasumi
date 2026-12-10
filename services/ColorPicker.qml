pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Color picker (hyprpicker) with a history of the last 10 colours.
Singleton {
    id: root

    readonly property var history: Persist.get("colorHistory", [])
    readonly property int maxHistory: 10

    function pick() {
        if (!proc.running)
            proc.running = true;
    }

    function toRgb(hex) {
        const h = hex.replace("#", "");
        return "rgb(" + parseInt(h.substring(0, 2), 16) + ", " + parseInt(h.substring(2, 4), 16) + ", " + parseInt(h.substring(4, 6), 16) + ")";
    }

    function copy(hex, asRgb) {
        const value = asRgb ? toRgb(hex) : hex;
        Quickshell.execDetached(["wl-copy", value]);
        Quickshell.execDetached(["notify-send", "-a", I18n.tr("colorPicker.app"), "-t", "2000", I18n.tr("common.copied"), value]);
    }

    function add(hex) {
        const h = hex.toUpperCase();
        const list = [h].concat(history.filter(c => c !== h)).slice(0, maxHistory);
        Persist.set("colorHistory", list);
    }

    function clear() {
        Persist.set("colorHistory", []);
    }

    Process {
        id: proc
        // Give the panel time to hide before the picker starts
        command: ["sh", "-c", "sleep 0.45; hyprpicker -f hex -b -q 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/#[0-9a-fA-F]{6}/);
                if (!m)
                    return;
                root.add(m[0]);
                root.copy(m[0].toUpperCase(), false);
            }
        }
    }

    IpcHandler {
        target: "picker"

        function pick(): void {
            root.pick();
        }
    }
}
