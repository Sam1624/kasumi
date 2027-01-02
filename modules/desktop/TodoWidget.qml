import QtQuick
import qs.theme
import qs.services
import qs.components

// Open tasks from the dashboard; a click on the box marks one done
Item {
    id: root

    property var opts: ({})

    implicitWidth: 264
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: parent.width
        spacing: 10

        Row {
            width: parent.width
            spacing: 10

            ArcRing {
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                thickness: 4
                startAngle: -90
                sweep: 360
                value: Todo.total > 0 ? Todo.doneCount / Todo.total : 0
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 32 - progress.implicitWidth
                text: I18n.tr("tasks.title")
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Theme.fontWeightBold
            }
            StyledText {
                id: progress
                anchors.verticalCenter: parent.verticalCenter
                text: Todo.doneCount + " / " + Todo.total
                color: Theme.subtext
                font.pixelSize: 11
            }
        }

        StyledText {
            visible: Todo.pending.length === 0
            width: parent.width
            text: I18n.tr("tasks.empty")
            color: Theme.subtext
            wrapMode: Text.WordWrap
        }

        Repeater {
            model: Todo.pending.slice(0, root.opts.count || 6)

            Rectangle {
                required property var modelData
                width: parent.width
                height: 36
                radius: 12
                color: Qt.alpha(Theme.text, box.containsMouse ? 0.08 : 0.04)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        radius: 8
                        color: box.containsMouse ? Qt.alpha(Theme.accent, 0.3) : "transparent"
                        border.width: 2
                        border.color: modelData.priority > 0 ? Theme.warning : Theme.accent

                        MouseArea {
                            id: box
                            anchors.fill: parent
                            anchors.margins: -8
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Todo.toggle(modelData.id)
                        }
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 26 - due.implicitWidth
                        text: modelData.text
                        elide: Text.ElideRight
                    }
                    StyledText {
                        id: due
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.due ? Todo.dueLabel(modelData.due) : ""
                        color: Theme.accent
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
