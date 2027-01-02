import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: page

    property bool active: false
    property int gap: 10
    property int armedPid: -1

    spacing: gap

    Watch {
        target: Processes
        when: page.active
    }

    onActiveChanged: if (!active)
        armedPid = -1

    Timer {
        id: disarm
        interval: 3000
        onTriggered: page.armedPid = -1
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: page.gap

        StatRing {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            icon: "󰻠"
            title: I18n.tr("system.cpu")
            value: SystemStats.cpuUsage
            centerText: Math.round(SystemStats.cpuUsage * 100) + "%"
            detail: SystemStats.cpuFreq.toFixed(2) + " " + I18n.tr("units.ghz")
            ringColor: Theme.error
        }

        StatRing {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            icon: "󰍛"
            title: I18n.tr("system.memory")
            value: SystemStats.ramFrac
            centerText: Math.round(SystemStats.ramFrac * 100) + "%"
            detail: SystemStats.ramUsed.toFixed(1) + " / " + SystemStats.ramTotal.toFixed(0) + " " + I18n.tr("units.gb")
            ringColor: Theme.warning
        }

        StatRing {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            icon: "󰢮"
            title: I18n.tr("system.gpu")
            value: Math.max(0, SystemStats.gpuUsage) / 100
            centerText: SystemStats.gpuUsage >= 0 ? SystemStats.gpuUsage + "%" : "—"
            detail: I18n.tr(SystemStats.gpuUsage >= 0 ? "system.gpuIntegrated" : "common.noData")
            ringColor: Theme.accentAlt
        }

        StatRing {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            icon: "󰔏"
            title: I18n.tr("system.temp")
            value: SystemStats.tempFrac
            centerText: SystemStats.cpuTemp + "°"
            detail: SystemStats.tempState
            ringColor: SystemStats.cpuTemp >= 80 ? Theme.error : (SystemStats.cpuTemp >= 65 ? Theme.warning : Theme.accent)
        }
    }

    DashCard {
        Layout.fillWidth: true
        implicitHeight: 128

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.cardPad
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                DashLabel {
                    Layout.fillWidth: true
                    icon: ""
                    title: I18n.tr("system.load")
                }

                Row {
                    spacing: 5
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        height: 3
                        radius: 1.5
                        color: Theme.error
                    }
                    StyledText {
                        text: "CPU"
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                }

                Row {
                    spacing: 5
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        height: 3
                        radius: 1.5
                        color: Theme.warning
                    }
                    StyledText {
                        text: "RAM"
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Repeater {
                    model: 3
                    delegate: Rectangle {
                        required property int index
                        y: parent.height * (index + 1) / 4
                        width: parent.width
                        height: 1
                        color: Theme.outline
                    }
                }

                Sparkline {
                    anchors.fill: parent
                    values: SystemStats.ramHistory
                    capacity: SystemStats.historySize
                    lineColor: Theme.warning
                    fillOpacity: 0.12
                }

                Sparkline {
                    anchors.fill: parent
                    values: SystemStats.cpuHistory
                    capacity: SystemStats.historySize
                    lineColor: Theme.error
                    fillOpacity: 0.22
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: page.gap

        DashCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 3
            implicitHeight: 120

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.cardPad
                spacing: 4

                DashLabel {
                    Layout.fillWidth: true
                    icon: Wifi.icon
                    title: I18n.tr("system.network")
                    trailing: Wifi.connected ? Wifi.ssid : SystemStats.netIface
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    IconLabel {
                        icon: ""
                        spaces: 1
                        text: SystemStats.formatSpeed(SystemStats.netDown)
                        color: Theme.accent
                        pixelSize: Theme.fontSizeLarge
                        weight: Font.Black
                    }
                    IconLabel {
                        icon: ""
                        spaces: 1
                        text: SystemStats.formatSpeed(SystemStats.netUp)
                        color: Theme.accentAlt
                        pixelSize: Theme.fontSizeLarge
                        weight: Font.Black
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Sparkline {
                        anchors.fill: parent
                        values: SystemStats.downHistory
                        capacity: SystemStats.historySize
                        maxValue: 0
                        lineColor: Theme.accent
                    }

                    Sparkline {
                        anchors.fill: parent
                        values: SystemStats.upHistory
                        capacity: SystemStats.historySize
                        maxValue: 0
                        lineColor: Theme.accentAlt
                        fillOpacity: 0.1
                        lineWidth: 1.5
                    }
                }
            }
        }

        DashCard {
            Layout.fillWidth: true
            Layout.preferredWidth: 2
            implicitHeight: 120

            readonly property color batColor: BatteryInfo.charging ? Theme.success : (BatteryInfo.low ? Theme.error : Theme.accent)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.cardPad
                spacing: 10

                Meter {
                    Layout.fillWidth: true
                    icon: ""
                    title: I18n.tr("system.disk", {
                        path: "/"
                    })
                    detail: Math.round(SystemStats.diskUsed) + " / " + Math.round(SystemStats.diskTotal) + " " + I18n.tr("units.gb")
                    value: SystemStats.diskFrac
                    barColor: Theme.accentAlt
                }

                Meter {
                    Layout.fillWidth: true
                    icon: BatteryInfo.icon
                    title: I18n.tr("system.battery")
                    detail: BatteryInfo.available ? BatteryInfo.percent + "% · " + BatteryInfo.statusText : BatteryInfo.statusText
                    value: BatteryInfo.percent / 100
                    barColor: parent.parent.batColor
                }
            }
        }
    }

    DashCard {
        Layout.fillWidth: true
        implicitHeight: procCol.implicitHeight + 28

        ColumnLayout {
            id: procCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.cardPad
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                DashLabel {
                    Layout.fillWidth: false
                    Layout.preferredWidth: implicitWidth
                    icon: ""
                    title: I18n.tr("system.processes")
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 26
                    radius: 13
                    color: Qt.alpha(Theme.base, 0.5)
                    border.width: 1
                    border.color: procSearch.activeFocus ? Qt.alpha(Theme.accent, 0.6) : "transparent"

                    TextInput {
                        id: procSearch
                        anchors.fill: parent
                        anchors.leftMargin: 26
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall - 3
                        clip: true
                        text: Processes.filter
                        onTextChanged: Processes.filter = text
                        Keys.onEscapePressed: {
                            text = "";
                            focus = false;
                        }
                    }
                    StyledText {
                        x: 9
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰍉"
                        color: Theme.subtext
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 12
                    }
                    StyledText {
                        x: 26
                        anchors.verticalCenter: parent.verticalCenter
                        visible: procSearch.text === "" && !procSearch.activeFocus
                        text: I18n.tr("system.searchPlaceholder")
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                }

                Repeater {
                    model: [["cpu", "CPU"], ["mem", "RAM"]]
                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool on: Processes.sortBy === modelData[0]
                        implicitWidth: sortText.implicitWidth + 16
                        implicitHeight: 24
                        radius: 12
                        color: on ? Theme.accent : (sortArea.containsMouse ? Theme.overlay : "transparent")

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animFast
                            }
                        }

                        StyledText {
                            id: sortText
                            anchors.centerIn: parent
                            text: parent.modelData[1]
                            color: parent.on ? Theme.base : Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 4
                            font.weight: Theme.fontWeightBold
                        }
                        MouseArea {
                            id: sortArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Processes.sortBy = parent.modelData[0]
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                implicitHeight: Processes.count * 28

                Column {
                    anchors.fill: parent
                    spacing: 2

                    // By row number: the rows stay (with their hover) and show
                    // whatever process is at that place after a refresh
                    Repeater {
                        model: Processes.rows.length

                        delegate: Rectangle {
                            id: procRow
                            required property int index
                            readonly property var modelData: Processes.rows[index] || ({
                                    pid: -1,
                                    name: "",
                                    children: 0,
                                    depth: 0,
                                    cpu: 0,
                                    mem: 0
                                })
                            readonly property bool armed: page.armedPid === modelData.pid
                            readonly property bool open: !!Processes.expanded[modelData.pid]

                            width: parent.width
                            height: 26
                            radius: 9
                            color: armed ? Qt.alpha(Theme.error, 0.18) : (rowHover.hovered ? Qt.alpha(Theme.text, 0.06) : "transparent")

                            HoverHandler {
                                id: rowHover
                            }

                            MouseArea {
                                anchors.fill: parent
                                enabled: procRow.modelData.children > 0
                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: Processes.toggleExpanded(procRow.modelData.pid)
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 6 + procRow.modelData.depth * 14
                                anchors.rightMargin: 4
                                spacing: 8

                                StyledText {
                                    Layout.preferredWidth: 12
                                    text: procRow.modelData.children > 0 ? "󰅂" : (procRow.modelData.depth > 0 ? "└" : "")
                                    color: Theme.subtext
                                    font.family: Theme.iconFontFamily
                                    font.pixelSize: 12
                                    rotation: procRow.open ? 90 : 0

                                    Behavior on rotation {
                                        NumberAnimation {
                                            duration: Theme.animFast
                                        }
                                    }
                                }

                                StyledText {
                                    Layout.fillWidth: true
                                    text: procRow.modelData.name + (procRow.modelData.children > 0 ? "  ·" + procRow.modelData.children : "")
                                    font.pixelSize: Theme.fontSizeSmall - 2
                                    elide: Text.ElideRight
                                }

                                StyledText {
                                    text: procRow.modelData.pid
                                    color: Theme.subtext
                                    font.pixelSize: Theme.fontSizeSmall - 5
                                }

                                Rectangle {
                                    Layout.preferredWidth: 54
                                    implicitHeight: 4
                                    radius: 2
                                    color: Theme.overlay

                                    Rectangle {
                                        height: parent.height
                                        radius: 2
                                        width: parent.width * Math.min(1, (Processes.sortBy === "mem" ? procRow.modelData.mem * 4 : procRow.modelData.cpu) / 100)
                                        color: Processes.sortBy === "mem" ? Theme.accentAlt : Theme.error

                                        Behavior on width {
                                            NumberAnimation {
                                                duration: Theme.animNormal
                                            }
                                        }
                                    }
                                }

                                StyledText {
                                    Layout.preferredWidth: 42
                                    horizontalAlignment: Text.AlignRight
                                    text: procRow.modelData.cpu.toFixed(1) + "%"
                                    color: Processes.sortBy === "cpu" ? Theme.text : Theme.subtext
                                    font.pixelSize: Theme.fontSizeSmall - 3
                                }

                                StyledText {
                                    Layout.preferredWidth: 40
                                    horizontalAlignment: Text.AlignRight
                                    text: procRow.modelData.mem.toFixed(1) + "%"
                                    color: Processes.sortBy === "mem" ? Theme.text : Theme.subtext
                                    font.pixelSize: Theme.fontSizeSmall - 3
                                }

                                IconButton {
                                    size: 22
                                    iconSize: 11
                                    icon: procRow.armed ? "" : ""
                                    idleColor: "transparent"
                                    hoverColor: Qt.alpha(Theme.error, 0.3)
                                    opacity: rowHover.hovered || procRow.armed ? 1 : 0
                                    onClicked: {
                                        if (procRow.armed) {
                                            Processes.kill(procRow.modelData.pid);
                                            page.armedPid = -1;
                                        } else {
                                            page.armedPid = procRow.modelData.pid;
                                            disarm.restart();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                StyledText {
                    anchors.centerIn: parent
                    visible: Processes.rows.length === 0 && Processes.all.length > 0
                    text: I18n.tr("common.nothingFound")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 3
                }
            }
        }
    }
}
