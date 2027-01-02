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

    title: I18n.tr("prefs.page.wifi")

    property string expanded: ""

    onActiveChanged: if (active) {
        Wifi.refresh();
        Wifi.scan();
    }
    Component.onCompleted: Wifi.scan()

    Timer {
        interval: 15000
        running: page.active && Wifi.enabled
        repeat: true
        onTriggered: Wifi.scan()
    }

    actions: [
        PillButton {
            icon: G.cog
            text: I18n.tr("prefs.wifi.advanced")
            onClicked: Quickshell.execDetached(["nm-connection-editor"])
        }
    ]

    SettingsCard {
        SettingRow {
            skey: "prefs.wifi.row.enabled"
            title: I18n.tr(skey)
            description: Wifi.subtitle
            icon: Wifi.icon

            Toggle {
                checked: Wifi.enabled
                onToggled: next => Wifi.setEnabled(next)
            }
        }
        SettingRow {
            skey: "prefs.wifi.row.airplane"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.wifi.hint.airplane")
            icon: G.wifiOff

            Toggle {
                checked: !Wifi.enabled && !BluetoothInfo.enabled
                onToggled: next => {
                    Wifi.setEnabled(!next);
                    BluetoothInfo.setEnabled(!next);
                }
            }
        }
    }

    SettingsCard {
        visible: Wifi.enabled
        icon: G.wifi
        title: I18n.tr("prefs.wifi.card.networks")
        trailing: Wifi.scanning ? I18n.tr("common.searching") : I18n.tr("wifi.nearby", {
            n: Wifi.networks.length
        })
        spacing: 3
        labelActions: [
            IconButton {
                size: 28
                iconSize: 14
                icon: G.refresh
                idleColor: "transparent"
                enabledBtn: !Wifi.scanning
                onClicked: Wifi.scan()
            }
        ]

        IconLabel {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            visible: Wifi.lastError !== ""
            icon: G.alert
            text: Wifi.lastError
            color: Theme.error
            pixelSize: Theme.fontSizeSmall - 2
            wrapMode: Text.Wrap
        }

        Repeater {
            model: Wifi.networks

            delegate: Rectangle {
                id: net
                required property var modelData
                readonly property bool open: page.expanded === modelData.ssid
                readonly property bool busy: Wifi.connectingTo === modelData.ssid

                Layout.fillWidth: true
                implicitHeight: open ? 100 : 52
                radius: Theme.innerRadius
                color: modelData.active ? Theme.tonal : (netArea.containsMouse ? Qt.alpha(Theme.text, 0.04) : "transparent")
                clip: true

                Behavior on implicitHeight {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    id: netArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: net.modelData.active ? Qt.ArrowCursor : Qt.PointingHandCursor
                    onClicked: {
                        const n = net.modelData;
                        if (n.active)
                            return;
                        if (n.secure && !n.known)
                            page.expanded = net.open ? "" : n.ssid;
                        else
                            Wifi.connectTo(n.ssid, "");
                    }
                }

                RowLayout {
                    x: 10
                    width: parent.width - 20
                    height: 52
                    spacing: 12

                    StyledText {
                        Layout.preferredWidth: 24
                        text: Wifi.iconFor(net.modelData.signal)
                        color: net.modelData.active ? Theme.accent : Theme.text
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 19
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        StyledText {
                            Layout.fillWidth: true
                            text: net.modelData.ssid
                            font.pixelSize: Theme.fontSizeSmall - 1
                            font.weight: net.modelData.active ? Theme.fontWeightBold : Theme.fontWeightMedium
                            elide: Text.ElideRight
                        }
                        StyledText {
                            text: I18n.tr(net.busy ? "wifi.connecting" : (net.modelData.active ? "common.connected" : (net.modelData.known ? "wifi.saved" : (net.modelData.secure ? "wifi.secured" : "wifi.open"))))
                            color: net.modelData.active ? Theme.accent : Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 3
                        }
                    }

                    StyledText {
                        visible: net.modelData.secure
                        text: G.lock
                        color: Theme.subtext
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 13
                    }
                    StyledText {
                        Layout.preferredWidth: 38
                        horizontalAlignment: Text.AlignRight
                        text: net.modelData.signal + "%"
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                    PillButton {
                        visible: net.modelData.active
                        text: I18n.tr("prefs.wifi.disconnect")
                        onClicked: Wifi.disconnect()
                    }
                    PillButton {
                        visible: net.modelData.known
                        icon: G.trash
                        danger: true
                        onClicked: Wifi.forget(net.modelData.ssid)
                    }
                }

                RowLayout {
                    visible: net.open
                    x: 46
                    y: 56
                    width: parent.width - 56
                    spacing: 8

                    InputField {
                        id: pass
                        Layout.fillWidth: true
                        icon: G.lock
                        password: true
                        placeholder: I18n.tr("wifi.password")
                        onAccepted: if (input.text !== "") {
                            Wifi.connectTo(net.modelData.ssid, input.text);
                            page.expanded = "";
                        }
                        onVisibleChanged: if (visible)
                            input.forceActiveFocus()
                    }
                    PillButton {
                        primary: true
                        text: I18n.tr("prefs.wifi.connect")
                        enabledBtn: pass.input.text.length >= 8
                        onClicked: {
                            Wifi.connectTo(net.modelData.ssid, pass.input.text);
                            page.expanded = "";
                        }
                    }
                }
            }
        }
    }
}
