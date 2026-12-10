import QtQuick

// Hover-driven open state: open follows `wanted` at once, but closes only
// after `interval` ms without hover.
Timer {
    id: reveal

    property bool wanted: false
    property bool open: false

    interval: 220

    onWantedChanged: {
        if (wanted) {
            stop();
            open = true;
        } else {
            restart();
        }
    }
    onTriggered: if (!wanted)
        open = false
}
