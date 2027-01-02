import QtQuick
import qs.theme

Rectangle {
    id: btn

    property string icon: ""
    property int iconSize: 20
    property int size: 32
    property bool active: false
    property bool enabledBtn: true
    property color activeColor: Theme.accent
    property color idleColor: Theme.surface
    property color hoverColor: Theme.overlay
    readonly property bool pointerOver: area.containsMouse
    signal clicked
    // Clicked while disabled: the caller can say why it does nothing
    signal refused

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    opacity: enabledBtn ? 1.0 : 0.35
    color: active ? activeColor : (area.containsMouse && enabledBtn ? hoverColor : idleColor)
    scale: area.pressed && enabledBtn ? 0.9 : 1.0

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
    Behavior on opacity {
        NumberAnimation {
            duration: Theme.animNormal
        }
    }

    StyledText {
        anchors.centerIn: parent
        text: btn.icon
        color: btn.active ? Theme.base : Theme.text
        font.pixelSize: btn.iconSize
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: btn.enabledBtn ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: btn.enabledBtn ? btn.clicked() : btn.refused()
    }
}
