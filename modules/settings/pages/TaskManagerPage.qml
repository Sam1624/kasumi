import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.state
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

// Task manager: a sortable, searchable process table and live graphs.
Item {
    id: page

    property bool active: false
    property string view: "processes"       // "processes" | "performance"
    property string sortKey: "cpu"
    property bool descending: true
    property bool mineOnly: false
    property int selected: -1
    property string armed: ""

    readonly property string me: HostInfo.userName
    readonly property string query: search.input.text.trim().toLowerCase()
    readonly property var rows: {
        let list = Processes.all;
        if (mineOnly)
            list = list.filter(p => p.user === me);
        const q = query;
        if (q !== "")
            list = list.filter(p => p.name.toLowerCase().indexOf(q) >= 0 || p.cmd.toLowerCase().indexOf(q) >= 0 || String(p.pid) === q || p.user.toLowerCase() === q);
        const k = sortKey, dir = descending ? -1 : 1;
        return list.slice().sort((a, b) => {
            const x = a[k], y = b[k];
            const c = typeof x === "string" ? x.localeCompare(y) : x - y;
            return c !== 0 ? c * dir : a.pid - b.pid;
        });
    }
    readonly property var selectedProc: Processes.all.find(p => p.pid === selected) || null

    // The list shows rowModel, kept in step with rows by PID: rows that stay
    // are updated in place and moved, so a refresh neither rebuilds the list
    // nor scrolls it back to the top
    ListModel {
        id: rowModel
    }
    property var shownPids: []
    onRowsChanged: syncRows()
    Component.onCompleted: syncRows()
    function syncRows() {
        const want = rows;
        const cur = shownPids;
        for (let i = 0; i < want.length; i++) {
            const row = want[i];
            if (cur[i] !== row.pid) {
                const j = cur.indexOf(row.pid, i + 1);
                if (j >= 0) {
                    rowModel.move(j, i, 1);
                    cur.splice(i, 0, cur.splice(j, 1)[0]);
                } else {
                    rowModel.insert(i, row);
                    cur.splice(i, 0, row.pid);
                    continue;
                }
            }
            rowModel.set(i, row);
        }
        if (cur.length > want.length) {
            rowModel.remove(want.length, cur.length - want.length);
            cur.length = want.length;
        }
        shownPids = cur;
    }
    readonly property real totalCpu: Processes.all.reduce((s, p) => s + p.cpu, 0)

    function sortBy(k) {
        if (sortKey === k)
            descending = !descending;
        else {
            sortKey = k;
            descending = k !== "name" && k !== "user" && k !== "pid";
        }
    }

    function formatKiB(k) {
        if (k >= 1048576)
            return (k / 1048576).toFixed(2) + " " + I18n.tr("units.gb");
        if (k >= 1024)
            return (k / 1024).toFixed(k >= 102400 ? 0 : 1) + " " + I18n.tr("prefs.unit.mb");
        return k + " " + I18n.tr("prefs.unit.kb");
    }

    function formatRate(b) {
        return SystemStats.formatSpeed(b);
    }

    function summary(key) {
        if (key === "cpu")
            return {
                icon: G.chip,
                label: I18n.tr("system.cpu"),
                value: Math.round(SystemStats.cpuUsage * 100) + "%",
                frac: SystemStats.cpuUsage,
                color: Theme.error
            };
        if (key === "memory")
            return {
                icon: G.memory,
                label: I18n.tr("system.memory"),
                value: SystemStats.ramUsed.toFixed(1) + " / " + SystemStats.ramTotal.toFixed(0) + " " + I18n.tr("units.gb"),
                frac: SystemStats.ramFrac,
                color: Theme.warning
            };
        if (key === "network")
            return {
                icon: G.network,
                label: I18n.tr("prefs.tasks.network"),
                value: G.arrowDown + " " + formatRate(SystemStats.netDown),
                frac: -1,
                color: Theme.accent
            };
        return {
            icon: G.harddisk,
            label: I18n.tr("prefs.tasks.disk"),
            value: G.arrowDown + " " + formatRate(SystemStats.diskRead),
            frac: -1,
            color: Theme.accentAlt
        };
    }

    function end(sig) {
        if (!selectedProc)
            return;
        if (sig === "KILL" && armed !== "kill") {
            armed = "kill";
            disarm.restart();
            return;
        }
        armed = "";
        Processes.kill(selectedProc.pid, sig);
    }

    Timer {
        id: disarm
        interval: 3000
        onTriggered: page.armed = ""
    }

    Watch {
        target: Processes
        when: page.active && page.view === "processes"
    }

    Keys.onDeletePressed: page.end("TERM")

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 28
        anchors.rightMargin: 28
        anchors.topMargin: 22
        anchors.bottomMargin: 18
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            StyledText {
                Layout.fillWidth: true
                text: I18n.tr("prefs.page.tasks")
                font.pixelSize: 26
                font.weight: Theme.fontWeightBold
                elide: Text.ElideRight
            }

            Choice {
                options: [
                    {
                        value: "processes",
                        label: I18n.tr("prefs.tasks.processes")
                    },
                    {
                        value: "performance",
                        label: I18n.tr("prefs.tasks.performance")
                    }
                ]
                value: page.view
                onPicked: v => {
                    page.view = v;
                    PopupState.settingsPulse++;
                }
            }
        }

        // ── Summary strip ──
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            // A fixed model: the values are read in the delegate, so a new
            // reading updates the cards instead of rebuilding them (which
            // replayed their entrance every second)
            Repeater {
                model: ["cpu", "memory", "network", "disk"]

                delegate: DashCard {
                    id: summaryCard
                    required property string modelData
                    readonly property var info: page.summary(modelData)
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: 64
                    pulse: PopupState.settingsPulse

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 10

                        ArcRing {
                            visible: summaryCard.info.frac >= 0
                            Layout.preferredWidth: 34
                            Layout.preferredHeight: 34
                            thickness: 4
                            value: Math.max(0, summaryCard.info.frac)
                            color: summaryCard.info.color

                            StyledText {
                                anchors.centerIn: parent
                                text: summaryCard.info.icon
                                color: summaryCard.info.color
                                font.family: Theme.iconFontFamily
                                font.pixelSize: 13
                            }
                        }
                        StyledText {
                            visible: summaryCard.info.frac < 0
                            Layout.preferredWidth: 34
                            horizontalAlignment: Text.AlignHCenter
                            text: summaryCard.info.icon
                            color: summaryCard.info.color
                            font.family: Theme.iconFontFamily
                            font.pixelSize: 18
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                text: summaryCard.info.label
                                color: Theme.subtext
                                font.pixelSize: Theme.labelSize
                                font.weight: Theme.fontWeightBold
                                font.capitalization: Font.AllUppercase
                                font.letterSpacing: 1.0
                            }
                            StyledText {
                                Layout.fillWidth: true
                                text: summaryCard.info.value
                                font.family: Theme.iconFontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                font.weight: Theme.fontWeightBold
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }

        // ── Processes ──
        DashCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: page.view === "processes"
            pulse: PopupState.settingsPulse

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.cardPad
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    InputField {
                        id: search
                        Layout.fillWidth: true
                        icon: G.magnify
                        placeholder: I18n.tr("prefs.tasks.search")
                        liveUpdate: true
                    }
                    PillButton {
                        icon: G.account
                        text: I18n.tr("prefs.tasks.mine")
                        active: page.mineOnly
                        onClicked: page.mineOnly = !page.mineOnly
                    }
                    StyledText {
                        text: I18n.tr("prefs.tasks.count", {
                            n: page.rows.length
                        })
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 2
                    }
                }

                // Column headers
                RowLayout {
                    id: header
                    Layout.fillWidth: true
                    Layout.leftMargin: 10
                    Layout.rightMargin: 10
                    spacing: 8

                    Repeater {
                        model: [
                            {
                                key: "name",
                                label: I18n.tr("prefs.tasks.col.name"),
                                width: -1
                            },
                            {
                                key: "pid",
                                label: "PID",
                                width: 64
                            },
                            {
                                key: "user",
                                label: I18n.tr("prefs.tasks.col.user"),
                                width: 90
                            },
                            {
                                key: "threads",
                                label: I18n.tr("prefs.tasks.col.threads"),
                                width: 64
                            },
                            {
                                key: "cpu",
                                label: I18n.tr("system.cpu"),
                                width: 70
                            },
                            {
                                key: "rss",
                                label: I18n.tr("system.memory"),
                                width: 96
                            }
                        ]

                        delegate: Item {
                            id: col
                            required property var modelData
                            readonly property bool on: page.sortKey === modelData.key

                            Layout.fillWidth: modelData.width < 0
                            Layout.preferredWidth: modelData.width < 0 ? 100 : modelData.width
                            implicitHeight: 26

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.right: col.modelData.width < 0 ? undefined : parent.right
                                spacing: 4

                                StyledText {
                                    text: col.modelData.label
                                    color: col.on ? Theme.accent : Theme.subtext
                                    font.pixelSize: Theme.labelSize
                                    font.weight: Theme.fontWeightBold
                                    font.capitalization: Font.AllUppercase
                                    font.letterSpacing: 1.0
                                }
                                StyledText {
                                    visible: col.on
                                    text: page.descending ? G.arrowDown : G.arrowUp
                                    color: Theme.accent
                                    font.family: Theme.iconFontFamily
                                    font.pixelSize: 11
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.sortBy(col.modelData.key)
                            }
                        }
                    }
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: rowModel
                    boundsBehavior: Flickable.StopAtBounds
                    reuseItems: true

                    delegate: ProcessRow {
                        required property var model
                        modelData: model
                        width: list.width
                        selected: modelData.pid === page.selected
                        maxCpu: 100 * cores
                        cores: Math.max(1, SystemStats.coreUsage.length)
                        memText: modelData.rss > 0 ? page.formatKiB(modelData.rss) : "—"
                        onPicked: {
                            page.selected = modelData.pid;
                            page.forceActiveFocus();
                        }
                    }

                    StyledText {
                        anchors.centerIn: parent
                        visible: page.rows.length === 0
                        text: Processes.all.length === 0 ? I18n.tr("common.wait") : I18n.tr("common.nothingFound")
                        color: Theme.subtext
                    }
                }

                // Selected process
                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 6
                    spacing: 8

                    StyledText {
                        Layout.fillWidth: true
                        text: page.selectedProc ? page.selectedProc.cmd : I18n.tr("prefs.tasks.selectHint")
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                        elide: Text.ElideMiddle
                    }
                    PillButton {
                        visible: page.selectedProc !== null
                        icon: G.contentCopy
                        onClicked: Quickshell.clipboardText = page.selectedProc.cmd
                    }
                    PillButton {
                        enabledBtn: page.selectedProc !== null
                        icon: G.closeCircle
                        text: I18n.tr("prefs.tasks.end")
                        onClicked: page.end("TERM")
                    }
                    PillButton {
                        enabledBtn: page.selectedProc !== null
                        danger: true
                        icon: G.skull
                        text: page.armed === "kill" ? I18n.tr("common.confirm") : I18n.tr("prefs.tasks.kill")
                        active: page.armed === "kill"
                        onClicked: page.end("KILL")
                    }
                }
            }
        }

        // ── Performance ──
        Flickable {
            id: perf
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: page.view === "performance"
            clip: true
            contentHeight: perfGrid.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            GridLayout {
                id: perfGrid
                width: perf.width
                columns: 2
                rowSpacing: 12
                columnSpacing: 12
                uniformCellWidths: true

                PerfGraph {
                    icon: G.chip
                    title: I18n.tr("system.cpu")
                    value: Math.round(SystemStats.cpuUsage * 100) + "%"
                    detail: SystemStats.cpuFreq.toFixed(2) + " " + I18n.tr("units.ghz") + " · " + SystemStats.cpuTemp + "°"
                    values: SystemStats.cpuHistory
                    lineColor: Theme.error

                    // Per-core load
                    GridLayout {
                        Layout.fillWidth: true
                        columns: Math.min(8, Math.max(1, SystemStats.coreUsage.length))
                        rowSpacing: 4
                        columnSpacing: 4

                        // By count: an array model would rebuild the bars on
                        // every reading and their width never animated
                        Repeater {
                            model: SystemStats.coreUsage.length

                            delegate: Rectangle {
                                required property int index
                                readonly property real usage: SystemStats.coreUsage[index] || 0
                                Layout.fillWidth: true
                                implicitHeight: 18
                                radius: 6
                                color: Qt.alpha(Theme.text, 0.06)

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    width: parent.width * parent.usage
                                    radius: 6
                                    color: Qt.alpha(Theme.error, 0.55)

                                    Behavior on width {
                                        NumberAnimation {
                                            duration: Theme.animSlow
                                        }
                                    }
                                }
                                StyledText {
                                    anchors.centerIn: parent
                                    text: parent.index
                                    color: Theme.subtext
                                    font.pixelSize: 9
                                }
                            }
                        }
                    }

                    StyledText {
                        text: I18n.tr("prefs.tasks.loadAvg", {
                            a: SystemStats.loadAvg[0].toFixed(2),
                            b: SystemStats.loadAvg[1].toFixed(2),
                            c: SystemStats.loadAvg[2].toFixed(2)
                        })
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                }

                PerfGraph {
                    icon: G.memory
                    title: I18n.tr("system.memory")
                    value: Math.round(SystemStats.ramFrac * 100) + "%"
                    detail: SystemStats.ramUsed.toFixed(1) + " / " + SystemStats.ramTotal.toFixed(1) + " " + I18n.tr("units.gb")
                    values: SystemStats.ramHistory
                    lineColor: Theme.warning

                    StyledText {
                        text: I18n.tr("prefs.tasks.swap", {
                            used: SystemStats.swapUsed.toFixed(1),
                            total: SystemStats.swapTotal.toFixed(1)
                        })
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                }

                PerfGraph {
                    icon: G.network
                    title: I18n.tr("prefs.tasks.network")
                    value: page.formatRate(SystemStats.netDown)
                    detail: SystemStats.netIface
                    values: SystemStats.downHistory
                    values2: SystemStats.upHistory
                    maxValue: 0
                    lineColor: Theme.accent
                    lineColor2: Theme.success
                    legend: G.arrowDown + " " + page.formatRate(SystemStats.netDown)
                    legend2: G.arrowUp + " " + page.formatRate(SystemStats.netUp)
                }

                PerfGraph {
                    icon: G.harddisk
                    title: I18n.tr("prefs.tasks.disk")
                    value: page.formatRate(SystemStats.diskRead + SystemStats.diskWrite)
                    detail: I18n.tr("prefs.tasks.diskUsage", {
                        used: SystemStats.diskUsed.toFixed(0),
                        total: SystemStats.diskTotal.toFixed(0)
                    })
                    values: SystemStats.readHistory
                    values2: SystemStats.writeHistory
                    maxValue: 0
                    lineColor: Theme.accentAlt
                    lineColor2: Theme.warning
                    legend: I18n.tr("prefs.tasks.read") + " " + page.formatRate(SystemStats.diskRead)
                    legend2: I18n.tr("prefs.tasks.write") + " " + page.formatRate(SystemStats.diskWrite)
                }
            }
        }
    }
}
