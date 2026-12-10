import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components

// Rounded inner corners of the screen frame. The window ignores input
// (empty mask) and reserves no space.
PanelWindow {
    id: corners

    WlrLayershell.namespace: "qs-corners"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: -1

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    margins {
        top: Theme.barHeight
        bottom: Theme.bottomHeight
        left: Theme.shellWidth
        right: Theme.shellWidth
    }

    color: "transparent"
    mask: Region {}

    Ear {
        anchors.top: parent.top
        anchors.left: parent.left
        radius: Theme.frameRadius
        holeCorner: "bottomRight"
    }

    Ear {
        anchors.top: parent.top
        anchors.right: parent.right
        radius: Theme.frameRadius
        holeCorner: "bottomLeft"
    }

    Ear {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        radius: Theme.frameRadius
        holeCorner: "topRight"
    }

    Ear {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        radius: Theme.frameRadius
        holeCorner: "topLeft"
    }
}
