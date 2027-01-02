import QtQuick
import qs.theme
import qs.services
import qs.components

// Processor, memory and temperature as concentric arcs, with the load history
Item {
    id: root

    property var opts: ({})
    readonly property var rows: [
        { label: I18n.tr("system.cpu"), value: SystemStats.cpuUsage, text: Math.round(SystemStats.cpuUsage * 100) + "%", color: Theme.accent },
        { label: I18n.tr("system.memory"), value: SystemStats.ramFrac, text: Math.round(SystemStats.ramFrac * 100) + "%", color: Theme.accentAlt },
        { label: I18n.tr("system.temp"), value: SystemStats.tempFrac, text: SystemStats.cpuTemp + "°", color: SystemStats.cpuTemp >= 80 ? Theme.error : Theme.warning }
    ]

    implicitWidth: 264
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: parent.width
        spacing: 12

        Row {
            spacing: 20

            Item {
                width: 120
                height: 120

                Repeater {
                    model: root.rows.length

                    ArcRing {
                        required property int index
                        readonly property var modelData: root.rows[index] || ({})
                        anchors.fill: parent
                        anchors.margins: index * 17
                        value: modelData.value
                        color: modelData.color
                        thickness: 10
                    }
                }
                StyledText {
                    anchors.centerIn: parent
                    text: root.rows[0].text
                    font.pixelSize: 17
                    font.weight: Theme.fontWeightBold
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Repeater {
                    model: root.rows.length

                    Row {
                        required property int index
                        readonly property var modelData: root.rows[index] || ({})
                        spacing: 8

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 8
                            height: 8
                            radius: 4
                            color: modelData.color
                        }
                        Column {
                            StyledText {
                                text: modelData.text
                                font.pixelSize: 16
                                font.weight: Theme.fontWeightBold
                            }
                            StyledText {
                                text: modelData.label
                                color: Theme.subtext
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }

        Sparkline {
            visible: root.opts.history !== false
            width: parent.width
            height: 40
            values: SystemStats.cpuHistory
            capacity: SystemStats.historySize
            lineColor: Theme.accent
        }
    }
}
