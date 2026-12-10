import QtQuick
import qs.theme

Rectangle {
    id: mb
    property string icon: ""
    signal clicked

    implicitWidth: 24
    implicitHeight: 24
    radius: 12
    color: mbArea.containsMouse ? Theme.overlay : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Text {
        anchors.centerIn: parent
        text: mb.icon
        color: Theme.subtext
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }

    MouseArea {
        id: mbArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: mb.clicked()
    }
}
