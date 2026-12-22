import QtQuick
import QtQuick.Layouts
import qs.theme

Item {
    id: sr
    property string icon: ""
    property real value: 0
    property bool dragging: false
    property real dragValue: 0
    readonly property real shown: dragging ? dragValue : value
    signal moved(real v)
    signal iconClicked

    implicitHeight: 40

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(Theme.text, 0.07)

        Rectangle {
            id: fill
            width: Math.max(track.height, track.width * sr.shown)
            height: track.height
            radius: height / 2
            color: Theme.accent

            // Grip
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                width: 4
                height: sr.dragging ? parent.height * 0.6 : parent.height * 0.4
                radius: 2
                color: Qt.alpha(Theme.base, 0.45)
                visible: fill.width > track.height * 1.6

                Behavior on height {
                    NumberAnimation {
                        duration: Theme.animFast
                        easing.type: Easing.OutBack
                    }
                }
            }

            Behavior on width {
                enabled: !sr.dragging
                NumberAnimation {
                    duration: 70
                }
            }
        }
    }

    MouseArea {
        id: slideArea
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        function ratioAt(x) {
            return Math.max(0, Math.min(1, x / width));
        }

        onPressed: mouse => {
            sr.dragging = true;
            sr.dragValue = ratioAt(mouse.x);
            sr.moved(sr.dragValue);
        }
        onPositionChanged: mouse => {
            if (sr.dragging) {
                sr.dragValue = ratioAt(mouse.x);
                sr.moved(sr.dragValue);
            }
        }
        onReleased: {
            sr.dragging = false;
        }
        onCanceled: sr.dragging = false
    }

    Item {
        id: iconBox
        width: sr.height
        height: sr.height

        Text {
            anchors.centerIn: parent
            text: sr.icon
            color: sr.shown > 0.08 ? Theme.base : Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeNormal + 6
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: sr.iconClicked()
        }
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(sr.shown * 100) + "%"
        color: sr.shown > 0.92 ? Theme.base : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeSmall - 2
        font.weight: Theme.fontWeightBold
    }
}
