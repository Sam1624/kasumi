import QtQuick
import qs.theme

Rectangle {
    id: btn

    property bool playing: false
    property bool enabledBtn: true
    property int size: 48
    property color tint: Theme.accent
    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: playing ? size * 0.32 : size / 2
    color: area.containsMouse && enabledBtn ? Qt.lighter(tint, 1.12) : tint
    opacity: enabledBtn ? 1 : 0.4
    scale: area.pressed && enabledBtn ? 0.9 : 1

    Behavior on radius {
        NumberAnimation {
            duration: Theme.animSlow
            easing.type: Easing.OutCubic
        }
    }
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
        text: btn.playing ? "󰏤" : "󰐊"
        color: Theme.base
        font.family: Theme.iconFontFamily
        font.pixelSize: Math.round(btn.size * 0.54)
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: btn.enabledBtn ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (btn.enabledBtn)
            btn.clicked()
    }
}
