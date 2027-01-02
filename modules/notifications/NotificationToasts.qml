import QtQuick
import Quickshell
import qs.state
import Quickshell.Wayland
import qs.theme
import qs.config
import qs.services

// Toast popups, newest on top. The model keeps each card alive while others
// come and go, so a card never replays its entrance or restarts its timer.
// Every removal slides out, whoever triggers it; a card can be swiped away.
PanelWindow {
    id: win

    // Opens on the monitor in use (see PopupState.panelScreen)
    ScreenLatch {
        window: win
    }

    WlrLayershell.namespace: "qs-toasts"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1
    // Stays mapped a moment after the last toast so its exit can play
    readonly property bool shown: Notifications.toasts.length > 0
    visible: shown || linger.running
    onShownChanged: if (!shown)
        linger.restart()
    color: "transparent"

    anchors {
        top: true
        bottom: true
        right: true
    }

    margins {
        top: Theme.barHeight + 10
        bottom: Theme.bottomHeight + 10
        right: Theme.shellWidth + 10
    }

    implicitWidth: 380

    Timer {
        id: linger
        interval: 400
    }

    // Only the cards take input
    mask: Region {
        item: maskArea
    }

    Item {
        id: maskArea
        width: list.width
        height: Math.min(list.height, list.contentHeight)
    }

    ListView {
        id: list
        anchors.fill: parent
        interactive: false
        spacing: 8
        model: ScriptModel {
            values: Notifications.toasts.slice().reverse()
        }

        add: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "x"
                    from: list.width * 0.6
                    to: 0
                    duration: 480
                    easing.type: Easing.OutBack
                    easing.overshoot: 0.7
                }
                NumberAnimation {
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 260
                }
                NumberAnimation {
                    property: "scale"
                    from: 0.92
                    to: 1
                    duration: 420
                    easing.type: Easing.OutCubic
                }
            }
        }

        remove: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "x"
                    to: list.width + 24
                    duration: 300
                    easing.type: Easing.InCubic
                }
                NumberAnimation {
                    property: "opacity"
                    to: 0
                    duration: 260
                    easing.type: Easing.InQuad
                }
            }
        }

        // Cards below a new or departed one glide to their new place
        displaced: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "y"
                    duration: 360
                    easing.type: Easing.OutCubic
                }
                // Finishes an entrance this move cut short
                NumberAnimation {
                    property: "x"
                    to: 0
                    duration: 360
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    properties: "opacity,scale"
                    to: 1
                    duration: 200
                }
            }
        }

        delegate: Item {
            id: slot
            required property var modelData

            readonly property int timeout: {
                const n = modelData;
                if (!n)
                    return 5000;
                if (n.urgency === 2) // Critical
                    return 0;
                if (n.expireTimeout > 0)
                    return Math.min(n.expireTimeout * 1000, 15000);
                return n.urgency === 0 ? Math.min(3500, Config.toastTimeout) : Config.toastTimeout;
            }

            // A closed notification loses its data before the exit finishes:
            // the card is drawn through a texture that stops updating then
            property bool frozen: false

            width: list.width
            height: card.implicitHeight

            Connections {
                target: slot.modelData
                ignoreUnknownSignals: true
                function onClosed() {
                    slot.frozen = true;
                }
            }

            NotificationCard {
                id: card
                width: parent.width
                notif: slot.modelData
                toast: true
                opacity: 1 - Math.min(1, Math.max(0, x) / (slot.width * 0.9))
                onHideRequested: if (!slot.frozen)
                    Notifications.toastDone(slot.modelData)

                Behavior on x {
                    enabled: !swipe.active
                    NumberAnimation {
                        duration: 260
                        easing.type: Easing.OutCubic
                    }
                }
            }

            ShaderEffectSource {
                x: card.x
                width: card.width
                height: card.height
                opacity: card.opacity
                sourceItem: card
                hideSource: true
                live: !slot.frozen
            }

            // Swipe right to send the card away; a short swipe springs back
            DragHandler {
                id: swipe
                target: card
                enabled: !slot.frozen
                yAxis.enabled: false
                xAxis.minimum: 0
                onActiveChanged: {
                    if (active)
                        return;
                    if (card.x > slot.width * 0.3 || (card.x > 60 && centroid.velocity.x > 1000))
                        Notifications.toastDone(slot.modelData);
                    else
                        card.x = 0;
                }
            }

            NumberAnimation {
                id: life
                target: card
                property: "toastProgress"
                from: 1
                to: 0
                duration: Math.max(1, slot.timeout)
                // A closed notification is already gone: its card only plays its exit
                running: slot.timeout > 0 && !slot.frozen
                paused: running && (card.hovered || swipe.active)
                onFinished: if (!slot.frozen)
                    Notifications.toastDone(slot.modelData)
            }
        }
    }
}
