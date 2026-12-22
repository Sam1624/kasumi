import QtQuick
import qs.theme
import qs.state

// Card (dashboard, settings): tonal fill without a border, radius concentric with the panel.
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

    color: tonal ? Theme.tonal : Theme.card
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
        radius: card.radius
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.alpha(Theme.text, 0.045)
            }
            GradientStop {
                position: 0.5
                color: "transparent"
            }
        }
    }
}
