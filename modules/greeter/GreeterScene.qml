import QtQuick
import qs.theme

// Gradient of the theme with its animated scene on top.
Item {
    id: root

    property string scene: "mist"

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.darker(Theme.base, 1.35)
            }
            GradientStop {
                position: 0.65
                color: Theme.base
            }
            GradientStop {
                position: 1
                color: Qt.tint(Theme.base, Qt.alpha(Theme.accent, 0.22))
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: root.scene === "mist"
        sourceComponent: SceneMist {}
    }
    Loader {
        anchors.fill: parent
        active: root.scene === "stars" || root.scene === "fireflies"
        sourceComponent: SceneSky {
            kind: root.scene
        }
    }
    Loader {
        anchors.fill: parent
        active: root.scene === "petals" || root.scene === "snow" || root.scene === "rain"
        sourceComponent: SceneFall {
            kind: root.scene
        }
    }
}
