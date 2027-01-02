import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

// A small pill button in the composer: icon, optional text
Rectangle {
    id: chip
    property string icon: ""
    property string text: ""
    property color tint: Theme.subtext
    property bool lit: false
    signal clicked

    implicitWidth: chipRow.implicitWidth + 18
    implicitHeight: 30
    radius: 15
    color: lit ? Qt.alpha(tint, 0.16) : (chipArea.containsMouse ? Qt.alpha(Theme.text, 0.07) : "transparent")
    border.width: lit ? 1 : 0
    border.color: Qt.alpha(tint, 0.4)

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }

    Row {
        id: chipRow
        anchors.centerIn: parent
        spacing: 5

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: chip.icon
            color: chip.tint
            font.family: Theme.iconFontFamily
            font.pixelSize: 14
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: chip.text !== ""
            text: chip.text
            color: chip.tint
            font.pixelSize: Theme.fontSizeSmall - 3
            font.weight: Theme.fontWeightBold
        }
    }

    MouseArea {
        id: chipArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
}
