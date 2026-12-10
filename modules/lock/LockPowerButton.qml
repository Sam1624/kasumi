import QtQuick
import qs.theme
import qs.components
import qs.services

Item {
    id: btn

    property string icon: ""
    property string label: ""
    property bool confirm: false
    property bool danger: false
    property bool armed: false
    signal activated

    implicitWidth: 52
    implicitHeight: 52

    Timer {
        id: disarm
        interval: 3000
        onTriggered: btn.armed = false
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: btn.armed ? (btn.danger ? Theme.error : Theme.accent) : (area.containsMouse ? Qt.alpha(Theme.surface, 0.85) : Qt.alpha(Theme.surface, 0.55))
        border.width: 1
        border.color: Qt.alpha(Theme.text, 0.08)
        scale: area.pressed ? 0.9 : (area.containsMouse ? 1.06 : 1)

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
            color: btn.armed ? Theme.base : Theme.text
            font.family: Theme.iconFontFamily
            font.pixelSize: 22
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 8
        implicitWidth: tip.implicitWidth + 16
        implicitHeight: 24
        radius: 12
        color: Qt.alpha(Theme.base, 0.85)
        opacity: area.containsMouse || btn.armed ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animFast
            }
        }

        StyledText {
            id: tip
            anchors.centerIn: parent
            text: btn.armed ? I18n.tr("lock.pressAgain") : btn.label
            font.pixelSize: Theme.fontSizeSmall - 3
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (btn.confirm && !btn.armed) {
                btn.armed = true;
                disarm.restart();
                return;
            }
            btn.armed = false;
            btn.activated();
        }
    }
}
