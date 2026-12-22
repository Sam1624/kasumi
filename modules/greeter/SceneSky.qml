import QtQuick
import qs.theme

// "stars": twinkling sky with a shooting star now and then.
// "fireflies": glowing dots wandering in the dark.
Item {
    id: root

    property string kind: "stars"
    readonly property bool flies: kind === "fireflies"

    Repeater {
        model: root.flies ? 0 : 170

        Rectangle {
            id: star
            readonly property real rnd: Math.random()
            readonly property real fx: Math.random()
            readonly property real fy: Math.random()
            property real glow: 0.2 + 0.8 * Math.random()

            x: fx * root.width
            y: fy * root.height
            width: 1 + 2.2 * rnd * rnd
            height: width
            radius: width / 2
            color: rnd > 0.8 ? Theme.accent : Theme.text
            opacity: glow

            SequentialAnimation on glow {
                loops: Animation.Infinite
                NumberAnimation {
                    to: 0.12
                    duration: 1400 + 3600 * star.fx
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    to: 0.95
                    duration: 1400 + 3600 * star.fy
                    easing.type: Easing.InOutSine
                }
            }
        }
    }

    Rectangle {
        id: shooting
        property real run: 1
        property real sx: 0
        property real sy: 0

        visible: !root.flies && run < 1
        x: sx + run * root.width * 0.35
        y: sy + run * root.width * 0.14
        width: 150
        height: 1.6
        radius: 1
        rotation: 21.8
        opacity: Math.sin(Math.PI * run)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Qt.alpha(Theme.text, 0)
            }
            GradientStop {
                position: 1
                color: Theme.text
            }
        }

        NumberAnimation on run {
            id: shoot
            running: false
            from: 0
            to: 1
            duration: 900
            easing.type: Easing.OutQuad
        }
        Timer {
            interval: 7000
            running: !root.flies
            repeat: true
            onTriggered: {
                shooting.sx = Math.random() * root.width * 0.7;
                shooting.sy = Math.random() * root.height * 0.4;
                shoot.restart();
            }
        }
    }

    Repeater {
        model: root.flies ? 46 : 0

        Item {
            id: fly
            readonly property real fx: Math.random()
            readonly property real fy: Math.random()
            readonly property real rnd: Math.random()
            property real t: 0

            x: root.width * (fx + 0.06 * Math.sin(2 * Math.PI * (t + rnd)) + 0.03 * Math.sin(4 * Math.PI * (t + fy)))
            y: root.height * (0.25 + 0.75 * fy + 0.07 * Math.cos(2 * Math.PI * (t + fx)))
            opacity: Math.max(0, Math.sin(2 * Math.PI * (t * 3 + rnd)))

            NumberAnimation on t {
                from: 0
                to: 1
                duration: 16000 + 14000 * fly.rnd
                loops: Animation.Infinite
            }

            Repeater {
                model: [[26, 0.07], [15, 0.16], [5, 1]]

                Rectangle {
                    required property var modelData
                    anchors.centerIn: parent
                    width: modelData[0] * (0.7 + 0.6 * fly.rnd)
                    height: width
                    radius: width / 2
                    color: Qt.alpha(fly.rnd > 0.6 ? Theme.accentAlt : Theme.accent, modelData[1])
                }
            }
        }
    }
}
