pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// hypruse beacon ($XDG_RUNTIME_DIR/hypruse/state.json): the agent counts as
// active while its last action is newer than Config.agentActiveWindowSec.
Singleton {
    id: root

    property real lastTs: 0
    property string lastAction: ""
    property bool active: false

    function evaluate() {
        if (lastTs <= 0) {
            active = false;
            return;
        }
        const age = Date.now() / 1000 - lastTs;
        active = age >= 0 && age < Config.agentActiveWindowSec;
    }

    function stop() {
        Quickshell.execDetached(["hypruse", "stop"]);
    }

    FileView {
        id: file
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/hypruse/state.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const st = JSON.parse(text());
                root.lastTs = Number(st.last_ts) || 0;
                root.lastAction = st.last_action || "";
            } catch (e) {
                root.lastTs = 0;
                root.lastAction = "";
            }
            root.evaluate();
        }
        onLoadFailed: {
            root.lastTs = 0;
            root.evaluate();
        }
    }

    Timer {
        interval: root.active ? 1000 : 5000
        running: true
        repeat: true
        onTriggered: {
            if (root.active)
                root.evaluate();
            else
                file.reload();
        }
    }
}
