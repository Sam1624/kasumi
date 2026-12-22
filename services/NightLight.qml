pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property bool enabled: false

    function toggle() {
        enabled = !enabled;
        if (enabled)
            Quickshell.execDetached(["hyprsunset", "-t", "" + Config.nightTemp]);
        else
            Quickshell.execDetached(["pkill", "-x", "hyprsunset"]);
        check.restart();
    }

    // Change the temperature; a running hyprsunset follows over its IPC
    function setTemperature(t) {
        Config.set("nightTemp", Math.round(t));
        if (enabled)
            Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", "" + Math.round(t)]);
    }

    Process {
        id: probe
        command: ["pgrep", "-x", "hyprsunset"]
        onExited: code => root.enabled = (code === 0)
    }

    Timer {
        id: check
        interval: 1500
        onTriggered: probe.running = true
    }

    Component.onCompleted: probe.running = true
}
