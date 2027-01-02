import QtQuick
import qs.theme
import qs.services
import qs.components

// Round clock face; the accent dot rides the rim with the seconds
Item {
    id: root

    property var opts: ({})
    property bool live: true
    readonly property int pad: 14
    readonly property real cardRadius: (implicitWidth + pad * 2) / 2
    readonly property real c: implicitWidth / 2

    implicitWidth: 184
    implicitHeight: 184

    Repeater {
        model: 60

        Rectangle {
            required property int index
            readonly property bool hour: index % 5 === 0
            x: root.c - width / 2
            y: 4
            width: hour ? 3 : 2
            height: hour ? 12 : 5
            radius: width / 2
            color: hour ? Theme.text : Qt.alpha(Theme.text, 0.3)
            transform: Rotation {
                origin.x: width / 2
                origin.y: root.c - 4
                angle: index * 6
            }
        }
    }

    StyledText {
        visible: root.opts.date !== false
        anchors.verticalCenter: parent.verticalCenter
        x: root.c + 30
        text: I18n.dayName(Time.now.getDay(), true).toLocaleUpperCase(I18n.locale.name) + " " + Time.now.getDate()
        color: Theme.subtext
        font.pixelSize: 11
        font.weight: Theme.fontWeightBold
        font.letterSpacing: 2
    }

    // Hour, minute, second
    Rectangle {
        x: root.c - width / 2
        y: root.c - 44
        width: 6
        height: 50
        radius: 3
        color: Theme.text
        transform: Rotation {
            origin.x: 3
            origin.y: 44
            angle: (Time.hours % 12) * 30 + Time.minutes * 0.5
        }
    }
    Rectangle {
        x: root.c - width / 2
        y: root.c - 66
        width: 4
        height: 72
        radius: 2
        color: Qt.alpha(Theme.text, 0.85)
        transform: Rotation {
            origin.x: 2
            origin.y: 66
            angle: Time.minutes * 6 + Time.seconds * 0.1
        }
    }
    Item {
        visible: root.opts.seconds !== false
        x: root.c - 1
        y: root.c - 80
        width: 2
        height: 92
        transform: Rotation {
            id: sec
            origin.x: 1
            origin.y: 80
            angle: Time.seconds * 6

            Behavior on angle {
                enabled: root.live
                RotationAnimation {
                    duration: 120
                    direction: RotationAnimation.Clockwise
                    easing.type: Easing.OutBack
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 1
            color: Theme.accent
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: -4
            width: 10
            height: 10
            radius: 5
            color: Theme.accent
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 12
        height: 12
        radius: 6
        color: Theme.accent
        border.width: 3
        border.color: Theme.base
    }
}
