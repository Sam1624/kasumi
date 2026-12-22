import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components

Item {
    id: root

    required property LockContext ctx
    property bool preview: false
    signal closeRequested

    readonly property string userName: {
        const u = HostInfo.userName;
        return u ? u.charAt(0).toUpperCase() + u.slice(1) : "";
    }
    property bool shown: false
    readonly property bool leaving: ctx.unlocking

    Component.onCompleted: {
        Wallpaper.refresh();
        shown = true;
        input.forceActiveFocus();
    }

    Watch {
        target: Media
        when: root.visible
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
    }

    Item {
        id: bg
        anchors.fill: parent
        opacity: root.shown ? 1 : 0
        scale: root.shown && !root.leaving ? 1 : 1.08

        Behavior on opacity {
            NumberAnimation {
                duration: 700
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: 1100
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop {
                    position: 0
                    color: Qt.darker(Theme.accent, 2.6)
                }
                GradientStop {
                    position: 1
                    color: Theme.base
                }
            }
        }

        Image {
            id: wall
            anchors.fill: parent
            visible: false
            source: Wallpaper.url
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 1280
            asynchronous: true
        }

        MultiEffect {
            anchors.fill: parent
            source: wall
            visible: wall.status === Image.Ready
            blurEnabled: true
            blurMax: 64
            blur: 1
            saturation: 0.15
            brightness: -0.08
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Qt.alpha(Theme.base, 0.30)
                }
                GradientStop {
                    position: 0.55
                    color: Qt.alpha(Theme.base, 0.45)
                }
                GradientStop {
                    position: 1
                    color: Qt.alpha(Theme.base, 0.82)
                }
            }
        }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: root.shown && !root.leaving ? 1 : 0
        scale: root.leaving ? 1.04 : 1

        Behavior on opacity {
            NumberAnimation {
                duration: root.leaving ? 420 : 900
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: 480
                easing.type: Easing.InCubic
            }
        }

        Column {
            id: clockCol
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.shown ? parent.height * 0.1 : parent.height * 0.1 - 40
            spacing: 0

            Behavior on y {
                NumberAnimation {
                    duration: 1000
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveEmphasized
                }
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.date(Time.now, "dddd, d MMMM")
                color: Qt.alpha(Theme.text, 0.75)
                font.pixelSize: 20
                font.weight: Theme.fontWeightMedium
                font.letterSpacing: 1
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 0

                StyledText {
                    text: Time.format(Config.clock24h ? "HH" : "hh")
                    font.pixelSize: 150
                    font.weight: Font.Black
                }
                StyledText {
                    text: ":"
                    color: Theme.accent
                    font.pixelSize: 150
                    font.weight: Font.Black
                    opacity: Time.seconds % 2 === 0 ? 1 : 0.35

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 400
                        }
                    }
                }
                StyledText {
                    text: Time.format("mm")
                    color: Theme.accent
                    font.pixelSize: 150
                    font.weight: Font.Black
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: Weather.current !== null
                implicitWidth: weatherRow.implicitWidth + 28
                implicitHeight: 34
                radius: 17
                color: Qt.alpha(Theme.surface, 0.55)
                border.width: 1
                border.color: Qt.alpha(Theme.text, 0.08)

                Row {
                    id: weatherRow
                    anchors.centerIn: parent
                    spacing: 8

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Weather.glyph
                        color: Theme.accent
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 18
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Weather.current ? Weather.current.temp + "°  " + Weather.current.desc : ""
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Theme.fontWeightMedium
                    }
                }
            }
        }

        Column {
            id: loginCol
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.shown ? parent.height * 0.5 : parent.height * 0.5 + 40
            spacing: 14

            Behavior on y {
                NumberAnimation {
                    duration: 1100
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveEmphasized
                }
            }

            LockAvatar {
                anchors.horizontalCenter: parent.horizontalCenter
                size: 104
                busy: root.ctx.busy
                failed: root.ctx.state === "fail" || root.ctx.state === "error"
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.userName
                font.pixelSize: 22
                font.weight: Theme.fontWeightBold
            }

            Rectangle {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                width: 320
                height: 50
                radius: 25
                color: Qt.alpha(Theme.surface, 0.72)
                border.width: 2
                border.color: root.ctx.state === "fail" || root.ctx.state === "error" ? Theme.error : (input.activeFocus ? Qt.alpha(Theme.accent, root.ctx.buffer.length > 0 ? 0.9 : 0.45) : Qt.alpha(Theme.text, 0.08))

                Behavior on border.color {
                    ColorAnimation {
                        duration: Theme.animNormal
                    }
                }

                transform: Translate {
                    id: shakeT
                }
                SequentialAnimation {
                    id: shake
                    loops: 1
                    NumberAnimation {
                        target: shakeT
                        property: "x"
                        to: -14
                        duration: 50
                    }
                    NumberAnimation {
                        target: shakeT
                        property: "x"
                        to: 12
                        duration: 70
                    }
                    NumberAnimation {
                        target: shakeT
                        property: "x"
                        to: -8
                        duration: 70
                    }
                    NumberAnimation {
                        target: shakeT
                        property: "x"
                        to: 5
                        duration: 70
                    }
                    NumberAnimation {
                        target: shakeT
                        property: "x"
                        to: 0
                        duration: 90
                        easing.type: Easing.OutBack
                    }
                }
                Connections {
                    target: root.ctx
                    function onFailed() {
                        shake.restart();
                    }
                }

                StyledText {
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.ctx.busy ? "󰦖" : (LockKeys.capsLock ? "󰪛" : "")
                    color: LockKeys.capsLock ? Theme.warning : Theme.subtext
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 18

                    RotationAnimation on rotation {
                        running: root.ctx.busy
                        from: 0
                        to: 360
                        duration: 900
                        loops: Animation.Infinite
                        onRunningChanged: if (!running)
                            parent.rotation = 0
                    }
                }

                ListView {
                    id: dots
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 100, count * 20)
                    height: 20
                    orientation: ListView.Horizontal
                    interactive: false
                    spacing: 6
                    clip: true
                    model: root.ctx.buffer.length

                    delegate: Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                        color: root.ctx.busy ? Theme.accentAlt : Theme.accent
                        scale: 0

                        Component.onCompleted: scale = 1
                        Behavior on scale {
                            NumberAnimation {
                                duration: 220
                                easing.type: Easing.OutBack
                                easing.overshoot: 3
                            }
                        }
                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animNormal
                            }
                        }
                    }
                    onCountChanged: positionViewAtEnd()
                }

                StyledText {
                    anchors.centerIn: parent
                    visible: root.ctx.buffer.length === 0
                    text: I18n.tr(root.ctx.busy ? "lock.checking" : "lock.enterPassword")
                    color: Qt.alpha(Theme.text, 0.45)
                    font.pixelSize: Theme.fontSizeSmall
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 38
                    height: 38
                    radius: 19
                    color: root.ctx.buffer.length > 0 ? Theme.accent : Qt.alpha(Theme.text, 0.06)
                    scale: goArea.pressed ? 0.9 : 1

                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.animNormal
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: "󰁔"
                        color: root.ctx.buffer.length > 0 ? Theme.base : Theme.subtext
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 20
                    }

                    MouseArea {
                        id: goArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.ctx.tryUnlock()
                    }
                }

                TextInput {
                    id: input
                    anchors.fill: parent
                    opacity: 0
                    focus: true
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                    readOnly: root.ctx.busy
                    text: root.ctx.buffer
                    onTextChanged: if (text !== root.ctx.buffer)
                        root.ctx.buffer = text
                    onAccepted: root.ctx.tryUnlock()
                    Keys.onEscapePressed: {
                        if (root.preview && root.ctx.buffer === "")
                            root.closeRequested();
                        root.ctx.buffer = "";
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.rightMargin: 46
                    cursorShape: Qt.IBeamCursor
                    onClicked: input.forceActiveFocus()
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                height: 26

                LockChip {
                    visible: root.ctx.message !== ""
                    icon: "󰀦"
                    text: root.ctx.message + (root.ctx.failCount > 1 ? " (" + root.ctx.failCount + ")" : "")
                    tint: Theme.error
                }
                LockChip {
                    visible: LockKeys.capsLock
                    icon: "󰪛"
                    text: "Caps Lock"
                    tint: Theme.warning
                }
                LockChip {
                    icon: "󰌌"
                    text: KeyboardLayout.layout
                    tint: Theme.subtext
                }
            }
        }

        LockMedia {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.shown ? 36 : 0
            visible: Media.hasPlayer && Media.title !== ""

            Behavior on anchors.bottomMargin {
                NumberAnimation {
                    duration: 1100
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curveEmphasized
                }
            }
        }

        Column {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 36
            spacing: 8

            LockChip {
                visible: BatteryInfo.available
                icon: BatteryInfo.icon
                text: BatteryInfo.percent + "%  ·  " + BatteryInfo.statusText
                tint: BatteryInfo.low ? Theme.error : (BatteryInfo.charging ? Theme.success : Theme.text)
                big: true
            }
            LockChip {
                visible: Notifications.count > 0
                icon: "󰂚"
                text: I18n.tr("notifications.count", {
                    n: Notifications.count
                })
                tint: Theme.accent
                big: true
            }
            LockChip {
                icon: "󰌾"
                text: I18n.tr("lock.lockedAt", {
                    time: Qt.formatTime(LockState.lockedAt, Config.clock24h ? "HH:mm" : "h:mm AP")
                })
                tint: Theme.subtext
                big: true
            }
        }

        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 36
            spacing: 10

            LockPowerButton {
                icon: "󰤄"
                label: I18n.tr("session.sleep")
                onActivated: Session.run("sleep")
            }
            LockPowerButton {
                icon: "󰜉"
                label: I18n.tr("session.rebootLong")
                confirm: true
                onActivated: Session.run("reboot")
            }
            LockPowerButton {
                icon: "󰐥"
                label: I18n.tr("session.poweroffLong")
                confirm: true
                danger: true
                onActivated: Session.run("poweroff")
            }
        }

        LockChip {
            visible: root.preview
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 24
            icon: "󰈈"
            text: I18n.tr("lock.preview")
            tint: Theme.warning
        }
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        onClicked: input.forceActiveFocus()
    }
}
