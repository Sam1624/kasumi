import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.bluetooth")

    readonly property var paired: BluetoothInfo.devices.filter(d => d.paired)
    readonly property var others: BluetoothInfo.devices.filter(d => !d.paired)

    Watch {
        target: BluetoothInfo
        when: page.active
    }

    // BluetoothInfo polls the device list while listWatchers > 0
    onActiveChanged: BluetoothInfo.listWatchers += active ? 1 : -1
    Component.onCompleted: if (active)
        BluetoothInfo.listWatchers += 1
    Component.onDestruction: if (active)
        BluetoothInfo.listWatchers = Math.max(0, BluetoothInfo.listWatchers - 1)

    actions: [
        PillButton {
            visible: BluetoothInfo.enabled
            icon: G.magnify
            text: BluetoothInfo.discovering ? I18n.tr("common.searching") : I18n.tr("prefs.bluetooth.scan")
            enabledBtn: !BluetoothInfo.discovering
            onClicked: BluetoothInfo.discover()
        }
    ]

    SettingsCard {
        SettingRow {
            skey: "prefs.bluetooth.row.enabled"
            title: I18n.tr(skey)
            description: BluetoothInfo.subtitle
            icon: BluetoothInfo.icon

            Toggle {
                checked: BluetoothInfo.enabled
                onToggled: next => BluetoothInfo.setEnabled(next)
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            Layout.bottomMargin: 4
            visible: !BluetoothInfo.enabled
            text: I18n.tr("prefs.bluetooth.offHint")
            wrapMode: Text.WordWrap
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
        }
    }

    SettingsCard {
        visible: BluetoothInfo.enabled
        icon: G.bluetooth
        title: I18n.tr("prefs.bluetooth.card.paired")
        trailing: String(page.paired.length)
        spacing: 3

        Repeater {
            model: page.paired
            delegate: BtDeviceRow {}
        }

        StyledText {
            Layout.leftMargin: 8
            visible: page.paired.length === 0
            text: I18n.tr("prefs.bluetooth.noPaired")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
        }
    }

    SettingsCard {
        visible: BluetoothInfo.enabled
        icon: G.magnify
        title: I18n.tr("prefs.bluetooth.card.nearby")
        trailing: BluetoothInfo.discovering ? I18n.tr("common.searching") : String(page.others.length)
        spacing: 3

        Repeater {
            model: page.others
            delegate: BtDeviceRow {}
        }

        StyledText {
            Layout.leftMargin: 8
            visible: page.others.length === 0
            text: I18n.tr("prefs.bluetooth.scanHint")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
            wrapMode: Text.Wrap
        }
    }
}
