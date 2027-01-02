import QtQuick
import qs.theme
import qs.services
import qs.components

// The dashboard's focus timer as a ring
Item {
    id: root

    property var opts: ({})

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: 18

        Item {
            width: 112
            height: 112

            ArcRing {
                anchors.fill: parent
                startAngle: -90
                sweep: 360
                thickness: 9
                value: Pomodoro.progress
                color: Pomodoro.mode === "work" ? Theme.accent : Theme.success
            }
            StyledText {
                anchors.centerIn: parent
                text: Pomodoro.timeText
                font.pixelSize: 24
                font.weight: Theme.fontWeightBold
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            StyledText {
                text: Pomodoro.label
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Theme.fontWeightBold
            }
            StyledText {
                text: I18n.tr("desktop.pomodoro.today", {
                    n: Pomodoro.today
                })
                color: Theme.subtext
                font.pixelSize: 12
            }

            Item {
                width: 1
                height: 6
            }

            Row {
                visible: root.opts.controls !== false
                spacing: 6

                IconButton {
                    icon: Pomodoro.running ? "\uDB80\uDFE4" : "\uDB81\uDC0A"
                    active: Pomodoro.running
                    onClicked: Pomodoro.toggle()
                }
                IconButton {
                    icon: "\uDB81\uDC50"
                    onClicked: Pomodoro.reset()
                }
                IconButton {
                    icon: "\uDB81\uDCAD"
                    onClicked: Pomodoro.skip()
                }
            }
        }
    }
}
