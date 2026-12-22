import QtQuick
import qs.theme
import qs.components

Rectangle {
    property string icon: ""
    property string text: ""
    implicitWidth: chipRow.implicitWidth + 14
    implicitHeight: 22
    radius: 11
    color: Qt.alpha(Theme.text, 0.07)

    Row {
        id: chipRow
        anchors.centerIn: parent
        spacing: 5

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: parent.parent.icon
            color: Theme.accent
            font.pixelSize: Theme.fontSizeSmall - 3
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: parent.parent.text
            font.pixelSize: Theme.fontSizeSmall - 3
        }
    }
}
