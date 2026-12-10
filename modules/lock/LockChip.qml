import QtQuick
import qs.theme
import qs.components

Rectangle {
    id: chip

    property string icon: ""
    property string text: ""
    property color tint: Theme.text
    property bool big: false

    implicitWidth: row.implicitWidth + (big ? 28 : 22)
    implicitHeight: big ? 34 : 26
    radius: height / 2
    color: Qt.alpha(Theme.surface, 0.55)
    border.width: 1
    border.color: Qt.alpha(Theme.text, 0.08)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: chip.icon
            color: chip.tint
            font.family: Theme.iconFontFamily
            font.pixelSize: chip.big ? 17 : 14
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: chip.text
            color: Theme.text
            font.pixelSize: chip.big ? Theme.fontSizeSmall - 1 : Theme.fontSizeSmall - 3
            font.weight: Theme.fontWeightMedium
        }
    }
}
