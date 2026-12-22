pragma Singleton
import QtQuick
import Quickshell

// Launcher visibility and tab. The OSD reports to it while the launcher is open,
// so volume and brightness are shown inside the launcher instead of under it.
Singleton {
    id: root

    property bool open: false
    property string mode: "apps"        // "apps" | "windows" | "links"
    readonly property var modes: ["apps", "windows", "links"]

    // Last OSD event while open: kind as in Osd.qml, stamp changes on every event
    property string osdKind: ""
    property int osdStamp: 0

    function show(m) {
        mode = modes.indexOf(m) >= 0 ? m : "apps";
        open = true;
    }

    function toggle(m) {
        const wanted = modes.indexOf(m) >= 0 ? m : "apps";
        if (open && mode === wanted)
            open = false;
        else
            show(wanted);
    }

    function cycle(step) {
        mode = modes[(modes.indexOf(mode) + step + modes.length) % modes.length];
    }

    function osd(kind) {
        osdKind = kind;
        osdStamp++;
    }

    onOpenChanged: if (!open)
        osdKind = ""
}
