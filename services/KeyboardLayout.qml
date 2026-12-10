pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    property string layout: "--"
    property string fullName: ""

    function shortName(name) {
        if (!name)
            return "--";
        const lower = name.toLowerCase();
        if (lower.startsWith("russian") || lower.startsWith("ru"))
            return "RU";
        if (lower.startsWith("english") || lower.startsWith("us"))
            return "EN";
        return name.substring(0, 2).toUpperCase();
    }

    function setLayout(name) {
        fullName = name;
        layout = shortName(name);
    }

    function next() {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]);
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name !== "activelayout")
                return;
            // format: "<keyboard-name>,<layout-name>"
            const idx = event.data.indexOf(",");
            if (idx !== -1)
                root.setLayout(event.data.substring(idx + 1));
        }
    }

    Process {
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const kbs = JSON.parse(text).keyboards || [];
                    const kb = kbs.find(k => k.main === true) || kbs[0];
                    if (kb && kb.active_keymap)
                        root.setLayout(kb.active_keymap);
                } catch (e) {
                    console.warn("KeyboardLayout: failed to read layout:", e);
                }
            }
        }
    }
}
