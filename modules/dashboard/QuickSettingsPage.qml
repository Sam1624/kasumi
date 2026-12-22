import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components

ColumnLayout {
    id: page

    property bool active: false
    property int gap: 10
    property string armed: ""
    property string panel: ""
    readonly property bool airplane: !Wifi.enabled && !BluetoothInfo.enabled

    spacing: gap

    onActiveChanged: {
        if (active)
            Wifi.refresh();
        else {
            armed = "";
            panel = "";
        }
    }

    Watch {
        target: BluetoothInfo
        when: page.active
    }

    function toggleAirplane() {
        const turnOn = page.airplane;
        Wifi.setEnabled(turnOn);
        BluetoothInfo.setEnabled(turnOn);
    }

    function session(id) {
        if (Session.isDangerous(id) && armed !== id) {
            armed = id;
            armTimer.restart();
            return;
        }
        armed = "";
        armTimer.stop();
        PopupState.closeAll();
        Session.run(id);
    }

    Timer {
        id: armTimer
        interval: 3000
        onTriggered: page.armed = ""
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 3
        columnSpacing: 8
        rowSpacing: 8
        uniformCellWidths: true

        QuickTile {
            Layout.fillWidth: true
            icon: Wifi.icon
            title: "Wi-Fi"
            subtitle: Wifi.subtitle
            active: Wifi.enabled
            expandable: true
            expanded: page.panel === "wifi"
            onClicked: Wifi.toggle()
            onExpandClicked: page.panel = page.panel === "wifi" ? "" : "wifi"
        }

        QuickTile {
            Layout.fillWidth: true
            icon: BluetoothInfo.icon
            title: "Bluetooth"
            subtitle: BluetoothInfo.subtitle
            active: BluetoothInfo.enabled
            expandable: true
            expanded: page.panel === "bt"
            onClicked: BluetoothInfo.toggle()
            onExpandClicked: page.panel = page.panel === "bt" ? "" : "bt"
        }

        QuickTile {
            Layout.fillWidth: true
            icon: Notifications.dnd ? "" : ""
            title: I18n.tr("settings.dnd")
            subtitle: I18n.tr(Notifications.dnd ? "common.on" : "common.off")
            active: Notifications.dnd
            onClicked: Notifications.toggleDnd()
        }

        QuickTile {
            Layout.fillWidth: true
            icon: ""
            title: I18n.tr("settings.nightLight")
            subtitle: NightLight.enabled ? Config.nightTemp + " K" : I18n.tr("common.off")
            active: NightLight.enabled
            onClicked: NightLight.toggle()
        }

        QuickTile {
            Layout.fillWidth: true
            icon: Audio.micIcon
            title: I18n.tr("settings.mic")
            subtitle: Audio.micMuted ? I18n.tr("settings.micMuted") : Math.round(Audio.micVolume * 100) + "%"
            active: !Audio.micMuted
            onClicked: Audio.toggleMicMute()
        }

        QuickTile {
            Layout.fillWidth: true
            icon: ""
            title: I18n.tr("settings.caffeine")
            subtitle: Caffeine.enabled ? I18n.tr("settings.caffeineOn") : I18n.tr("common.off")
            active: Caffeine.enabled
            onClicked: Caffeine.toggle()
        }
    }

    Item {
        id: lower
        Layout.fillWidth: true
        implicitHeight: mainCol.implicitHeight
        clip: true

        ColumnLayout {
            id: mainCol
            width: parent.width
            spacing: page.gap
            x: page.panel === "" ? 0 : -width * 0.3
            opacity: page.panel === "" ? 1 : 0
            visible: opacity > 0

            Behavior on x {
                NumberAnimation {
                    duration: Theme.animPanel
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveEmphasized
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animNormal
                }
            }
            DashCard {
                Layout.fillWidth: true
                implicitHeight: slidersCol.implicitHeight + 28

                ColumnLayout {
                    id: slidersCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Theme.cardPad
                    spacing: 8

                    QuickSlider {
                        Layout.fillWidth: true
                        icon: Audio.icon
                        value: Audio.muted ? 0 : Audio.volume
                        onMoved: v => Audio.setVolume(v)
                        onIconClicked: Audio.toggleMute()
                    }

                    QuickSlider {
                        Layout.fillWidth: true
                        icon: Audio.micIcon
                        value: Audio.micMuted ? 0 : Audio.micVolume
                        onMoved: v => Audio.setMicVolume(v)
                        onIconClicked: Audio.toggleMicMute()
                    }

                    QuickSlider {
                        Layout.fillWidth: true
                        visible: Backlight.available
                        icon: "󰃠"
                        value: Backlight.brightness
                        onMoved: v => Backlight.setBrightness(v)
                    }
                }
            }

            DashCard {
                Layout.fillWidth: true
                implicitHeight: profileCol.implicitHeight + 28

                ColumnLayout {
                    id: profileCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Theme.cardPad
                    spacing: 8

                    DashLabel {
                        Layout.fillWidth: true
                        icon: "\uDB81\uDCC5"
                        title: I18n.tr("settings.powerMode")
                        trailing: I18n.tr(PowerProfiles.profile === PowerProfile.PowerSaver ? "settings.power.saver" : (PowerProfiles.profile === PowerProfile.Performance ? "settings.power.performance" : "settings.power.balanced"))
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: I18n.tr("settings.power.saver")
                            active: PowerProfiles.profile === PowerProfile.PowerSaver
                            onClicked: PowerProfiles.profile = PowerProfile.PowerSaver
                        }

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: I18n.tr("settings.power.balanced")
                            active: PowerProfiles.profile === PowerProfile.Balanced
                            onClicked: PowerProfiles.profile = PowerProfile.Balanced
                        }

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            visible: PowerProfiles.hasPerformanceProfile
                            icon: ""
                            label: I18n.tr("settings.power.performanceShort")
                            active: PowerProfiles.profile === PowerProfile.Performance
                            onClicked: PowerProfiles.profile = PowerProfile.Performance
                        }
                    }
                }
            }

            DashCard {
                Layout.fillWidth: true
                implicitHeight: langRow.implicitHeight + 24

                RowLayout {
                    id: langRow
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: Theme.cardPad
                    anchors.rightMargin: 12
                    spacing: 6

                    StyledText {
                        text: "󰗊"
                        color: Theme.accent
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 15
                    }

                    StyledText {
                        Layout.fillWidth: true
                        Layout.leftMargin: 1
                        text: I18n.tr("settings.language")
                        color: Theme.subtext
                        font.pixelSize: Theme.labelSize
                        font.weight: Theme.fontWeightBold
                        font.capitalization: Font.AllUppercase
                        font.letterSpacing: 1.2
                    }

                    Repeater {
                        model: I18n.languages

                        delegate: Rectangle {
                            id: langChip
                            required property var modelData
                            readonly property bool active: I18n.language === modelData.code

                            implicitWidth: langLabel.implicitWidth + 22
                            implicitHeight: 26
                            radius: 13
                            color: active ? Theme.accent : (langArea.containsMouse ? Qt.alpha(Theme.text, 0.09) : Qt.alpha(Theme.text, 0.04))

                            Behavior on color {
                                ColorAnimation {
                                    duration: Theme.animFast
                                }
                            }

                            StyledText {
                                id: langLabel
                                anchors.centerIn: parent
                                text: langChip.modelData.name
                                color: langChip.active ? Theme.base : Theme.text
                                font.pixelSize: Theme.fontSizeSmall - 2
                                font.weight: Theme.fontWeightMedium
                            }

                            MouseArea {
                                id: langArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: I18n.setLanguage(langChip.modelData.code)
                            }
                        }
                    }

                    Rectangle {
                        Layout.leftMargin: 6
                        implicitWidth: allRow.implicitWidth + 22
                        implicitHeight: 26
                        radius: 13
                        color: allArea.containsMouse ? Theme.accent : Theme.tonal

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animFast
                            }
                        }

                        Row {
                            id: allRow
                            anchors.centerIn: parent
                            spacing: 6

                            StyledText {
                                text: "\uDB81\uDC93"
                                color: allArea.containsMouse ? Theme.base : Theme.accent
                                font.family: Theme.iconFontFamily
                                font.pixelSize: 13
                            }
                            StyledText {
                                text: I18n.tr("prefs.open")
                                color: allArea.containsMouse ? Theme.base : Theme.accent
                                font.pixelSize: Theme.fontSizeSmall - 2
                                font.weight: Theme.fontWeightMedium
                            }
                        }

                        MouseArea {
                            id: allArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                PopupState.closeAll();
                                PopupState.openSettings("");
                            }
                        }
                    }
                }
            }

            DashCard {
                Layout.fillWidth: true
                implicitHeight: actionsCol.implicitHeight + 28

                ColumnLayout {
                    id: actionsCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Theme.cardPad
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 2
                        visible: ColorPicker.history.length > 0
                        spacing: 6

                        StyledText {
                            text: "󰈊"
                            color: Theme.accent
                            font.family: Theme.iconFontFamily
                            font.pixelSize: 15
                        }

                        Repeater {
                            model: ColorPicker.history

                            delegate: Rectangle {
                                required property string modelData
                                implicitWidth: 22
                                implicitHeight: 22
                                radius: 11
                                color: modelData
                                border.width: chipArea.containsMouse ? 2 : 1
                                border.color: chipArea.containsMouse ? Theme.text : Theme.outline
                                scale: chipArea.pressed ? 0.85 : (chipArea.containsMouse ? 1.15 : 1)

                                Behavior on scale {
                                    NumberAnimation {
                                        duration: Theme.animFast
                                        easing.type: Easing.OutBack
                                    }
                                }

                                MouseArea {
                                    id: chipArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: mouse => ColorPicker.copy(parent.modelData, mouse.button === Qt.RightButton)
                                }
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        StyledText {
                            text: I18n.tr("settings.pickerHint")
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 5
                        }

                        IconButton {
                            size: 22
                            iconSize: 11
                            icon: "󰆴"
                            idleColor: "transparent"
                            onClicked: ColorPicker.clear()
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: I18n.tr("session.screenshot")
                            onClicked: {
                                PopupState.closeAll();
                                Session.screenshot();
                            }
                        }

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: I18n.tr("colorPicker.app")
                            onClicked: {
                                PopupState.closeAll();
                                Session.colorPicker();
                            }
                        }

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: I18n.tr("settings.action.airplane")
                            active: page.airplane
                            onClicked: page.toggleAirplane()
                        }

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: I18n.tr("settings.action.lockShort")
                            onClicked: page.session("lock")
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: I18n.tr("session.sleep")
                            onClicked: page.session("sleep")
                        }

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: page.armed === "logout" ? I18n.tr("common.confirm") : I18n.tr("session.logout")
                            active: page.armed === "logout"
                            onClicked: page.session("logout")
                        }

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: page.armed === "reboot" ? I18n.tr("common.confirm") : I18n.tr("session.reboot")
                            active: page.armed === "reboot"
                            onClicked: page.session("reboot")
                        }

                        ProfileButton {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            icon: ""
                            label: page.armed === "poweroff" ? I18n.tr("common.confirm") : I18n.tr("session.poweroff")
                            active: page.armed === "poweroff"
                            onClicked: page.session("poweroff")
                        }
                    }
                }
            }
        }

        WifiPanel {
            width: parent.width
            height: parent.height
            x: page.panel === "wifi" ? 0 : parent.width
            opacity: page.panel === "wifi" ? 1 : 0
            visible: opacity > 0
            active: page.active && page.panel === "wifi"
            onCloseRequested: page.panel = ""

            Behavior on x {
                NumberAnimation {
                    duration: Theme.animPanel
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveEmphasized
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animNormal
                }
            }
        }

        BluetoothPanel {
            width: parent.width
            height: parent.height
            x: page.panel === "bt" ? 0 : parent.width
            opacity: page.panel === "bt" ? 1 : 0
            visible: opacity > 0
            active: page.active && page.panel === "bt"
            onCloseRequested: page.panel = ""

            Behavior on x {
                NumberAnimation {
                    duration: Theme.animPanel
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveEmphasized
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animNormal
                }
            }
        }
    }
}
