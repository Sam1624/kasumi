import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

// One task: tick, text (double click edits it), priority and date, and
// on hover: focus, delete and the grip to move it within its group
Item {
    id: row

    // The tasks page (colours, date text, the date menu) and the item drags
    // are measured in
    required property Item host
    required property Item dragSpace

    property var task: ({})
    property int taskIndex: 0
    property string groupKey: ""
    property var groupRows: []
    property int rowInGroup: 0
    readonly property bool done: !!task.done
    readonly property int prio: task.priority || 0
    readonly property bool focused: Pomodoro.focusId !== null && Pomodoro.focusId === task.id
    readonly property string chipText: row.host.dueText(task.due, groupKey)
    property bool editing: false
    property bool leaving: false
    property real dragDy: 0

    width: parent ? parent.width : 0
    height: Math.max(38, text.implicitHeight + 16)
    z: grip.pressed ? 5 : 0
    opacity: leaving ? 0 : (done ? 0.6 : 1)

    transform: Translate {
        y: row.dragDy
    }

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.animNormal
        }
    }

    HoverHandler {
        id: hover
    }

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        radius: 13
        color: grip.pressed ? Qt.alpha(Theme.accent, 0.12) : row.focused ? Qt.alpha(Theme.accent, 0.09) : hover.hovered ? Qt.alpha(Theme.text, 0.05) : "transparent"
        border.width: row.focused || grip.pressed ? 1 : 0
        border.color: Qt.alpha(Theme.accent, 0.3)

        Behavior on color {
            ColorAnimation {
                duration: Theme.animFast
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 10
        spacing: 10

        // The tick: ringed in the priority's colour
        Rectangle {
            implicitWidth: 20
            implicitHeight: 20
            radius: 10
            color: row.done || row.leaving ? Theme.success : (tick.containsMouse ? Qt.alpha(row.host.prioColor(row.prio), 0.18) : "transparent")
            border.width: 2
            border.color: row.done || row.leaving ? Theme.success : (row.prio > 0 ? row.host.prioColor(row.prio) : (tick.containsMouse ? Theme.accent : Qt.alpha(Theme.subtext, 0.8)))
            scale: tick.pressed ? 0.82 : 1

            Behavior on color {
                ColorAnimation {
                    duration: Theme.animNormal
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
                text: "\uDB80\uDD2C"
                color: Theme.base
                font.family: Theme.iconFontFamily
                font.pixelSize: 13
                visible: row.done || row.leaving
            }

            MouseArea {
                id: tick
                anchors.fill: parent
                anchors.margins: -6
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (row.done) {
                        Todo.toggle(row.task.id);
                    } else {
                        row.leaving = true;
                        finishLater.restart();
                    }
                }
            }

            // Lets the tick show before the task moves away
            Timer {
                id: finishLater
                interval: 280
                onTriggered: Todo.toggle(row.task.id)
            }
        }

        Item {
            Layout.fillWidth: true
            implicitHeight: text.implicitHeight

            StyledText {
                id: text
                width: parent.width
                visible: !row.editing
                text: row.task.text || ""
                color: row.done ? Theme.subtext : Theme.text
                font.pixelSize: Theme.fontSizeSmall - 1
                font.strikeout: row.done
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton
                    onDoubleClicked: {
                        row.editing = true;
                        editor.text = row.task.text;
                        editor.forceActiveFocus();
                        editor.selectAll();
                    }
                }
            }

            TextInput {
                id: editor
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                visible: row.editing
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall - 1
                selectionColor: Qt.alpha(Theme.accent, 0.4)
                clip: true
                onAccepted: {
                    if (text.trim() !== "")
                        Todo.update(row.task.id, {
                            text: text.trim()
                        });
                    row.editing = false;
                }
                onActiveFocusChanged: if (!activeFocus)
                    row.editing = false
                Keys.onEscapePressed: row.editing = false
            }
        }

        // Working on it now
        StyledText {
            visible: row.focused
            text: "\uDB81\uDD1B"
            color: Theme.accent
            font.family: Theme.iconFontFamily
            font.pixelSize: 14
        }

        // Priority: click steps through the levels
        StyledText {
            visible: !row.done && (row.prio > 0 || hover.hovered)
            text: row.prio > 0 ? "!".repeat(row.prio) : "!"
            color: row.prio > 0 ? row.host.prioColor(row.prio) : Qt.alpha(Theme.subtext, prioArea.containsMouse ? 1 : 0.5)
            font.pixelSize: Theme.fontSizeSmall - 1
            font.weight: Theme.fontWeightBold

            MouseArea {
                id: prioArea
                anchors.fill: parent
                anchors.margins: -6
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Todo.cyclePriority(row.task.id)
            }
        }

        // Date: the group says most of it; click to change
        Rectangle {
            id: dueChip
            visible: !row.done && (row.chipText !== "" || hover.hovered)
            implicitWidth: dueRow.implicitWidth + 14
            implicitHeight: 22
            radius: 11
            color: row.chipText !== "" ? Qt.alpha(row.host.groupColor(row.groupKey), dueArea.containsMouse ? 0.24 : 0.14) : (dueArea.containsMouse ? Qt.alpha(Theme.text, 0.08) : "transparent")

            Row {
                id: dueRow
                anchors.centerIn: parent
                spacing: 4

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\uDB80\uDCED"
                    color: row.chipText !== "" ? row.host.groupColor(row.groupKey) : Theme.subtext
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 11
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: row.chipText !== ""
                    text: row.chipText
                    color: row.host.groupColor(row.groupKey)
                    font.pixelSize: Theme.fontSizeSmall - 4
                    font.weight: Theme.fontWeightBold
                }
            }

            MouseArea {
                id: dueArea
                anchors.fill: parent
                anchors.margins: -3
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: row.host.openMenu(row.task, dueChip)
            }
        }

        // Hover actions
        Row {
            spacing: 0
            opacity: hover.hovered && !row.editing ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animFast
                }
            }

            IconButton {
                visible: !row.done
                size: 26
                iconSize: 12
                icon: row.focused ? "\uDB80\uDFE4" : "\uDB81\uDC0A"
                idleColor: "transparent"
                active: row.focused && Pomodoro.running
                onClicked: {
                    if (row.focused)
                        Pomodoro.toggle();
                    else
                        Pomodoro.focusOn(row.task.id, row.task.text);
                }
            }
            IconButton {
                size: 26
                iconSize: 12
                icon: "\uDB82\uDDE7"
                idleColor: "transparent"
                hoverColor: Qt.alpha(Theme.error, 0.3)
                onClicked: Todo.remove(row.task.id)
            }
        }

        StyledText {
            visible: row.rowInGroup >= 0 && row.groupRows.length > 1
            text: "\uDB80\uDDDD"
            color: grip.pressed ? Theme.accent : Theme.subtext
            font.family: Theme.iconFontFamily
            font.pixelSize: 14
            opacity: hover.hovered || grip.pressed ? 0.9 : 0

            MouseArea {
                id: grip
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                preventStealing: true
                property real startY: 0
                onPressed: mouse => startY = mapToItem(row.dragSpace, mouse.x, mouse.y).y
                onPositionChanged: mouse => row.dragDy = mapToItem(row.dragSpace, mouse.x, mouse.y).y - startY
                onReleased: {
                    const steps = Math.round(row.dragDy / row.height);
                    const to = Math.max(0, Math.min(row.groupRows.length - 1, row.rowInGroup + steps));
                    row.dragDy = 0;
                    if (to !== row.rowInGroup)
                        Todo.move(row.taskIndex, row.groupRows[to].index);
                }
                onCanceled: row.dragDy = 0
            }
        }
    }
}
