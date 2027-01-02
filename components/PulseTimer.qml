import QtQuick

// A slow breathing value (1 → low → 1) stepped about 12 times a second. An
// endless animation would redraw its whole window at the display's full rate.
Timer {
    id: pulse

    property int period: 1800
    property real low: 0.4
    property real value: 1
    property int elapsed: 0

    interval: 83
    repeat: true
    onRunningChanged: {
        elapsed = 0;
        value = 1;
    }
    onTriggered: {
        elapsed = (elapsed + interval) % period;
        value = low + (1 - low) * (0.5 + 0.5 * Math.cos(2 * Math.PI * elapsed / period));
    }
}
