import QtQuick
import qs.theme
import qs.components

Item {
    id: cap

    property string text: ""
    property bool accent: false

    implicitWidth: Math.max(26, label.implicitWidth + 14)
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: 7
        color: cap.accent ? Qt.darker(Theme.accent, 1.5) : Qt.darker(Theme.overlay, 1.35)
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: parent.height - 3
        radius: 7
        color: cap.accent ? Theme.accent : Theme.overlay
        border.width: 1
        border.color: Qt.alpha(Theme.text, 0.06)

        StyledText {
            id: label
            anchors.centerIn: parent
            text: cap.text
            color: cap.accent ? Theme.base : Theme.text
            font.pixelSize: Theme.fontSizeSmall - 3
            font.weight: Theme.fontWeightBold
        }
    }
}
