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
            if (idx === -1)
                return;
            // A virtual keyboard (text typed by a program: wtype, an
            // on-screen keyboard, remote input) comes with a keymap
            // Hyprland cannot name and reports as "error": the real
            // layout has not changed then.
            const kb = event.data.substring(0, idx), name = event.data.substring(idx + 1);
            if (name === "error" || /virtual/i.test(kb))
                return;
            root.setLayout(name);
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
