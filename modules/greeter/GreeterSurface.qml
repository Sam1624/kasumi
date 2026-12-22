import QtQuick
import qs.theme
import qs.services
import qs.modules.lock

// The login screen itself. Where the clock and the form are depends on the
// layout of the theme:
//   center  clock above the form, like on the lock screen
//   side    both in a panel on the left
//   split   clock on the left, form on the right
Item {
    id: root

    required property GreeterContext ctx
    property bool showForm: true

    property bool shown: false
    readonly property bool visibleNow: shown && !ctx.leaving
    readonly property string layout: GreeterThemes.layout
    readonly property bool side: layout === "side" && showForm
    readonly property bool split: layout === "split" && showForm
    readonly property real panelWidth: Math.min(480, width * 0.4)

    Component.onCompleted: {
        shown = true;
        form.focusInput();
    }

    function closeAll() {
        const any = sessionPicker.open || userPicker.open || themes.open || backgrounds.open;
        sessionPicker.open = false;
        userPicker.open = false;
        themes.open = false;
        backgrounds.open = false;
        form.focusInput();
        return any;
    }

    function toggle(panel) {
        const open = !panel.open;
        closeAll();
        panel.open = open;
    }

    component Glide: NumberAnimation {
        duration: 700
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curveEmphasized
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
    }

    GreeterBackground {
        anchors.fill: parent
        opacity: root.visibleNow ? 1 : 0
        scale: root.visibleNow ? 1 : 1.06

        Behavior on opacity {
            NumberAnimation {
                duration: root.ctx.leaving ? 480 : 700
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            Glide {}
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.closeAll()
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: root.visibleNow ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: root.ctx.leaving ? 320 : 900
                easing.type: Easing.OutCubic
            }
        }

        // Panel of the "side" layout
        Rectangle {
            width: root.panelWidth
            height: parent.height
            x: root.side ? 0 : -width - 2
            color: Qt.alpha(Theme.base, 0.72)

            Behavior on x {
                Glide {}
            }

            Rectangle {
                anchors.right: parent.right
                width: 1
                height: parent.height
                color: Qt.alpha(Theme.text, 0.08)
            }
        }

        GreeterClock {
            id: clock
            style: GreeterThemes.clock
            scale: root.side ? Math.min(1, (root.panelWidth - 90) / width, parent.height * 0.33 / height) : 1
            x: (root.side ? root.panelWidth / 2 : parent.width * (root.split ? 0.28 : 0.5)) - width / 2
            y: (root.side ? parent.height * 0.27 - height / 2 : (root.split || !root.showForm ? (parent.height - height) / 2 : parent.height * 0.1)) - (root.shown ? 0 : 40)

            Behavior on x {
                enabled: root.shown
                Glide {}
            }
            Behavior on y {
                Glide {}
            }
        }

        GreeterForm {
            id: form
            ctx: root.ctx
            visible: root.showForm
            enabled: root.showForm
            x: (root.side ? root.panelWidth / 2 : parent.width * (root.split ? 0.72 : 0.5)) - width / 2
            y: (root.split ? (parent.height - height) / 2 : parent.height * (root.side ? 0.46 : 0.5)) + (root.shown ? 0 : 40)
            onCancelled: {
                if (root.closeAll())
                    return;
                if (root.ctx.preview && root.ctx.buffer === "" && root.ctx.state !== "prompt")
                    Qt.quit();
                else
                    root.ctx.clear();
            }

            Behavior on x {
                enabled: root.shown
                Glide {}
            }
            Behavior on y {
                Glide {}
            }
        }

        // ── Bottom: session, user, battery, power ──
        Row {
            visible: root.showForm
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 36
            spacing: 8

            GreeterPicker {
                id: sessionPicker
                icon: "󰍹"
                options: root.ctx.sessions.map(s => s.name)
                current: root.ctx.sessionIndex
                onOpenChanged: if (open)
                    userPicker.open = false
                onPicked: index => {
                    root.ctx.selectSession(index);
                    form.focusInput();
                }
            }
            GreeterPicker {
                id: userPicker
                icon: "󰀄"
                options: root.ctx.users.length > 1 ? root.ctx.users.map(u => u.name) : []
                current: root.ctx.userIndex
                onOpenChanged: if (open)
                    sessionPicker.open = false
                onPicked: index => {
                    root.ctx.selectUser(index);
                    form.focusInput();
                }
            }
            LockChip {
                visible: BatteryInfo.available
                icon: BatteryInfo.icon
                text: BatteryInfo.percent + "%"
                tint: BatteryInfo.low ? Theme.error : (BatteryInfo.charging ? Theme.success : Theme.text)
                big: true
            }
        }

        // Not in the preview: these would act on the real machine
        Row {
            visible: root.showForm
            enabled: !root.ctx.preview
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

        // ── Top: language, theme, background ──
        Row {
            visible: root.showForm && I18n.languages.length > 1
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 6

            Repeater {
                model: I18n.languages

                GreeterPill {
                    required property var modelData
                    text: modelData.name
                    active: I18n.language === modelData.code
                    onClicked: {
                        GreeterConfig.choose("language", modelData.code);
                        form.focusInput();
                    }
                }
            }
        }

        Row {
            id: looks
            visible: root.showForm
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 8

            GreeterPill {
                icon: "󰏘"
                text: GreeterThemes.current.name
                active: themes.open
                onClicked: root.toggle(themes)
            }
            GreeterPill {
                icon: "󰸉"
                text: I18n.tr("greeter.background")
                active: backgrounds.open
                onClicked: root.toggle(backgrounds)
            }
        }

        GreeterGallery {
            id: themes
            anchors.right: parent.right
            anchors.top: looks.bottom
            anchors.rightMargin: 24
            anchors.topMargin: 10
            title: I18n.tr("greeter.theme")
            entries: GreeterThemes.list.map(t => ({
                        id: t.id,
                        name: t.name,
                        colors: GreeterThemes.palette(t)
                    }))
            current: GreeterThemes.current.id
            onPicked: id => {
                GreeterConfig.choose("theme", id);
                form.focusInput();
            }
        }

        GreeterGallery {
            id: backgrounds
            anchors.right: parent.right
            anchors.top: looks.bottom
            anchors.rightMargin: 24
            anchors.topMargin: 10
            title: I18n.tr("greeter.background")
            hint: I18n.tr("greeter.backgroundHint", {
                dir: GreeterConfig.dataDir + "/backgrounds"
            })
            entries: [
                {
                    id: "",
                    name: I18n.tr("greeter.scene")
                }
            ].concat(GreeterLists.backgrounds.map(p => {
                const file = p.split("/").pop();
                const video = GreeterConfig.kindOf(p) === "video";
                return {
                    id: p,
                    name: file.replace(/\.[^.]+$/, ""),
                    video: video,
                    image: GreeterConfig.fileUrl(video ? GreeterConfig.thumbsDir + "/" + file + ".jpg" : GreeterConfig.resolve(p))
                };
            }))
            current: GreeterConfig.background
            onPicked: id => {
                GreeterConfig.choose("background", id);
                form.focusInput();
            }
        }

        LockChip {
            visible: root.ctx.preview || root.ctx.dry
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 40
            icon: "󰈈"
            text: root.ctx.dry ? I18n.tr("greeter.test") : I18n.tr("greeter.preview")
            tint: Theme.warning
        }
    }
}
