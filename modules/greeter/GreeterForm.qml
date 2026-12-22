import QtQuick
import QtQuick.Effects
import qs.theme
import qs.services
import qs.components
import qs.modules.lock

// Avatar, name, password field and messages.
Column {
    id: root

    required property GreeterContext ctx
    readonly property bool failedNow: ctx.state === "fail" || ctx.state === "error"
    // The palette's red can come out grey or nearly black
    readonly property color errorColor: Theme.error.hsvSaturation < 0.35 || Theme.error.hsvValue < 0.6 ? "#F8516F" : Theme.error
    signal cancelled

    width: 320
    spacing: 14

    function focusInput() {
        input.forceActiveFocus();
    }

    LockAvatar {
        anchors.horizontalCenter: parent.horizontalCenter
        size: 104
        busy: root.ctx.busy
        failed: root.failedNow
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.ctx.user ? root.ctx.user.name : ""
        font.pixelSize: 22
        font.weight: Theme.fontWeightBold
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.75
            shadowBlur: 1
        }
    }

    Rectangle {
        id: field
        anchors.horizontalCenter: parent.horizontalCenter
        width: 320
        height: 50
        radius: 25
        color: Qt.alpha(Theme.surface, 0.72)
        border.width: 2
        border.color: root.failedNow ? root.errorColor : Qt.alpha(Theme.accent, root.ctx.buffer !== "" ? 0.9 : 0.45)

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
                to: 0
                duration: 110
                easing.type: Easing.OutBack
            }
        }
        Connections {
            target: root.ctx
            function onFailed() {
                shake.restart();
                root.focusInput();
            }
        }

        StyledText {
            id: fieldIcon
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            text: root.ctx.busy ? "󰦖" : (LockKeys.capsLock ? "󰪛" : "󰌾")
            color: LockKeys.capsLock ? Theme.warning : Theme.subtext
            font.family: Theme.iconFontFamily
            font.pixelSize: 18

            RotationAnimation on rotation {
                running: root.ctx.busy
                from: 0
                to: 360
                duration: 900
                loops: Animation.Infinite
                onStopped: fieldIcon.rotation = 0
            }
        }

        // Password dots
        ListView {
            anchors.centerIn: parent
            visible: !root.ctx.echo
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
            }
            onCountChanged: positionViewAtEnd()
        }

        // PAM asked for something that is not secret
        StyledText {
            anchors.centerIn: parent
            visible: root.ctx.echo
            text: root.ctx.buffer
        }

        StyledText {
            anchors.centerIn: parent
            width: parent.width - 100
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            visible: root.ctx.buffer === ""
            text: root.ctx.busy ? I18n.tr("lock.checking") : (root.ctx.prompt || I18n.tr("lock.enterPassword"))
            color: Qt.alpha(Theme.text, 0.55)
            font.pixelSize: Theme.fontSizeSmall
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
            onAccepted: root.ctx.submit()
            Keys.onEscapePressed: root.cancelled()
            Keys.onTabPressed: root.ctx.selectSession((root.ctx.sessionIndex + 1) % Math.max(1, root.ctx.sessions.length))
            Keys.onUpPressed: root.ctx.selectUser(root.ctx.userIndex - 1)
            Keys.onDownPressed: root.ctx.selectUser(root.ctx.userIndex + 1)
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.IBeamCursor
            onClicked: root.focusInput()
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 38
            height: 38
            radius: 19
            color: root.ctx.buffer !== "" ? Theme.accent : Qt.alpha(Theme.text, 0.06)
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
                color: root.ctx.buffer !== "" ? Theme.base : Theme.subtext
                font.family: Theme.iconFontFamily
                font.pixelSize: 20
            }

            MouseArea {
                id: goArea
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.ctx.submit()
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        height: 26

        LockChip {
            visible: root.ctx.message !== ""
            icon: "󰀦"
            text: root.ctx.message + (root.ctx.failCount > 1 && root.ctx.state === "fail" ? " (" + root.ctx.failCount + ")" : "")
            tint: root.failedNow ? root.errorColor : Theme.accent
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

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: KeyboardLayout.next()
            }
        }
    }
}
