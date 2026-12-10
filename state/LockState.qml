pragma Singleton
import QtQuick
import Quickshell

// Lock screen state. Anything may lock (bind, dashboard, swayidle over IPC);
// only the lock module unlocks, after PAM succeeds.
Singleton {
    id: root

    property bool locked: false
    property bool preview: false
    property date lockedAt: new Date()

    function lock() {
        if (locked)
            return;
        preview = false;
        lockedAt = new Date();
        locked = true;
    }
}
