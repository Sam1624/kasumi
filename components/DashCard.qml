import QtQuick
import qs.theme
import qs.state

// Card (dashboard, settings): a liquid glass plate (thin fill, hairline rim,
// light catching its top edge), radius concentric with the panel.
// Replays a short rise-and-fade whenever the dashboard opens or changes tab,
// delayed by its height on screen so a page fills in from the top down.
Rectangle {
    id: card

    property bool highlight: true
    property bool tonal: false
    property bool animateIn: true
    property real enter: 1
    // Bumped by the host when it opens or changes page: the card replays its entrance
    property int pulse: PopupState.dashboardPulse

    color: tonal ? Theme.tonal : Theme.glassFill
    border.width: 1
    border.color: tonal ? Qt.alpha(Theme.accent, 0.22) : Theme.glassRim
    radius: Theme.cardRadius
    opacity: enter
    transform: Translate {
        y: (1 - card.enter) * 14
    }

    function replay() {
        if (!animateIn || !visible)
            return;
        const p = mapToItem(null, 0, 0);
        entrance.delay = Math.max(0, Math.min(240, 20 + p.y * 0.32));
        entrance.restart();
    }

    onPulseChanged: replay()

    SequentialAnimation {
        id: entrance
        property int delay: 0
        PropertyAction {
            target: card
            property: "enter"
            value: 0
        }
        PauseAnimation {
            duration: entrance.delay
        }
        NumberAnimation {
            target: card
            property: "enter"
            to: 1
            duration: Theme.animSlow + 120
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curveEmphasized
        }
    }

    // Soft light from above
    Rectangle {
        visible: card.highlight
        anchors.fill: parent
        anchors.margins: 1
        radius: card.radius - 1
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.alpha(Theme.text, 0.06)
            }
            GradientStop {
                position: 0.45
                color: "transparent"
            }
        }
    }

    // Light catching the top edge: brightest in the middle, gone at the
    // corners
    Rectangle {
        visible: card.highlight
        x: card.radius * 0.6
        y: 0
        width: parent.width - card.radius * 1.2
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 0.5
                color: card.tonal ? Qt.alpha(Theme.accent, 0.5) : Theme.glassSheen
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }
}
