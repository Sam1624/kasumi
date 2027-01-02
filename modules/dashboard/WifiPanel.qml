import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

DashCard {
    id: panel

    property bool active: false
    signal closeRequested

    property string expandedSsid: ""

    onActiveChanged: {
        if (active)
            Wifi.scan();
        else
            expandedSsid = "";
    }

    Timer {
        interval: 15000
        running: panel.active && Wifi.enabled
        repeat: true
        onTriggered: Wifi.scan()
    }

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
                icon: Wifi.icon
                title: I18n.tr("wifi.title")
                trailing: Wifi.scanning ? I18n.tr("common.searching") : (Wifi.enabled ? I18n.tr("wifi.nearby", {
                        n: Wifi.networks.length
                    }) : "")
            }

            IconButton {
                size: 28
                iconSize: 14
                icon: "󰑓"
                idleColor: "transparent"
                enabledBtn: Wifi.enabled && !Wifi.scanning
                rotation: Wifi.scanning ? 360 : 0
                onClicked: Wifi.scan()

                RotationAnimation on rotation {
                    running: Wifi.scanning
                    from: 0
                    to: 360
                    duration: 900
                    loops: Animation.Infinite
                }
            }
        }

        IconLabel {
            Layout.fillWidth: true
            visible: Wifi.lastError !== ""
            icon: "󰀦"
            text: Wifi.lastError
            color: Theme.error
            pixelSize: Theme.fontSizeSmall - 3
            elide: Text.ElideRight
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            visible: Wifi.enabled
            model: Wifi.networks
            boundsBehavior: Flickable.StopAtBounds

            add: Transition {
                NumberAnimation {
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Theme.animNormal
                }
            }

            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool open: panel.expandedSsid === modelData.ssid
                readonly property bool busy: Wifi.connectingTo === modelData.ssid

                width: list.width
                height: open ? 82 : 40
                radius: 12
                color: modelData.active ? Qt.alpha(Theme.accent, 0.16) : (rowArea.containsMouse ? Theme.surfaceHover : "transparent")
                clip: true

                Behavior on height {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animFast
                    }
                }

                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const n = row.modelData;
                        if (n.active)
                            return;
                        if (n.secure && !n.known)
                            panel.expandedSsid = row.open ? "" : n.ssid;
                        else
                            Wifi.connectTo(n.ssid, "");
                    }
                }

                RowLayout {
                    x: 10
                    width: parent.width - 16
                    height: 40
                    spacing: 10

                    StyledText {
                        text: Wifi.iconFor(row.modelData.signal)
                        color: row.modelData.active ? Theme.accent : Theme.text
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 18
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: row.modelData.ssid
                            font.pixelSize: Theme.fontSizeSmall - 2
                            font.weight: row.modelData.active ? Theme.fontWeightBold : Theme.fontWeightMedium
                            elide: Text.ElideRight
                        }
                        StyledText {
                            text: I18n.tr(row.busy ? "wifi.connecting" : (row.modelData.active ? "common.connected" : (row.modelData.known ? "wifi.saved" : (row.modelData.secure ? "wifi.secured" : "wifi.open"))))
                            color: row.modelData.active ? Theme.accent : Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 5
                        }
                    }

                    StyledText {
                        visible: row.modelData.secure
                        text: "󰌾"
                        color: Theme.subtext
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 13
                    }

                    StyledText {
                        text: row.modelData.signal + "%"
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 5
                    }

                    IconButton {
                        visible: row.modelData.active
                        size: 26
                        iconSize: 13
                        icon: "󰖪"
                        idleColor: "transparent"
                        onClicked: Wifi.disconnect()
                    }
                    IconButton {
                        visible: row.modelData.known && (rowArea.containsMouse || hovered)
                        readonly property bool hovered: forgetArea.hovered
                        size: 26
                        iconSize: 13
                        icon: "󰆴"
                        idleColor: "transparent"
                        hoverColor: Qt.alpha(Theme.error, 0.25)
                        onClicked: Wifi.forget(row.modelData.ssid)

                        HoverHandler {
                            id: forgetArea
                        }
                    }
                }

                RowLayout {
                    visible: row.open
                    x: 10
                    y: 44
                    width: parent.width - 20
                    height: 30
                    spacing: 6

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 10
                        color: Theme.base
                        border.width: 1
                        border.color: pass.activeFocus ? Theme.accent : Theme.outline

                        TextInput {
                            id: pass
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall - 2
                            echoMode: TextInput.Password
                            clip: true
                            onAccepted: {
                                Wifi.connectTo(row.modelData.ssid, text);
                                text = "";
                                panel.expandedSsid = "";
                            }
                            Keys.onEscapePressed: panel.expandedSsid = ""

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: pass.text === ""
                                text: I18n.tr("wifi.password")
                                color: Theme.subtext
                                font.pixelSize: Theme.fontSizeSmall - 2
                            }
                        }
                    }

                    IconButton {
                        size: 30
                        iconSize: 15
                        icon: "󰁔"
                        active: pass.text.length >= 8
                        onClicked: pass.accepted()
                    }

                    Connections {
                        target: row
                        function onOpenChanged() {
                            if (row.open)
                                pass.forceActiveFocus();
                        }
                    }
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !Wifi.enabled
            text: I18n.tr("wifi.off")
            color: Theme.subtext
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: Theme.fontSizeSmall - 2
        }
    }
}
