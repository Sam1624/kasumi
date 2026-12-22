import QtQuick
import qs.theme

// Something falling: "petals", "snow" or "rain".
Item {
    id: root

    property string kind: "petals"
    readonly property bool petals: kind === "petals"
    readonly property bool rain: kind === "rain"

    Repeater {
        model: root.petals ? 42 : (root.rain ? 120 : 110)

        Rectangle {
            id: drop
            readonly property real fx: Math.random()
            readonly property real rnd: Math.random()
            readonly property real start: Math.random()
            // Far ones are smaller, slower and dimmer
            readonly property real near: 0.35 + 0.65 * rnd
            property real t: start
            readonly property real p: t % 1

            width: root.petals ? 18 * near : (root.rain ? 1.4 : 6.5 * near)
            height: root.petals ? 12 * near : (root.rain ? 90 * near : width)
            radius: root.petals ? 2 : width / 2
            topLeftRadius: root.petals ? height : radius
            bottomRightRadius: root.petals ? height : radius
            color: root.petals ? (start > 0.6 ? Theme.accentAlt : Theme.accent) : Theme.text
            opacity: (root.rain ? 0.22 : 0.85) * near

            x: root.width * (fx * 1.1 - 0.05) + (root.rain ? -p * 60 : (root.petals ? 70 : 34) * Math.sin(2 * Math.PI * (p * 2 + rnd)))
            y: p * (root.height + 200) - 100
            rotation: root.petals ? 360 * (p * 2 + rnd) : (root.rain ? 4 : 0)

            NumberAnimation on t {
                from: drop.start
                to: drop.start + 1
                duration: (root.petals ? 11000 : (root.rain ? 1100 : 14000)) / drop.near
                loops: Animation.Infinite
            }
        }
    }
}
