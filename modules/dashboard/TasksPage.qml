import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import qs.theme
import qs.state
import qs.services
import qs.components

RowLayout {
    id: page

    property bool active: false
    property int gap: 10

    spacing: gap
    onActiveChanged: if (!active)
        input.focus = false

    DashCard {
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: 392

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                DashLabel {
                    Layout.fillWidth: true
                    icon: ""
                    title: I18n.tr("tasks.title")
                    trailing: Todo.total > 0 ? I18n.tr("tasks.progress", {
                        done: Todo.doneCount,
                        total: Todo.total
                    }) : ""
                }

                IconButton {
                    visible: Todo.total > 1
                    size: 24
                    iconSize: 12
                    icon: "󰒺"
                    idleColor: "transparent"
                    onClicked: Todo.sortSmart()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 4
                radius: 2
                color: Theme.overlay
                visible: Todo.total > 0

                Rectangle {
                    height: parent.height
                    radius: 2
                    width: parent.width * (Todo.total > 0 ? Todo.doneCount / Todo.total : 0)
                    color: Theme.success

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.animSlow
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 42
                radius: height / 2
                color: Qt.alpha(Theme.base, 0.5)
                border.width: 1
                border.color: input.activeFocus ? Qt.alpha(Theme.accent, 0.6) : "transparent"

                Behavior on border.color {
                    ColorAnimation {
                        duration: Theme.animFast
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 5
                    spacing: 8

                    StyledText {
                        text: ""
                        color: input.activeFocus ? Theme.accent : Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    TextInput {
                        id: input
                        Layout.fillWidth: true
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                        selectionColor: Qt.alpha(Theme.accent, 0.4)
                        selectedTextColor: Theme.text
                        clip: true
                        maximumLength: 200
                        onAccepted: {
                            Todo.add(text);
                            text = "";
                        }
                        Keys.onEscapePressed: {
                            text = "";
                            focus = false;
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: input.text === "" && !input.activeFocus
                            text: I18n.tr("tasks.placeholder")
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    IconButton {
                        size: 30
                        iconSize: 13
                        icon: ""
                        active: input.text.trim() !== ""
                        idleColor: "transparent"
                        enabledBtn: input.text.trim() !== ""
                        onClicked: {
                            Todo.add(input.text);
                            input.text = "";
                        }
                    }
                }
            }

            Flickable {
                id: listFlick
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: listCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: listCol
                    width: listFlick.width
                    spacing: 4

                    Repeater {
                        model: Todo.items

                        delegate: Rectangle {
                            id: item
                            required property var modelData
                            required property int index
                            readonly property bool done: modelData.done
                            readonly property int prio: modelData.priority || 0
                            readonly property color prioColor: prio === 3 ? Theme.error : (prio === 2 ? Theme.warning : (prio === 1 ? Theme.accent : "transparent"))
                            readonly property string dueText: Todo.dueLabel(modelData.due)
                            property real dragDy: 0
                            readonly property int dragRows: Math.round(dragDy / 38)

                            Layout.fillWidth: true
                            implicitHeight: Math.max(34, itemText.implicitHeight + 14)
                            radius: 10
                            color: handle.pressed ? Theme.surfaceHover : (itemHover.hovered ? Theme.overlay : "transparent")
                            z: handle.pressed ? 2 : 0
                            transform: Translate {
                                y: item.dragDy
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                width: 3
                                height: parent.height - 12
                                radius: 1.5
                                color: item.done ? "transparent" : item.prioColor
                            }

                            Behavior on color {
                                ColorAnimation {
                                    duration: Theme.animFast
                                }
                            }

                            HoverHandler {
                                id: itemHover
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 4
                                spacing: 10

                                Rectangle {
                                    implicitWidth: 20
                                    implicitHeight: 20
                                    radius: 10
                                    color: item.done ? Theme.success : "transparent"
                                    border.width: 2
                                    border.color: item.done ? Theme.success : (chk.containsMouse ? Theme.accent : Theme.subtext)
                                    scale: chk.pressed ? 0.85 : 1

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
                                        text: ""
                                        color: Theme.base
                                        font.pixelSize: 11
                                        visible: item.done
                                    }

                                    MouseArea {
                                        id: chk
                                        anchors.fill: parent
                                        anchors.margins: -4
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Todo.toggle(item.modelData.id)
                                    }
                                }

                                StyledText {
                                    id: itemText
                                    Layout.fillWidth: true
                                    text: item.modelData.text
                                    color: item.done ? Theme.subtext : Theme.text
                                    font.pixelSize: Theme.fontSizeSmall - 1
                                    font.strikeout: item.done
                                    wrapMode: Text.Wrap
                                }

                                Rectangle {
                                    visible: item.dueText !== "" && !item.done
                                    implicitWidth: dueLbl.implicitWidth + 12
                                    implicitHeight: 18
                                    radius: 9
                                    color: item.dueText === I18n.tr("todo.overdue") ? Qt.alpha(Theme.error, 0.2) : (item.dueText === I18n.tr("todo.keyword.today") ? Qt.alpha(Theme.warning, 0.2) : Theme.overlay)

                                    StyledText {
                                        id: dueLbl
                                        anchors.centerIn: parent
                                        text: "󰃭 " + item.dueText
                                        color: item.dueText === I18n.tr("todo.overdue") ? Theme.error : (item.dueText === I18n.tr("todo.keyword.today") ? Theme.warning : Theme.subtext)
                                        font.pixelSize: Theme.fontSizeSmall - 5
                                    }
                                }

                                IconButton {
                                    size: 22
                                    iconSize: 11
                                    icon: "󰈻"
                                    idleColor: "transparent"
                                    opacity: itemHover.hovered && !item.done ? 1 : 0
                                    onClicked: Todo.cyclePriority(item.modelData.id)
                                }

                                IconButton {
                                    size: 22
                                    iconSize: 11
                                    icon: "󰆴"
                                    idleColor: "transparent"
                                    hoverColor: Qt.alpha(Theme.error, 0.3)
                                    opacity: itemHover.hovered ? 1 : 0
                                    onClicked: Todo.remove(item.modelData.id)
                                }

                                StyledText {
                                    text: "󰇛"
                                    color: handle.pressed ? Theme.accent : Theme.subtext
                                    font.family: Theme.iconFontFamily
                                    font.pixelSize: 14
                                    opacity: itemHover.hovered || handle.pressed ? 1 : 0.25

                                    MouseArea {
                                        id: handle
                                        anchors.fill: parent
                                        anchors.margins: -6
                                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                                        preventStealing: true
                                        property real startY: 0
                                        onPressed: mouse => startY = mapToItem(listCol, mouse.x, mouse.y).y
                                        onPositionChanged: mouse => item.dragDy = mapToItem(listCol, mouse.x, mouse.y).y - startY
                                        onReleased: {
                                            const to = Math.max(0, Math.min(Todo.total - 1, item.index + item.dragRows));
                                            item.dragDy = 0;
                                            Todo.move(item.index, to);
                                        }
                                        onCanceled: item.dragDy = 0
                                    }
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        visible: Todo.total === 0
                        Layout.fillWidth: true
                        Layout.topMargin: 30
                        spacing: 6

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: ""
                            color: Theme.subtext
                            opacity: 0.4
                            font.pixelSize: 40
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: I18n.tr("tasks.empty")
                            font.weight: Theme.fontWeightBold
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: I18n.tr("tasks.emptyHint")
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 3
                        }
                    }
                }
            }

            StyledText {
                visible: Todo.doneCount > 0
                Layout.alignment: Qt.AlignRight
                text: "  " + I18n.tr("tasks.clearDone")
                color: clearArea.containsMouse ? Theme.error : Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 3

                MouseArea {
                    id: clearArea
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Todo.clearDone()
                }
            }
        }
    }

    DashCard {
        id: pomoCard
        property bool settingsMode: false
        Layout.preferredWidth: 236
        Layout.fillHeight: true
        implicitHeight: 392

        readonly property color modeColor: Pomodoro.mode === "work" ? Theme.accent : (Pomodoro.mode === "short" ? Theme.success : Theme.accentAlt)

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                DashLabel {
                    Layout.fillWidth: true
                    icon: ""
                    title: I18n.tr("pomodoro.app")
                    iconColor: pomoCard.modeColor
                }

                IconButton {
                    size: 24
                    iconSize: 12
                    icon: pomoCard.settingsMode ? "󰄬" : "󰒓"
                    idleColor: "transparent"
                    active: pomoCard.settingsMode
                    onClicked: pomoCard.settingsMode = !pomoCard.settingsMode
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: [
                        {
                            id: "work",
                            label: I18n.tr("pomodoro.tab.work")
                        },
                        {
                            id: "short",
                            label: I18n.tr("pomodoro.tab.short")
                        },
                        {
                            id: "long",
                            label: I18n.tr("pomodoro.tab.long")
                        }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool current: Pomodoro.mode === modelData.id
                        Layout.fillWidth: true
                        implicitHeight: 26
                        radius: 13
                        color: current ? Qt.alpha(Theme.accent, 0.2) : (modeArea.containsMouse ? Theme.overlay : "transparent")
                        border.width: current ? 1 : 0
                        border.color: Theme.accent

                        StyledText {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: parent.current ? Theme.accent : Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 3
                            font.weight: parent.current ? Theme.fontWeightBold : Theme.fontWeightNormal
                        }

                        MouseArea {
                            id: modeArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Pomodoro.setMode(modelData.id)
                        }
                    }
                }
            }

            Item {
                id: ring
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 140
                Layout.preferredHeight: 140
                visible: !pomoCard.settingsMode

                readonly property color c: pomoCard.modeColor
                property real shown: Pomodoro.progress

                Behavior on shown {
                    NumberAnimation {
                        duration: 900
                        easing.type: Easing.OutCubic
                    }
                }

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        strokeColor: Theme.overlay
                        strokeWidth: 10
                        fillColor: "transparent"
                        PathAngleArc {
                            centerX: 70
                            centerY: 70
                            radiusX: 61
                            radiusY: 61
                            startAngle: 0
                            sweepAngle: 360
                        }
                    }

                    ShapePath {
                        strokeColor: ring.shown > 0.002 ? ring.c : "transparent"
                        strokeWidth: 10
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: 70
                            centerY: 70
                            radiusX: 61
                            radiusY: 61
                            startAngle: -90
                            sweepAngle: 360 * Math.max(0, Math.min(1, ring.shown))
                        }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 0

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Pomodoro.timeText
                        font.pixelSize: 30
                        font.weight: Theme.fontWeightBold
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Pomodoro.label
                        color: ring.c
                        font.pixelSize: Theme.fontSizeSmall - 2
                    }
                }

                SequentialAnimation on scale {
                    running: Pomodoro.running
                    loops: Animation.Infinite
                    NumberAnimation {
                        to: 1.025
                        duration: 1000
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        to: 1.0
                        duration: 1000
                        easing.type: Easing.InOutSine
                    }
                    onRunningChanged: if (!running)
                        ring.scale = 1
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 140
                visible: pomoCard.settingsMode
                spacing: 10

                Repeater {
                    model: [["work", I18n.tr("pomodoro.tab.work"), Pomodoro.workMin], ["short", I18n.tr("pomodoro.tab.short"), Pomodoro.shortMin], ["long", I18n.tr("pomodoro.tab.long"), Pomodoro.longMin]]

                    delegate: RowLayout {
                        id: stepRow
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 6

                        StyledText {
                            Layout.fillWidth: true
                            text: stepRow.modelData[1]
                            font.pixelSize: Theme.fontSizeSmall - 2
                        }
                        IconButton {
                            size: 26
                            iconSize: 12
                            icon: "󰍴"
                            onClicked: Pomodoro.setDuration(stepRow.modelData[0], stepRow.modelData[2] - (stepRow.modelData[2] > 10 ? 5 : 1))
                        }
                        StyledText {
                            Layout.preferredWidth: 46
                            horizontalAlignment: Text.AlignHCenter
                            text: I18n.tr("units.minutes", {
                                n: stepRow.modelData[2]
                            })
                            font.pixelSize: Theme.fontSizeSmall - 2
                            font.weight: Theme.fontWeightBold
                        }
                        IconButton {
                            size: 26
                            iconSize: 12
                            icon: "󰐕"
                            onClicked: Pomodoro.setDuration(stepRow.modelData[0], stepRow.modelData[2] + (stepRow.modelData[2] >= 10 ? 5 : 1))
                        }
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10

                IconButton {
                    size: 34
                    iconSize: 14
                    icon: ""
                    onClicked: Pomodoro.reset()
                }

                IconButton {
                    size: 48
                    iconSize: 20
                    icon: Pomodoro.running ? "󰏤" : "󰐊"
                    active: true
                    onClicked: Pomodoro.toggle()
                }

                IconButton {
                    size: 34
                    iconSize: 14
                    icon: ""
                    onClicked: Pomodoro.skip()
                }
            }

            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 6

                Repeater {
                    model: 4
                    delegate: Rectangle {
                        required property int index
                        width: 8
                        height: 8
                        radius: 4
                        color: index < Pomodoro.completed % 4 || (Pomodoro.completed > 0 && Pomodoro.completed % 4 === 0 && Pomodoro.mode === "long") ? Theme.accent : Theme.overlay
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true

                    StyledText {
                        text: I18n.tr("pomodoro.week")
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 4
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                    StyledText {
                        text: I18n.tr("pomodoro.today", {
                            n: Pomodoro.today
                        })
                        color: pomoCard.modeColor
                        font.pixelSize: Theme.fontSizeSmall - 4
                        font.weight: Theme.fontWeightBold
                    }
                }

                RowLayout {
                    id: weekRow
                    Layout.fillWidth: true
                    Layout.preferredHeight: 38
                    spacing: 5

                    readonly property int maxCount: Math.max(4, Math.max.apply(null, Pomodoro.week.map(d => d.count)))

                    Repeater {
                        model: Pomodoro.week

                        delegate: ColumnLayout {
                            id: dayCol
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 2

                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: Math.min(parent.width, 14)
                                    height: Math.max(3, parent.height * dayCol.modelData.count / weekRow.maxCount)
                                    radius: 3
                                    color: dayCol.modelData.today ? pomoCard.modeColor : Qt.alpha(pomoCard.modeColor, dayCol.modelData.count > 0 ? 0.45 : 0.15)

                                    Behavior on height {
                                        NumberAnimation {
                                            duration: Theme.animSlow
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }
                            }
                            StyledText {
                                Layout.alignment: Qt.AlignHCenter
                                text: dayCol.modelData.label
                                color: dayCol.modelData.today ? Theme.text : Theme.subtext
                                font.pixelSize: Theme.fontSizeSmall - 6
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }
    }
}
