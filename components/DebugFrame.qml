import QtQuick
import qs.state

// Development overlay showing window and input-region bounds.
Rectangle {
    property color tint: "#ff3b6b"
    property string label: ""

    anchors.fill: parent
    z: 9999
    visible: DevState.showBounds
    color: Qt.alpha(tint, 0.06)
    border.width: 1
    border.color: tint

    Text {
        visible: parent.label !== ""
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 2
        text: parent.label
        color: parent.tint
        font.pixelSize: 9
        font.family: "monospace"
    }
}
