pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Small key-value store that survives shell restarts:
// $XDG_STATE_HOME/quickshell/state.json. get(key, default) / set(key, value).
Singleton {
    id: root

    readonly property string path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/quickshell/state.json"
    property var data: ({})
    property bool loaded: false

    signal ready

    function get(key, def) {
        return data[key] !== undefined ? data[key] : def;
    }

    function set(key, value) {
        if (JSON.stringify(data[key]) === JSON.stringify(value))
            return;
        const d = Object.assign({}, data);
        d[key] = value;
        data = d;
        saveTimer.restart();
    }

    // Debounced so a burst of changes is written once
    Timer {
        id: saveTimer
        interval: 400
        onTriggered: file.setText(JSON.stringify(root.data, null, 2))
    }

    Process {
        running: true
        command: ["mkdir", "-p", root.path.substring(0, root.path.lastIndexOf("/"))]
    }

    FileView {
        id: file
        path: root.path
        printErrors: false
        onLoaded: {
            try {
                root.data = JSON.parse(text()) || {};
            } catch (e) {
                root.data = {};
            }
            if (!root.loaded) {
                root.loaded = true;
                root.ready();
            }
        }
        onLoadFailed: {
            if (!root.loaded) {
                root.loaded = true;
                root.ready();
            }
        }
    }
}
