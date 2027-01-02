import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

DashCard {
    id: card

    signal openTasks

    // The most pressing first: by due date (none last), then priority
    readonly property var topItems: Todo.pending.slice().sort((a, b) => {
        const da = Todo.dueDays(a.due), db = Todo.dueDays(b.due);
        const x = da === null ? 9999 : da, y = db === null ? 9999 : db;
        return x !== y ? x - y : (b.priority || 0) - (a.priority || 0);
    }).slice(0, 3)

    function prioColor(p) {
        return p === 3 ? Theme.error : p === 2 ? Theme.warning : p === 1 ? Theme.accent : Theme.subtext;
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.cardPad
        spacing: 7

        DashLabel {
            Layout.fillWidth: true
            icon: "\uDB81\uDF56"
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

                readonly property int days: Todo.dueDays(modelData.due) === null ? 9999 : Todo.dueDays(modelData.due)

                Rectangle {
                    implicitWidth: 16
                    implicitHeight: 16
                    radius: 8
                    color: chkArea.containsMouse ? Qt.alpha(Theme.success, 0.3) : "transparent"
                    border.width: 2
                    border.color: chkArea.containsMouse ? Theme.success : ((row.modelData.priority || 0) > 0 ? card.prioColor(row.modelData.priority) : Theme.subtext)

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

                // Overdue and today stand out; later dates stay quiet
                Rectangle {
                    visible: row.days <= 1
                    implicitWidth: 6
                    implicitHeight: 6
                    radius: 3
                    color: row.days < 0 ? Theme.error : row.days === 0 ? Theme.warning : Theme.accent
                }
            }
        }

        IconLabel {
            visible: card.topItems.length === 0
            Layout.fillWidth: true
            icon: Todo.total > 0 ? "" : ""
            iconAfter: true
            spaces: 1
            text: Todo.total > 0 ? I18n.tr("overview.allDone") : I18n.tr("overview.noTasks")
            color: Theme.subtext
            pixelSize: Theme.fontSizeSmall - 3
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
    }
}
