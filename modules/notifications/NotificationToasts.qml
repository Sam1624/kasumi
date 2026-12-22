import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.config
import qs.services

PanelWindow {
    id: win

    WlrLayershell.namespace: "qs-toasts"
    visible: Notifications.toasts.length > 0

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1

    anchors {
        top: true
        right: true
    }

    margins {
        top: Theme.barHeight + 10
        right: Theme.shellWidth + 10
    }

    implicitWidth: 380
    implicitHeight: Math.max(1, col.implicitHeight)
    color: "transparent"

    Column {
        id: col
        width: parent.width
        spacing: 8

        Repeater {
            model: Notifications.toasts

            delegate: Item {
                id: slot
                required property var modelData

                property bool leaving: false
                property real collapse: 1.0
                readonly property int timeout: {
                    var n = slot.modelData;
                    if (!n)
                        return 5000;
                    if (n.urgency === 2) // Critical
                        return 0;
                    if (n.expireTimeout > 0)
                        return Math.min(n.expireTimeout * 1000, 15000);
                    return n.urgency === 0 ? Math.min(3500, Config.toastTimeout) : Config.toastTimeout;
                }

                width: col.width
                height: card.implicitHeight * collapse

                function leave() {
                    if (leaving)
                        return;
                    leaving = true;
                    exitAnim.start();
                }

                NotificationCard {
                    id: card
                    width: parent.width
                    notif: slot.modelData
                    toast: true
                    x: slot.width + 40
                    opacity: 0
                    onHideRequested: slot.leave()
                }

                Component.onCompleted: enterAnim.start()

                ParallelAnimation {
                    id: enterAnim
                    NumberAnimation {
                        target: card
                        property: "x"
                        to: 0
                        duration: 520
                        easing.type: Easing.OutBack
                        easing.overshoot: 0.9
                    }
                    NumberAnimation {
                        target: card
                        property: "opacity"
                        to: 1
                        duration: 250
                    }
                }

                SequentialAnimation {
                    id: exitAnim
                    ParallelAnimation {
                        NumberAnimation {
                            target: card
                            property: "x"
                            to: slot.width + 40
                            duration: 260
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: card
                            property: "opacity"
                            to: 0
                            duration: 220
                        }
                    }
                    NumberAnimation {
                        target: slot
                        property: "collapse"
                        to: 0
                        duration: 200
                        easing.type: Easing.InOutCubic
                    }
                    ScriptAction {
                        script: Notifications.toastDone(slot.modelData)
                    }
                }

                NumberAnimation {
                    id: life
                    target: card
                    property: "toastProgress"
                    from: 1
                    to: 0
                    duration: Math.max(1, slot.timeout)
                    running: slot.timeout > 0 && !slot.leaving
                    onFinished: slot.leave()
                }
                Connections {
                    target: card
                    function onHoveredChanged() {
                        if (life.running)
                            life.paused = card.hovered;
                    }
                }
            }
        }
    }
}
