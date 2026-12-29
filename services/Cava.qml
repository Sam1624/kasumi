pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Audio spectrum from cava (raw output); runs only while watchers > 0.
Singleton {
    id: root

    property int bars: 32
    property int watchers: 0
    property var values: []         // 0..1 per bar
    readonly property bool available: _available
    property bool _available: true

    readonly property string _conf: Quickshell.env("XDG_RUNTIME_DIR") + "/qs-cava.conf"

    Process {
        id: proc
        running: root.watchers > 0 && root._available
        // pdeathsig survives sh's exec, so cava dies with quickshell
        command: ["setpriv", "--pdeathsig", "KILL", "--", "sh", "-c", "printf '[general]\\nbars = %s\\nframerate = 45\\nautosens = 1\\n[input]\\nmethod = pipewire\\nsource = auto\\n[output]\\nmethod = raw\\nraw_target = /dev/stdout\\ndata_format = ascii\\nascii_max_range = 100\\nbar_delimiter = 59\\nframe_delimiter = 10\\n[smoothing]\\nnoise_reduction = 60\\n' " + root.bars + " > \"$1\" && exec cava -p \"$1\"", "sh", root._conf]
        stdout: SplitParser {
            onRead: data => {
                const parts = data.split(";");
                const v = [];
                for (let i = 0; i < root.bars && i < parts.length; i++)
                    v.push((parseInt(parts[i]) || 0) / 100);
                root.values = v;
            }
        }
        onExited: code => {
            root.values = [];
            if (code === 127)
                root._available = false;
        }
    }
}
