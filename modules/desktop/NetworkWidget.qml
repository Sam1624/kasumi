import QtQuick
import qs.theme
import qs.services
import qs.components

// Download and upload speed with their recent history
Item {
    id: root

    // Down and up as data; the Repeater goes by their count
    readonly property var rates: [
        { arrow: "\u2193", label: I18n.tr("desktop.network.down"), value: SystemStats.netDown, tint: Theme.accent },
        { arrow: "\u2191", label: I18n.tr("desktop.network.up"), value: SystemStats.netUp, tint: Theme.accentAlt }
    ]

    property var opts: ({})

    implicitWidth: 264
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: parent.width
        spacing: 12

        Row {
            width: parent.width
            spacing: 8

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Wifi.icon
                color: Theme.accent
                font.family: Theme.iconFontFamily
                font.pixelSize: 16
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 24
                text: Wifi.connected ? Wifi.ssid : (SystemStats.netIface || I18n.tr("system.network"))
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Theme.fontWeightBold
                elide: Text.ElideRight
            }
        }

        Row {
            spacing: 12

            Repeater {
                model: root.rates.length

                Column {
                    required property int index
                    readonly property var modelData: root.rates[index] || ({})
                    width: (col.width - 12) / 2
                    spacing: 1

                    StyledText {
                        text: modelData.arrow + " " + SystemStats.formatSpeed(modelData.value)
                        color: modelData.tint
                        font.pixelSize: 19
                        font.weight: Font.Black
                    }
                    StyledText {
                        text: modelData.label
                        color: Theme.subtext
                        font.pixelSize: 11
                    }
                }
            }
        }

        Item {
            visible: root.opts.graph !== false
            width: parent.width
            height: 56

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
