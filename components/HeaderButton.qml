import QtQuick
import qs.theme

// Small round glyph button for the dashboard header.
Rectangle {
    id: btn

    property string icon: ""
    property bool active: false
    property color hoverTint: Theme.text
    signal clicked

    implicitWidth: 28
    implicitHeight: 28
    radius: 14
    color: active ? Theme.accent : (area.containsMouse ? Qt.alpha(hoverTint, 0.12) : "transparent")
    scale: area.pressed ? 0.88 : 1

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Theme.animFast
            easing.type: Easing.OutBack
        }
    }

    StyledText {
        anchors.centerIn: parent
        text: btn.icon
        color: btn.active ? Theme.base : (area.containsMouse ? btn.hoverTint : Theme.subtext)
        font.family: Theme.iconFontFamily
        font.pixelSize: 15

        Behavior on color {
            ColorAnimation {
                duration: Theme.animFast
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}
