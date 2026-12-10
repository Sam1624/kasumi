import QtQuick
import qs.theme

Rectangle {
    id: card

    property bool highlight: true

    color: Theme.surface
    radius: Theme.tileRadius
    border.width: 1
    border.color: Theme.outline

    Rectangle {
        visible: card.highlight
        anchors.fill: parent
        anchors.margins: 1
        radius: card.radius - 1
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.alpha(Theme.text, 0.035)
            }
            GradientStop {
                position: 0.45
                color: "transparent"
            }
        }
    }
}
