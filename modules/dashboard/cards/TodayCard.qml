import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Card {
    id: card

    signal openTasks

    readonly property var topItems: Todo.pending.slice(0, 4)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 6

        SectionHeader {
            Layout.fillWidth: true
            icon: ""
            title: I18n.tr("common.today")
            trailing: Todo.total > 0 ? Todo.doneCount + "/" + Todo.total : ""
        }

        Repeater {
            model: card.topItems

            delegate: RowLayout {
                id: row
                required property var modelData
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    implicitWidth: 16
                    implicitHeight: 16
                    radius: 8
                    color: "transparent"
                    border.width: 2
                    border.color: chkArea.containsMouse ? Theme.accent : Theme.subtext

                    MouseArea {
                        id: chkArea
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Todo.toggle(row.modelData.id)
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    text: row.modelData.text
                    font.pixelSize: Theme.fontSizeSmall - 2
                    elide: Text.ElideRight
                }
            }
        }

        StyledText {
            visible: card.topItems.length === 0
            Layout.fillWidth: true
            text: Todo.total > 0 ? I18n.tr("overview.allDone") + " " : I18n.tr("overview.noTasks")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 3
            wrapMode: Text.Wrap
        }

        StyledText {
            visible: Todo.pending.length > card.topItems.length
            text: I18n.tr("overview.more", {
                n: Todo.pending.length - card.topItems.length
            })
            color: Theme.accent
            font.pixelSize: Theme.fontSizeSmall - 3

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: card.openTasks()
            }
        }

        Item {
            Layout.fillHeight: true
        }

        MiniBar {
            Layout.fillWidth: true
            icon: "󰻠"
            value: SystemStats.cpuUsage
            barColor: Theme.error
        }
        MiniBar {
            Layout.fillWidth: true
            icon: "󰍛"
            value: SystemStats.ramFrac
            barColor: Theme.warning
        }
        MiniBar {
            Layout.fillWidth: true
            icon: ""
            value: SystemStats.diskFrac
            barColor: Theme.accentAlt
        }
    }
}
