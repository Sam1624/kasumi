import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

// Tasks: today's progress, a composer that reads the quick syntax as it is
// typed, the list grouped by due date (finished tasks fold away) and the
// focus timer as a strip that opens up.
Item {
    id: page

    property bool active: false
    property int gap: 10

    // Pending tasks by due date: [{ key, rows: [{ item, index }] }], index
    // being the task's place in Todo.items (for moves)
    readonly property var groups: {
        const keys = ["overdue", "today", "tomorrow", "week", "later", "none"];
        const g = {};
        for (const k of keys)
            g[k] = [];
        Todo.items.forEach((it, i) => {
            if (it.done)
                return;
            const d = Todo.dueDays(it.due);
            const k = d === null ? "none" : d < 0 ? "overdue" : d === 0 ? "today" : d === 1 ? "tomorrow" : d <= 7 ? "week" : "later";
            g[k].push({
                item: it,
                index: i
            });
        });
        return keys.filter(k => g[k].length > 0).map(k => ({
                    key: k,
                    rows: g[k]
                }));
    }
    readonly property var doneRows: Todo.items.map((it, i) => ({
                item: it,
                index: i
            })).filter(r => r.item.done)
    readonly property int overdueCount: countOf("overdue")
    readonly property int todayCount: countOf("today")
    // Today's share: what was ticked off today against what was due by today
    readonly property real todayProgress: Todo.doneToday + overdueCount + todayCount > 0 ? Todo.doneToday / (Todo.doneToday + overdueCount + todayCount) : 0

    property bool showDone: false
    property bool timerOpen: false
    // The task whose due date menu is open, and where the menu points
    property var menuTask: null
    property point menuAt: Qt.point(0, 0)

    function capital(t) {
        return t.charAt(0).toUpperCase() + t.substring(1);
    }

    function countOf(key) {
        const g = groups.find(x => x.key === key);
        return g ? g.rows.length : 0;
    }

    function groupColor(key) {
        return key === "overdue" ? Theme.error : key === "today" ? Theme.warning : key === "tomorrow" ? Theme.accent : key === "week" ? Theme.accentAlt : Theme.subtext;
    }

    function prioColor(p) {
        return p === 3 ? Theme.error : p === 2 ? Theme.warning : p === 1 ? Theme.accent : Theme.subtext;
    }

    // The date on a chip: weekday and day for the later groups, the real
    // date for an overdue task
    function dueText(due, key) {
        if (!due)
            return "";
        const d = new Date(due + "T00:00:00");
        if (key === "overdue") {
            const n = -Todo.dueDays(due);
            return n === 1 ? I18n.tr("tasks.yesterday") : I18n.tr("tasks.daysAgo", {
                n: n
            });
        }
        if (key === "today" || key === "tomorrow")
            return "";
        return I18n.locale.toString(d, key === "week" ? "dddd" : "d MMM").replace(/\.$/, "");
    }

    function openMenu(task, item) {
        const p = item.mapToItem(page, 0, item.height + 4);
        menuAt = Qt.point(Math.min(p.x, page.width - dueMenu.width - 8), p.y);
        menuTask = task;
    }

    // Adds the composer's text; the chips apply where the text gave no
    // priority or date of its own
    function addTask() {
        const text = input.text.trim();
        if (text === "")
            return;
        const p = Todo.parseInput(text);
        if (p.text === "")
            return;
        Todo.add(text);
        const id = Todo.items.length > 0 ? Todo.items[0].id : null;
        if (id !== null && p.priority === 0 && composer.priority > 0)
            Todo.update(id, {
                priority: composer.priority
            });
        if (id !== null && p.due === "" && composer.due !== "")
            Todo.setDue(id, composer.due);
        input.text = "";
        composer.priority = 0;
        composer.due = "";
    }

    implicitHeight: column.implicitHeight
    onActiveChanged: if (!active) {
        input.focus = false;
        menuTask = null;
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: page.gap

        // ── Summary ──
        DashCard {
            Layout.fillWidth: true
            implicitHeight: 84
            clip: true

            Glow {
                x: -30
                y: -30
                width: 150
                height: 144
                color: page.overdueCount > 0 ? Theme.error : Theme.accent
                strength: 0.28
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 14
                spacing: 14

                Item {
                    Layout.preferredWidth: 56
                    Layout.preferredHeight: 56

                    ArcRing {
                        anchors.fill: parent
                        thickness: 5
                        startAngle: -90
                        sweep: 360
                        value: page.todayProgress
                        color: page.todayProgress >= 1 ? Theme.success : Theme.accent
                    }
                    StyledText {
                        anchors.centerIn: parent
                        visible: (page.todayProgress >= 1 && Todo.doneToday > 0) || Todo.total === 0
                        text: Todo.total === 0 ? "\uDB81\uDF56" : "\uDB80\uDD2C"
                        color: Todo.total === 0 ? Theme.accent : Theme.success
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 22
                    }
                    // Done today out of what was due by today
                    Row {
                        anchors.centerIn: parent
                        visible: !(page.todayProgress >= 1 && Todo.doneToday > 0) && Todo.total > 0

                        StyledText {
                            text: Todo.doneToday
                            font.pixelSize: 17
                            font.weight: Theme.fontWeightBold
                        }
                        StyledText {
                            anchors.baseline: parent.children[0].baseline
                            text: "/" + (Todo.doneToday + page.overdueCount + page.todayCount)
                            color: Theme.subtext
                            font.pixelSize: 11
                            font.weight: Theme.fontWeightBold
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    StyledText {
                        Layout.fillWidth: true
                        text: Todo.total === 0 ? I18n.tr("tasks.title") : page.todayCount + page.overdueCount > 0 ? I18n.tr("tasks.heroToday", {
                            n: page.todayCount + page.overdueCount
                        }) : Todo.pending.length > 0 ? I18n.tr("tasks.heroFree") : I18n.tr("tasks.allDone")
                        font.pixelSize: Theme.fontSizeLarge + 2
                        font.weight: Theme.fontWeightBold
                        elide: Text.ElideRight
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: {
                            const parts = [];
                            if (page.overdueCount > 0)
                                parts.push(I18n.tr("tasks.heroOverdue", {
                                    n: page.overdueCount
                                }));
                            if (Todo.doneToday > 0)
                                parts.push(I18n.tr("tasks.heroDone", {
                                    n: Todo.doneToday
                                }));
                            if (Todo.pending.length > 0)
                                parts.push(I18n.tr("tasks.heroLeft", {
                                    n: Todo.pending.length
                                }));
                            return parts.length > 0 ? parts.join("  ·  ") : I18n.tr("tasks.heroEmpty");
                        }
                        color: page.overdueCount > 0 ? Qt.tint(Theme.subtext, Qt.alpha(Theme.error, 0.35)) : Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 2
                        elide: Text.ElideRight
                    }
                }

                IconButton {
                    visible: Todo.pending.length > 1
                    size: 32
                    iconSize: 15
                    icon: "\uDB81\uDCBF"
                    idleColor: "transparent"
                    onClicked: Todo.sortSmart()
                }
            }
        }

        // ── Composer ──
        Rectangle {
            id: composer

            property int priority: 0
            property string due: ""
            // What the typed text says by itself
            readonly property var parsed: Todo.parseInput(input.text)
            readonly property int shownPriority: parsed.priority > 0 ? parsed.priority : priority
            readonly property string shownDue: parsed.due !== "" ? parsed.due : due

            Layout.fillWidth: true
            implicitHeight: 48 + (hint.visible ? hint.implicitHeight + 8 : 0)
            radius: 24
            color: input.activeFocus ? Qt.alpha(Theme.surface, 0.62) : Theme.glassFill
            border.width: 1
            border.color: input.activeFocus ? Qt.alpha(Theme.accent, 0.55) : Theme.glassRim
            clip: true

            Behavior on implicitHeight {
                NumberAnimation {
                    duration: Theme.animNormal
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on border.color {
                ColorAnimation {
                    duration: Theme.animFast
                }
            }

            RowLayout {
                id: composerRow
                x: 7
                y: 7
                width: parent.width - 14
                height: 34
                spacing: 8

                Rectangle {
                    implicitWidth: 34
                    implicitHeight: 34
                    radius: 17
                    color: input.text.trim() !== "" ? Theme.accent : Qt.alpha(Theme.accent, 0.16)

                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.animNormal
                        }
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: "\uDB81\uDC15"
                        color: input.text.trim() !== "" ? Theme.base : Theme.accent
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 17
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: input.text.trim() !== "" ? page.addTask() : input.forceActiveFocus()
                    }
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
                    onAccepted: page.addTask()
                    Keys.onEscapePressed: {
                        text = "";
                        focus = false;
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: input.text === ""
                        text: I18n.tr("tasks.placeholder")
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }

                // Priority: click steps through the levels
                TaskChip {
                    icon: "\uDB80\uDE3B"
                    text: composer.shownPriority > 0 ? "!".repeat(composer.shownPriority) : ""
                    tint: composer.shownPriority > 0 ? page.prioColor(composer.shownPriority) : Theme.subtext
                    lit: composer.shownPriority > 0
                    onClicked: composer.priority = (composer.shownPriority + 1) % 4
                }

                // Due date: click opens the menu
                TaskChip {
                    id: composerDue
                    icon: "\uDB80\uDCED"
                    text: composer.shownDue !== "" ? Todo.dueLabel(composer.shownDue) : ""
                    tint: composer.shownDue !== "" ? Theme.accent : Theme.subtext
                    lit: composer.shownDue !== ""
                    onClicked: page.openMenu({
                        id: null
                    }, composerDue)
                }
            }

            StyledText {
                id: hint
                x: 18
                y: 48
                width: parent.width - 36
                visible: input.activeFocus
                text: I18n.tr("tasks.syntax")
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 4
                wrapMode: Text.WordWrap
            }
        }

        // ── The list ──
        DashCard {
            Layout.fillWidth: true
            implicitHeight: page.timerOpen ? 208 : 300

            Behavior on implicitHeight {
                NumberAnimation {
                    duration: Theme.animPanel
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveEmphasized
                }
            }

            Flickable {
                id: listFlick
                anchors.fill: parent
                anchors.margins: 6
                anchors.topMargin: 8
                anchors.bottomMargin: 8
                contentHeight: listCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: listCol
                    width: listFlick.width
                    spacing: 2

                    Repeater {
                        model: page.groups

                        delegate: Column {
                            id: group
                            required property var modelData
                            readonly property color tint: page.groupColor(modelData.key)
                            width: listCol.width
                            spacing: 1

                            TaskSection {
                                title: I18n.tr("tasks.group." + group.modelData.key)
                                count: group.modelData.rows.length
                                tint: group.tint
                            }

                            Repeater {
                                model: group.modelData.rows

                                delegate: TaskRow {
                                    host: page
                                    dragSpace: listCol
                                    required property var modelData
                                    required property int index
                                    task: modelData.item
                                    taskIndex: modelData.index
                                    groupKey: group.modelData.key
                                    groupRows: group.modelData.rows
                                    rowInGroup: index
                                }
                            }
                        }
                    }

                    // Finished tasks, folded away
                    Item {
                        visible: page.doneRows.length > 0
                        width: listCol.width
                        height: 34

                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: 4
                            anchors.rightMargin: 4
                            radius: 12
                            color: doneArea.containsMouse ? Qt.alpha(Theme.text, 0.05) : "transparent"
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 10
                            spacing: 8

                            StyledText {
                                text: "\uDB80\uDD42"
                                color: Theme.success
                                font.family: Theme.iconFontFamily
                                font.pixelSize: 13
                                rotation: page.showDone ? 90 : 0

                                Behavior on rotation {
                                    NumberAnimation {
                                        duration: Theme.animNormal
                                    }
                                }
                            }
                            StyledText {
                                text: I18n.tr("tasks.group.done")
                                color: Theme.subtext
                                font.pixelSize: Theme.labelSize
                                font.weight: Theme.fontWeightBold
                                font.capitalization: Font.AllUppercase
                                font.letterSpacing: 1.0
                            }
                            StyledText {
                                text: page.doneRows.length
                                color: Theme.success
                                font.pixelSize: Theme.labelSize
                                font.weight: Theme.fontWeightBold
                            }
                            Item {
                                Layout.fillWidth: true
                            }
                            IconLabel {
                                icon: "\uDB82\uDDE7"
                                text: I18n.tr("tasks.clearDone")
                                color: clearArea.containsMouse ? Theme.error : Theme.subtext
                                pixelSize: Theme.fontSizeSmall - 4
                                opacity: doneArea.containsMouse || clearArea.containsMouse ? 1 : 0

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: Theme.animFast
                                    }
                                }

                                MouseArea {
                                    id: clearArea
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Todo.clearDone()
                                    z: 2
                                }
                            }
                        }

                        MouseArea {
                            id: doneArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.showDone = !page.showDone
                        }
                    }

                    Repeater {
                        model: page.showDone ? page.doneRows : []

                        delegate: TaskRow {
                            host: page
                            dragSpace: listCol
                            required property var modelData
                            task: modelData.item
                            taskIndex: modelData.index
                            groupKey: "done"
                            groupRows: page.doneRows
                            rowInGroup: -1
                        }
                    }

                    // Nothing at all, or nothing left
                    ColumnLayout {
                        visible: Todo.pending.length === 0
                        width: listCol.width
                        spacing: 6

                        Item {
                            Layout.preferredHeight: Todo.total === 0 ? 34 : 14
                        }
                        Item {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: 90
                            Layout.preferredHeight: 70

                            Glow {
                                anchors.centerIn: parent
                                width: 130
                                height: 100
                                color: Todo.total === 0 ? Theme.accent : Theme.success
                                strength: 0.3
                            }
                            StyledText {
                                anchors.centerIn: parent
                                text: Todo.total === 0 ? "\uDB82\uDE38" : "\uDB84\uDC56"
                                color: Todo.total === 0 ? Theme.accent : Theme.success
                                font.family: Theme.iconFontFamily
                                font.pixelSize: 40
                            }
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Todo.total === 0 ? I18n.tr("tasks.empty") : I18n.tr("tasks.allDone")
                            font.weight: Theme.fontWeightBold
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Todo.total === 0 ? I18n.tr("tasks.emptyHint") : I18n.tr("tasks.allDoneHint")
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 3
                        }
                    }
                }
            }
        }

        // ── Focus timer ──
        DashCard {
            id: timer

            readonly property color modeColor: Pomodoro.mode === "work" ? Theme.accent : (Pomodoro.mode === "short" ? Theme.success : Theme.accentAlt)

            Layout.fillWidth: true
            implicitHeight: page.timerOpen ? 156 : 64
            clip: true

            Behavior on implicitHeight {
                NumberAnimation {
                    duration: Theme.animPanel
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveEmphasized
                }
            }

            Glow {
                x: -24
                y: -30
                width: 120
                height: 124
                color: timer.modeColor
                strength: Pomodoro.running ? 0.32 : 0.14

                Behavior on strength {
                    NumberAnimation {
                        duration: Theme.animSlow
                    }
                }
            }

            RowLayout {
                x: 12
                y: 10
                width: parent.width - 24
                height: 44
                spacing: 12

                Item {
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 44

                    ArcRing {
                        anchors.fill: parent
                        thickness: 4
                        startAngle: -90
                        sweep: 360
                        value: Pomodoro.progress
                        color: timer.modeColor
                        duration: 900
                    }
                    StyledText {
                        anchors.centerIn: parent
                        text: Pomodoro.mode === "work" ? "\uDB81\uDD1B" : "\uDB81\uDECA"
                        color: timer.modeColor
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 17
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    RowLayout {
                        spacing: 8

                        StyledText {
                            text: Pomodoro.timeText
                            font.pixelSize: Theme.fontSizeLarge + 1
                            font.weight: Theme.fontWeightBold
                            font.features: {
                                "tnum": 1
                            }
                        }
                        StyledText {
                            text: Pomodoro.label
                            color: timer.modeColor
                            font.pixelSize: Theme.fontSizeSmall - 3
                            font.weight: Theme.fontWeightBold
                        }
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: Pomodoro.focusText !== "" ? Pomodoro.focusText : I18n.tr("tasks.noFocus")
                        color: Pomodoro.focusText !== "" ? Theme.text : Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                        elide: Text.ElideRight
                    }
                }

                Row {
                    spacing: 4

                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            required property int index
                            anchors.verticalCenter: parent.verticalCenter
                            width: 6
                            height: 6
                            radius: 3
                            color: index < Pomodoro.completed % 4 || (Pomodoro.completed > 0 && Pomodoro.completed % 4 === 0 && Pomodoro.mode === "long") ? timer.modeColor : Qt.alpha(Theme.text, 0.14)
                        }
                    }
                }

                IconButton {
                    size: 32
                    iconSize: 14
                    icon: "\uDB81\uDC50"
                    idleColor: "transparent"
                    onClicked: Pomodoro.reset()
                }
                IconButton {
                    size: 40
                    iconSize: 18
                    icon: Pomodoro.running ? "\uDB80\uDFE4" : "\uDB81\uDC0A"
                    active: true
                    activeColor: timer.modeColor
                    onClicked: Pomodoro.toggle()
                }
                IconButton {
                    size: 32
                    iconSize: 14
                    icon: "\uDB81\uDCAD"
                    idleColor: "transparent"
                    onClicked: Pomodoro.skip()
                }
                IconButton {
                    size: 32
                    iconSize: 14
                    icon: page.timerOpen ? "\uDB80\uDD43" : "\uDB80\uDD40"
                    idleColor: "transparent"
                    active: page.timerOpen
                    onClicked: page.timerOpen = !page.timerOpen
                }
            }

            // Opened: the modes and their lengths, and the week
            RowLayout {
                x: 14
                y: 66
                width: parent.width - 28
                height: 78
                spacing: 14
                opacity: page.timerOpen ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.animNormal
                    }
                }

                Repeater {
                    model: [["work", I18n.tr("pomodoro.tab.work"), Pomodoro.workMin], ["short", I18n.tr("pomodoro.tab.short"), Pomodoro.shortMin], ["long", I18n.tr("pomodoro.tab.long"), Pomodoro.longMin]]

                    delegate: Rectangle {
                        id: modeTile
                        required property var modelData
                        readonly property bool current: Pomodoro.mode === modelData[0]
                        Layout.preferredWidth: 104
                        Layout.fillHeight: true
                        radius: 16
                        color: current ? Qt.alpha(timer.modeColor, 0.16) : (tileArea.containsMouse ? Qt.alpha(Theme.text, 0.05) : Qt.alpha(Theme.text, 0.025))
                        border.width: 1
                        border.color: current ? Qt.alpha(timer.modeColor, 0.45) : Theme.glassRim

                        MouseArea {
                            id: tileArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Pomodoro.setMode(modeTile.modelData[0])
                        }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4

                            StyledText {
                                Layout.alignment: Qt.AlignHCenter
                                text: modeTile.modelData[1]
                                color: modeTile.current ? timer.modeColor : Theme.subtext
                                font.pixelSize: Theme.fontSizeSmall - 3
                                font.weight: Theme.fontWeightBold
                            }
                            RowLayout {
                                Layout.alignment: Qt.AlignHCenter
                                spacing: 2

                                IconButton {
                                    size: 22
                                    iconSize: 10
                                    icon: "\uDB80\uDF74"
                                    idleColor: "transparent"
                                    onClicked: Pomodoro.setDuration(modeTile.modelData[0], modeTile.modelData[2] - (modeTile.modelData[2] > 10 ? 5 : 1))
                                }
                                StyledText {
                                    Layout.preferredWidth: 30
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modeTile.modelData[2]
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.weight: Theme.fontWeightBold
                                }
                                IconButton {
                                    size: 22
                                    iconSize: 10
                                    icon: "\uDB81\uDC15"
                                    idleColor: "transparent"
                                    onClicked: Pomodoro.setDuration(modeTile.modelData[0], modeTile.modelData[2] + (modeTile.modelData[2] >= 10 ? 5 : 1))
                                }
                            }
                            StyledText {
                                Layout.alignment: Qt.AlignHCenter
                                text: I18n.tr("tasks.minutes")
                                color: Theme.subtext
                                font.pixelSize: Theme.fontSizeSmall - 6
                            }
                        }
                    }
                }

                // Sessions this week
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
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
                            color: timer.modeColor
                            font.pixelSize: Theme.fontSizeSmall - 4
                            font.weight: Theme.fontWeightBold
                        }
                    }

                    RowLayout {
                        id: weekRow
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 5

                        readonly property int maxCount: Math.max(4, Math.max.apply(null, Pomodoro.week.map(d => d.count)))

                        Repeater {
                            model: Pomodoro.week.length

                            delegate: ColumnLayout {
                                id: dayCol
                                required property int index
                                readonly property var day: Pomodoro.week[index] || ({
                                        count: 0,
                                        label: "",
                                        today: false
                                    })
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                spacing: 2

                                Item {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true

                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: Math.min(parent.width, 12)
                                        height: Math.max(3, parent.height * dayCol.day.count / weekRow.maxCount)
                                        radius: 3
                                        color: dayCol.day.today ? timer.modeColor : Qt.alpha(timer.modeColor, dayCol.day.count > 0 ? 0.45 : 0.15)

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
                                    text: dayCol.day.label
                                    color: dayCol.day.today ? Theme.text : Theme.subtext
                                    font.pixelSize: Theme.fontSizeSmall - 6
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ── Due date menu, over everything ──
    MouseArea {
        x: 0
        y: 0
        width: page.width
        height: page.height
        visible: page.menuTask !== null
        z: 50
        onClicked: page.menuTask = null
    }

    Rectangle {
        id: dueMenu
        x: page.menuAt.x
        y: page.menuAt.y
        z: 51
        width: 188
        height: menuCol.implicitHeight + 12
        radius: 18
        visible: page.menuTask !== null
        color: Qt.alpha(Theme.surface, 0.96)
        border.width: 1
        border.color: Theme.glassRim
        opacity: visible ? 1 : 0
        scale: visible ? 1 : 0.94
        transformOrigin: Item.TopLeft

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animFast
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutBack
            }
        }

        Column {
            id: menuCol
            x: 6
            y: 6
            width: parent.width - 12

            Repeater {
                model: [
                    {
                        label: page.capital(I18n.tr("todo.keyword.today")),
                        icon: "\uDB80\uDCF6",
                        days: 0
                    },
                    {
                        label: page.capital(I18n.tr("todo.keyword.tomorrow")),
                        icon: "\uDB84\uDD35",
                        days: 1
                    },
                    {
                        label: page.capital(I18n.tr("todo.keyword.dayAfter")),
                        icon: "\uDB80\uDCED",
                        days: 2
                    },
                    {
                        label: I18n.tr("tasks.inWeek"),
                        icon: "\uDB82\uDE33",
                        days: 7
                    },
                    {
                        label: I18n.tr("tasks.noDate"),
                        icon: "\uDB80\uDCF4",
                        days: -1
                    }
                ]

                delegate: Rectangle {
                    id: opt
                    required property var modelData
                    width: menuCol.width
                    height: 32
                    radius: 12
                    color: optArea.containsMouse ? Qt.alpha(Theme.accent, 0.16) : "transparent"

                    IconLabel {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        icon: opt.modelData.icon
                        iconColor: opt.modelData.days < 0 ? Theme.subtext : Theme.accent
                        spaces: 2
                        text: opt.modelData.label
                        pixelSize: Theme.fontSizeSmall - 2
                    }

                    MouseArea {
                        id: optArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const due = opt.modelData.days < 0 ? "" : Todo.dueIn(opt.modelData.days);
                            if (page.menuTask && page.menuTask.id !== null)
                                Todo.setDue(page.menuTask.id, due);
                            else
                                composer.due = due;
                            page.menuTask = null;
                        }
                    }
                }
            }
        }
    }
}
