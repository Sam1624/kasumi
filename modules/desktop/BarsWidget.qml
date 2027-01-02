import QtQuick
import qs.theme
import qs.services
import qs.components

// System stats as thin bars, a compact alternative to the rings.
Item {
    id: root

    // Bars as data; the Repeater goes by their count so readings update them
    readonly property var bars: [
        { icon: "\uF4BC", label: I18n.tr("system.cpu"), value: SystemStats.cpuUsage, text: Math.round(SystemStats.cpuUsage * 100) + "%", color: Theme.accent },
        { icon: "\uDB80\uDF5B", label: I18n.tr("system.memory"), value: SystemStats.ramFrac, text: SystemStats.ramUsed.toFixed(1) + " / " + Math.round(SystemStats.ramTotal) + " GB", color: Theme.accentAlt },
        { key: "disk", icon: "\uDB80\uDECA", label: I18n.tr("prefs.tasks.disk"), value: SystemStats.diskFrac, text: Math.round(SystemStats.diskFrac * 100) + "%", color: Theme.success },
        { icon: "\uDB81\uDD0F", label: I18n.tr("system.temp"), value: SystemStats.tempFrac, text: SystemStats.cpuTemp + "°C", color: SystemStats.cpuTemp >= 80 ? Theme.error : Theme.warning }
    ].filter(r => root.opts.disk !== false || r.key !== "disk")

    property var opts: ({})

    implicitWidth: 264
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: parent.width
        spacing: 12

        Row {
            visible: root.opts.header !== false
            width: parent.width

            StyledText {
                width: parent.width - uptime.implicitWidth
                text: HostInfo.osName
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Theme.fontWeightBold
            }
            StyledText {
                id: uptime
                anchors.verticalCenter: parent.verticalCenter
                text: HostInfo.uptimeText
                color: Theme.subtext
                font.pixelSize: 11
            }
        }

        Repeater {
            model: root.bars.length

            Column {
                required property int index
                readonly property var modelData: root.bars[index] || ({})
                width: parent.width
                spacing: 5

                Row {
                    width: parent.width
                    spacing: 8

                    StyledText {
                        text: modelData.icon
                        color: modelData.color
                        font.family: Theme.iconFontFamily
                    }
                    StyledText {
                        width: parent.width - 30 - val.implicitWidth
                        text: modelData.label
                        color: Theme.subtext
                    }
                    StyledText {
                        id: val
                        text: modelData.text
                        font.weight: Theme.fontWeightMedium
                    }
                }
                Rectangle {
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Qt.alpha(Theme.text, 0.08)

                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, modelData.value))
                        height: parent.height
                        radius: 3
                        color: modelData.color

                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.animSlow
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
        }
    }
}
