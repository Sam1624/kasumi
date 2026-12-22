import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "glyphs.js" as G

// One Bluetooth device with connect / disconnect / forget.
Rectangle {
    id: dev
    required property var modelData
    readonly property bool busy: BluetoothInfo.busyMac === modelData.mac

    Layout.fillWidth: true
    implicitHeight: 54
    radius: Theme.innerRadius
    color: modelData.connected ? Theme.tonal : (devHover.hovered ? Qt.alpha(Theme.text, 0.04) : "transparent")

    HoverHandler {
        id: devHover
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 12

        StyledText {
            Layout.preferredWidth: 24
            text: dev.modelData.icon
            color: dev.modelData.connected ? Theme.accent : Theme.text
            font.family: Theme.iconFontFamily
            font.pixelSize: 19
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            StyledText {
                Layout.fillWidth: true
                text: dev.modelData.name
                font.pixelSize: Theme.fontSizeSmall - 1
                font.weight: dev.modelData.connected ? Theme.fontWeightBold : Theme.fontWeightMedium
                elide: Text.ElideRight
            }
            StyledText {
                text: dev.busy ? I18n.tr("common.wait") : (dev.modelData.connected ? I18n.tr("common.connected") + (dev.modelData.battery >= 0 ? " · " + dev.modelData.battery + "%" : "") : (dev.modelData.paired ? I18n.tr("bt.paired") : dev.modelData.mac))
                color: dev.modelData.connected ? Theme.accent : Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 3
            }
        }

        PillButton {
            text: I18n.tr(dev.modelData.connected ? "prefs.bluetooth.disconnect" : "prefs.bluetooth.connect")
            primary: !dev.modelData.connected
            enabledBtn: !dev.busy
            onClicked: dev.modelData.connected ? BluetoothInfo.disconnectDevice(dev.modelData.mac) : BluetoothInfo.connectDevice(dev.modelData.mac)
        }
        PillButton {
            visible: dev.modelData.paired
            icon: G.trash
            danger: true
            enabledBtn: !dev.busy
            onClicked: BluetoothInfo.forgetDevice(dev.modelData.mac)
        }
    }
}
