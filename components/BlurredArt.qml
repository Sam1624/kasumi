import QtQuick
import QtQuick.Effects
import qs.theme

Item {
    id: root

    property Item source: null
    property bool ready: false
    property real radius: Theme.tileRadius
    property real strength: 0.55
    property real dim: 0.45
    property real saturation: 0.35

    Rectangle {
        id: mask
        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        source: root.source
        // The blur would otherwise spill past the rounded edge as a dark halo
        autoPaddingEnabled: false
        opacity: root.ready ? root.strength : 0
        blurEnabled: true
        blurMax: 64
        blur: 1.0
        saturation: root.saturation
        maskEnabled: true
        maskSource: mask

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animPanel
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Theme.base
        opacity: root.ready ? root.dim : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animPanel
            }
        }
    }
}
