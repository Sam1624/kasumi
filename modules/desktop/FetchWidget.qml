import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services
import qs.components

// System summary in the style of a fetch tool, with the colour palette
Item {
    id: root

    property var opts: ({})
    property string kernel: ""
    property string realHost: ""
    // Demo mode: the computer's own name stays private
    readonly property string host: Demo.active ? "kasumi" : realHost
    readonly property var rows: [
        { key: I18n.tr("desktop.fetch.os"), value: HostInfo.osName },
        { key: I18n.tr("desktop.fetch.kernel"), value: kernel },
        { key: I18n.tr("desktop.fetch.wm"), value: HostInfo.wmName },
        { key: I18n.tr("desktop.fetch.shell"), value: (Quickshell.env("SHELL") || "").split("/").pop() },
        { key: I18n.tr("desktop.fetch.uptime"), value: HostInfo.uptimeText },
        { key: I18n.tr("desktop.fetch.memory"), value: SystemStats.ramUsed.toFixed(1) + " / " + Math.round(SystemStats.ramTotal) + " GB" }
    ]

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    FileView {
        path: "/proc/sys/kernel/osrelease"
        onLoaded: root.kernel = text().trim()
    }
    FileView {
        path: "/proc/sys/kernel/hostname"
        onLoaded: root.realHost = text().trim()
    }

    Row {
        id: row
        spacing: 20

        StyledText {
            visible: root.opts.icon !== false
            anchors.verticalCenter: parent.verticalCenter
            text: HostInfo.osIcon
            color: Theme.accent
            font.family: Theme.iconFontFamily
            font.pixelSize: 84
        }

        Column {
            spacing: 4

            StyledText {
                textFormat: Text.StyledText
                text: HostInfo.userName + "<font color=\"" + Theme.accent + "\">@</font>" + root.host
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Theme.fontWeightBold
            }
            Rectangle {
                width: 150
                height: 2
                radius: 1
                color: Qt.alpha(Theme.text, 0.12)
            }

            Repeater {
                model: root.rows

                Row {
                    required property var modelData
                    spacing: 10

                    StyledText {
                        width: 70
                        text: modelData.key
                        color: Theme.accent
                        font.pixelSize: 13
                        font.weight: Theme.fontWeightBold
                    }
                    StyledText {
                        text: modelData.value
                        font.pixelSize: 13
                    }
                }
            }

            Item {
                visible: colours.visible
                width: 1
                height: 4
            }

            Row {
                id: colours
                visible: root.opts.palette !== false
                spacing: 6

                Repeater {
                    model: [WallustColors.color1, WallustColors.color2, WallustColors.color3, WallustColors.color4, WallustColors.color5, WallustColors.color6, WallustColors.color7]

                    Rectangle {
                        required property color modelData
                        width: 18
                        height: 18
                        radius: 6
                        color: modelData
                    }
                }
            }
        }
    }
}
