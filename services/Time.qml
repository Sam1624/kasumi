pragma Singleton
import QtQuick
import Quickshell

// Shared clock: one timer for the whole shell.
Singleton {
    id: root

    property date now: new Date()

    readonly property int hours: now.getHours()
    readonly property int minutes: now.getMinutes()
    readonly property int seconds: now.getSeconds()

    function pad(n) {
        return n < 10 ? "0" + n : "" + n;
    }

    function format(fmt) {
        return Qt.formatDateTime(now, fmt);
    }

    Timer {
        // Align ticks to the start of each second
        interval: 1000 - (Date.now() % 1000) + 5
        running: true
        repeat: true
        onTriggered: {
            root.now = new Date();
            interval = 1000 - (Date.now() % 1000) + 5;
        }
    }
}
