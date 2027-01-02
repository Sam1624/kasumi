import QtQuick
import qs.theme

// Elided text that scrolls when run=true and it does not fit. With runFor
// set it scrolls only that long (ms) after the text changes, then on hover:
// a scrolling title redraws its window at the display's full rate.
Item {
    id: mq

    property string text: ""
    property color color: Theme.text
    property int pixelSize: Theme.fontSizeNormal
    property int weight: Font.Normal
    property bool run: false
    property int runFor: 0
    readonly property bool overflow: label.implicitWidth > width
    readonly property bool scrolling: run && overflow && (runFor <= 0 || fresh.running || hover.hovered)

    clip: true
    implicitHeight: label.implicitHeight
    onTextChanged: {
        label.x = 0;
        if (runFor > 0)
            fresh.restart();
    }

    Timer {
        id: fresh
        interval: mq.runFor
        running: mq.runFor > 0
    }
    HoverHandler {
        id: hover
        enabled: mq.runFor > 0
    }

    Text {
        id: label
        text: mq.text
        color: mq.color
        width: mq.scrolling ? implicitWidth : mq.width
        elide: mq.scrolling ? Text.ElideNone : Text.ElideRight
        font.family: Theme.fontFamily
        font.pixelSize: mq.pixelSize
        font.weight: mq.weight
    }

    SequentialAnimation {
        running: mq.scrolling
        loops: Animation.Infinite
        onRunningChanged: if (!running)
            label.x = 0

        PauseAnimation {
            duration: 1200
        }
        NumberAnimation {
            target: label
            property: "x"
            to: -(label.implicitWidth - mq.width + 16)
            duration: Math.max(1000, (label.implicitWidth - mq.width) * 30)
            easing.type: Easing.InOutSine
        }
        PauseAnimation {
            duration: 1200
        }
        NumberAnimation {
            target: label
            property: "x"
            to: 0
            duration: 500
            easing.type: Easing.InOutSine
        }
    }
}
