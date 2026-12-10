import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components

PanelWindow {
    id: osd

    property string kind: "volume"     // "volume" | "brightness" | "caps" | "num" | "layout"
    property bool shown: false
    property bool armed: false

    readonly property bool isLevel: kind === "volume" || kind === "brightness"
    readonly property bool toggleOn: kind === "caps" ? LockKeys.capsLock : (kind === "num" ? LockKeys.numLock : true)
    readonly property string label: kind === "caps" ? "Caps Lock" : (kind === "num" ? "Num Lock" : (KeyboardLayout.fullName || KeyboardLayout.layout))
    readonly property real value: kind === "volume" ? (Audio.muted ? 0 : Audio.volume) : Backlight.brightness
    readonly property string icon: {
        if (kind === "volume")
            return Audio.icon;
        if (kind === "caps")
            return LockKeys.capsLock ? "󰪛" : "󰬶";
        if (kind === "num")
            return LockKeys.numLock ? "󰎠" : "󰎡";
        if (kind === "layout")
            return "󰌌";
        if (Backlight.brightness < 0.34)
            return "󰃞";
        if (Backlight.brightness < 0.67)
            return "󰃟";
        return "󰃠";
    }

    readonly property real cardW: 300
    readonly property real cardH: 52

    function show(k) {
        if (!armed || !Config.osdEnabled || PopupState.dashboardOpen)
            return;
        kind = k;
        shown = true;
        hideTimer.restart();
    }

    property real reveal: shown ? 1 : 0
    visible: shown || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: osd.shown ? Theme.animPanel : Theme.animNormal
            easing.type: Easing.BezierSpline
            easing.bezierCurve: osd.shown ? Theme.curveEmphasized : Theme.curveEmphasizedAccel
        }
    }

    WlrLayershell.namespace: "qs-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1

    anchors.bottom: true
    margins.bottom: Theme.bottomHeight

    implicitWidth: cardW + Theme.frameRadius * 2
    implicitHeight: cardH
    color: "transparent"
    mask: Region {}

    Timer {
        id: hideTimer
        interval: Config.osdTimeout
        onTriggered: osd.shown = false
    }

    Timer {
        interval: 2500
        running: true
        onTriggered: osd.armed = true
    }

    Connections {
        target: Audio
        function onVolumeChanged() {
            osd.show("volume");
        }
        function onMutedChanged() {
            osd.show("volume");
        }
    }

    Connections {
        target: LockKeys
        function onCapsLockChanged() {
            if (Config.osdLockKeys)
                osd.show("caps");
        }
        function onNumLockChanged() {
            if (Config.osdLockKeys)
                osd.show("num");
        }
    }

    Connections {
        target: KeyboardLayout
        function onLayoutChanged() {
            if (Config.osdLayout)
                osd.show("layout");
        }
    }

    Connections {
        target: Backlight
        function onRawBrightnessChanged() {
            if (Backlight._pending < 0)
                osd.show("brightness");
        }
    }

    Item {
        anchors.fill: parent
        clip: true

        Item {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            width: osd.cardW
            height: osd.cardH
            y: height * (1 - osd.reveal)

            Ear {
                anchors.bottom: parent.bottom
                anchors.right: parent.left
                radius: Theme.frameRadius
                holeCorner: "topLeft"
            }

            Ear {
                anchors.bottom: parent.bottom
                anchors.left: parent.right
                radius: Theme.frameRadius
                holeCorner: "topRight"
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.base
                topLeftRadius: height / 2
                topRightRadius: height / 2

                Row {
                    anchors.centerIn: parent
                    spacing: 12
                    visible: !osd.isLevel

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: osd.icon
                        color: osd.toggleOn ? Theme.accent : Theme.subtext
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 22
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: osd.kind === "layout" ? KeyboardLayout.layout : osd.label
                        font.pixelSize: osd.kind === "layout" ? 20 : Theme.fontSizeNormal
                        font.weight: Theme.fontWeightBold
                        color: osd.kind === "layout" ? Theme.accent : Theme.text
                    }

                    StyledText {
                        visible: osd.kind === "layout"
                        anchors.verticalCenter: parent.verticalCenter
                        text: osd.label
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 2
                    }

                    Rectangle {
                        visible: osd.kind !== "layout"
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 22
                        radius: 11
                        color: osd.toggleOn ? Theme.accent : Theme.surface

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animNormal
                            }
                        }

                        Rectangle {
                            width: 16
                            height: 16
                            radius: 8
                            anchors.verticalCenter: parent.verticalCenter
                            x: osd.toggleOn ? parent.width - width - 3 : 3
                            color: osd.toggleOn ? Theme.base : Theme.subtext

                            Behavior on x {
                                NumberAnimation {
                                    duration: Theme.animNormal
                                    easing.type: Easing.OutBack
                                }
                            }
                        }
                    }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 14
                    visible: osd.isLevel

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 26
                        horizontalAlignment: Text.AlignHCenter
                        text: osd.icon
                        color: Theme.accent
                        font.pixelSize: 22
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: osd.cardW - 26 - 44 - 14 * 2 - 36
                        height: 8
                        radius: 4
                        color: Theme.surface

                        Rectangle {
                            height: parent.height
                            radius: parent.radius
                            width: Math.max(height, parent.width * Math.max(0, Math.min(1, osd.value)))
                            color: Theme.accent

                            Behavior on width {
                                NumberAnimation {
                                    duration: Theme.animNormal
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 44
                        horizontalAlignment: Text.AlignRight
                        text: Math.round(osd.value * 100) + "%"
                        font.weight: Theme.fontWeightBold
                    }
                }
            }
        }
    }

    // qs ipc call osd trigger volume|brightness|caps|num|layout
    IpcHandler {
        target: "osd"

        function trigger(kind: string): void {
            osd.armed = true;
            osd.show(["brightness", "caps", "num", "layout"].indexOf(kind) >= 0 ? kind : "volume");
        }
        function state(): string {
            return "shown=" + osd.shown + " armed=" + osd.armed + " volume=" + Audio.volume.toFixed(2);
        }
    }
}
