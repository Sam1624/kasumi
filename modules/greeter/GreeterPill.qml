import QtQuick
import qs.theme
import qs.components

// Clickable pill with an icon and a label.
Rectangle {
    id: root

    property string icon: ""
    property string text: ""
    property bool active: false
    signal clicked

    implicitWidth: row.implicitWidth + 28
    implicitHeight: 34
    radius: 17
    color: active ? Theme.accent : Qt.alpha(Theme.surface, area.containsMouse ? 0.85 : 0.55)
    border.width: 1
    border.color: Qt.alpha(Theme.text, 0.08)

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            text: root.icon
            color: root.active ? Theme.base : Theme.accent
            font.family: Theme.iconFontFamily
            font.pixelSize: 17
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: root.active ? Theme.base : Theme.text
            font.pixelSize: Theme.fontSizeSmall - 1
            font.weight: Theme.fontWeightMedium
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
