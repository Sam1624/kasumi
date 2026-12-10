pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Stay awake: idle is inhibited while systemd-inhibit is running.
Singleton {
    id: root

    readonly property bool enabled: proc.running

    function toggle() {
        proc.running = !proc.running;
    }

    Process {
        id: proc
        command: ["systemd-inhibit", "--what=idle", "--who=Quickshell", "--why=Caffeine", "sleep", "infinity"]
    }
}
