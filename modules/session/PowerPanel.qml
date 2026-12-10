import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.state
import qs.services
import qs.components

PanelWindow {
    id: popup
    property real reveal: PopupState.powerOpen ? 1 : 0
    visible: PopupState.powerOpen || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: PopupState.powerOpen ? Theme.animPanel : Theme.animSlow
            easing.type: Easing.BezierSpline
            easing.bezierCurve: PopupState.powerOpen ? Theme.curveEmphasized : Theme.curveEmphasizedAccel
        }
    }

    WlrLayershell.namespace: "qs-leftmenu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1

    readonly property int btnW: 60
    readonly property int btnH: 56
    readonly property int btnGap: 8
    readonly property int earR: 20
    readonly property int cornerR: 28
    readonly property int overlap: 1
    property int armTimeout: 3000

    property string armed: ""

    readonly property var actionColors: ({
            lock: Theme.accent,
            sleep: Theme.accentAlt,
            logout: Theme.success,
            reboot: Theme.warning,
            poweroff: Theme.error
        })
    readonly property var actions: Session.actions

    readonly property real panelW: btnW + Theme.padding * 2 + overlap
    readonly property real panelH: actions.length * btnH + (actions.length - 1) * btnGap + Theme.padding * 2

    anchors {
        left: true
        top: true
        bottom: true
    }

    margins {
        left: Theme.shellWidth - popup.overlap
        top: Theme.barHeight
        bottom: Theme.bottomHeight
    }

    implicitWidth: panelW
    color: "transparent"

    mask: Region {
        x: Math.max(0, container.x)
        y: container.y
        width: Math.max(0, container.width + Math.min(0, container.x))
        height: container.height
    }

    // Dangerous actions: the first click arms the button, the second runs it
    function trigger(id) {
        if (!Session.isDangerous(id)) {
            run(id);
            return;
        }
        if (armed !== id) {
            armed = id;
            armTimer.restart();
            return;
        }
        armed = "";
        armTimer.stop();
        run(id);
    }

    function run(id) {
        PopupState.closeAll();
        Session.run(id);
    }

    onVisibleChanged: {
        if (!visible) {
            armed = "";
            armTimer.stop();
        }
    }

    Timer {
        id: armTimer
        interval: popup.armTimeout
        onTriggered: popup.armed = ""
    }

    Item {
        id: viewport
        anchors.fill: parent
        clip: true

        Item {
            id: container
            anchors.verticalCenter: parent.verticalCenter
            width: popup.panelW
            height: popup.panelH

            // Move x itself (not a Translate) so the input mask matches what is drawn
            x: -width * (1 - popup.reveal)

            HoverHandler {
                onHoveredChanged: PopupState.powerHover = hovered
            }

            DebugFrame {
                label: "power"
            }

            Ear {
                anchors.left: parent.left
                anchors.bottom: parent.top
                anchors.bottomMargin: -1
                radius: popup.earR
                holeCorner: "topRight"
            }

            Ear {
                anchors.left: parent.left
                anchors.top: parent.bottom
                anchors.topMargin: -1
                radius: popup.earR
                holeCorner: "bottomRight"
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.base
                topLeftRadius: 0
                bottomLeftRadius: 0
                topRightRadius: popup.cornerR
                bottomRightRadius: popup.cornerR

                ColumnLayout {
                    anchors.fill: parent
                    anchors.topMargin: Theme.padding
                    anchors.bottomMargin: Theme.padding
                    anchors.rightMargin: Theme.padding
                    anchors.leftMargin: Theme.padding + popup.overlap
                    spacing: popup.btnGap

                    Repeater {
                        model: popup.actions

                        delegate: Rectangle {
                            id: btn
                            required property var modelData
                            readonly property bool isArmed: popup.armed === modelData.id

                            required property int index
                            Layout.preferredWidth: popup.btnW
                            Layout.preferredHeight: popup.btnH

                            opacity: 0
                            transform: Translate {
                                id: btnShift
                                x: -18
                            }
                            states: State {
                                name: "shown"
                                when: popup.visible
                                PropertyChanges {
                                    btn.opacity: 1
                                    btnShift.x: 0
                                }
                            }
                            transitions: [
                                Transition {
                                    to: "shown"
                                    SequentialAnimation {
                                        PauseAnimation {
                                            duration: 60 + btn.index * 45
                                        }
                                        ParallelAnimation {
                                            NumberAnimation {
                                                target: btn
                                                property: "opacity"
                                                duration: Theme.animNormal
                                            }
                                            NumberAnimation {
                                                target: btnShift
                                                property: "x"
                                                duration: Theme.animSlow
                                                easing.type: Easing.OutBack
                                            }
                                        }
                                    }
                                }
                            ]
                            radius: 16
                            color: isArmed ? popup.actionColors[modelData.id] : (area.containsMouse ? Theme.surface : "transparent")
                            scale: area.pressed ? 0.94 : 1.0

                            Behavior on color {
                                ColorAnimation {
                                    duration: Theme.animNormal
                                }
                            }
                            Behavior on scale {
                                NumberAnimation {
                                    duration: 90
                                }
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: 4

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: btn.modelData.icon
                                    color: btn.isArmed ? Theme.base : popup.actionColors[btn.modelData.id]
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 22

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: Theme.animNormal
                                        }
                                    }
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: btn.isArmed ? I18n.tr("common.confirm") : btn.modelData.label
                                    color: btn.isArmed ? Theme.base : Theme.subtext
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall - 4
                                    font.weight: btn.isArmed ? Theme.fontWeightBold : Theme.fontWeightNormal
                                }
                            }

                            MouseArea {
                                id: area
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: popup.trigger(btn.modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }
}
