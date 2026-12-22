import QtQuick
import qs.theme

// On/off switch. The owner applies the change: toggled(next) only asks for it.
Rectangle {
    id: sw

    property bool checked: false
    signal toggled(bool next)

    implicitWidth: 46
    implicitHeight: 26
    radius: height / 2
    color: checked ? Theme.accent : (area.containsMouse ? Qt.alpha(Theme.text, 0.14) : Qt.alpha(Theme.text, 0.09))

    Behavior on color {
        ColorAnimation {
            duration: Theme.animNormal
        }
    }

    Rectangle {
        id: knob
        anchors.verticalCenter: parent.verticalCenter
        x: sw.checked ? sw.width - width - 4 : 4
        width: area.pressed ? 22 : 18
        height: 18
        radius: 9
        color: sw.checked ? Theme.base : Theme.subtext

        Behavior on x {
            NumberAnimation {
                duration: Theme.animSlow
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Theme.animFast
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: Theme.animNormal
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.toggled(!sw.checked)
    }
}
