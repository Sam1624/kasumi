import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

DashCard {
    id: panel

    property bool active: false
    signal closeRequested

    Watch {
        target: BluetoothInfo
        when: panel.active
    }

    onActiveChanged: BluetoothInfo.listWatchers = Math.max(0, BluetoothInfo.listWatchers + (active ? 1 : -1))
    Component.onDestruction: if (active)
        BluetoothInfo.listWatchers = Math.max(0, BluetoothInfo.listWatchers - 1)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.cardPad
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            IconButton {
                size: 28
                iconSize: 15
                icon: "󰅁"
                idleColor: "transparent"
                onClicked: panel.closeRequested()
            }

            DashLabel {
                Layout.fillWidth: true
                icon: BluetoothInfo.icon
                title: "Bluetooth"
                trailing: BluetoothInfo.discovering ? I18n.tr("common.searching") : ""
            }

            IconButton {
                size: 28
                iconSize: 14
                icon: "󰐕"
                idleColor: "transparent"
                active: BluetoothInfo.discovering
                enabledBtn: BluetoothInfo.enabled
                onClicked: BluetoothInfo.discover()
            }
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            visible: BluetoothInfo.devices.length > 0
            model: BluetoothInfo.devices
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool busy: BluetoothInfo.busyMac === modelData.mac

                width: list.width
                height: 44
                radius: 12
                color: modelData.connected ? Qt.alpha(Theme.accent, 0.16) : (rowHover.hovered ? Theme.surfaceHover : "transparent")

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animFast
                    }
                }

                HoverHandler {
                    id: rowHover
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 6
                    spacing: 10

                    StyledText {
                        text: row.modelData.icon
                        color: row.modelData.connected ? Theme.accent : Theme.text
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 19
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            font.pixelSize: Theme.fontSizeSmall - 2
                            font.weight: row.modelData.connected ? Theme.fontWeightBold : Theme.fontWeightMedium
                            elide: Text.ElideRight
                        }
                        StyledText {
                            text: I18n.tr(row.busy ? "common.wait" : (row.modelData.connected ? "common.connected" : (row.modelData.paired ? "bt.paired" : "bt.new")))
                            color: row.modelData.connected ? Theme.accent : Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 5
                        }
                    }

                    Row {
                        visible: row.modelData.battery >= 0
                        spacing: 4

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.battery > 60 ? "󰁹" : (row.modelData.battery > 25 ? "󰁾" : "󰁻")
                            color: row.modelData.battery <= 20 ? Theme.error : Theme.subtext
                            font.family: Theme.iconFontFamily
                            font.pixelSize: 14
                        }
                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.battery + "%"
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 4
                        }
                    }

                    IconButton {
                        size: 28
                        iconSize: 14
                        icon: row.modelData.connected ? "󰂲" : "󰂱"
                        idleColor: "transparent"
                        enabledBtn: BluetoothInfo.enabled && !row.busy
                        onClicked: row.modelData.connected ? BluetoothInfo.disconnectDevice(row.modelData.mac) : BluetoothInfo.connectDevice(row.modelData.mac)
                    }

                    IconButton {
                        visible: row.modelData.paired && rowHover.hovered
                        size: 28
                        iconSize: 13
                        icon: "󰆴"
                        idleColor: "transparent"
                        hoverColor: Qt.alpha(Theme.error, 0.25)
                        onClicked: BluetoothInfo.forgetDevice(row.modelData.mac)
                    }
                }
            }
        }

        Column {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: BluetoothInfo.devices.length === 0
            spacing: 6

            StyledText {
                width: parent.width
                text: I18n.tr(!BluetoothInfo.enabled ? "bt.off" : "bt.empty")
                color: Theme.subtext
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall - 3
            }
        }
    }
}
