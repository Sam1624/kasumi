import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.config
import qs.components

// Rounded inner corners of the screen frame. The window ignores input
// (empty mask) and reserves no space. With glass on, each corner fills from
// a WallFrost of its own spot, the same glass as the frame around it.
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

    readonly property size screenSize: screen ? Qt.size(screen.width, screen.height) : Qt.size(0, 0)

    WallFrost {
        id: frost0
        anchors.top: parent.top
        anchors.left: parent.left
        width: Theme.frameRadius
        height: Theme.frameRadius
        visible: Config.glass
        show: false
        screenSize: corners.screenSize
        area: Qt.rect(Theme.shellWidth, Theme.barHeight, width, height)
    }
    Ear {
        anchors.top: parent.top
        anchors.left: parent.left
        radius: Theme.frameRadius
        holeCorner: "bottomRight"
        frost: Config.glass ? frost0 : null
    }

    WallFrost {
        id: frost1
        anchors.top: parent.top
        anchors.right: parent.right
        width: Theme.frameRadius
        height: Theme.frameRadius
        visible: Config.glass
        show: false
        screenSize: corners.screenSize
        area: Qt.rect(corners.screenSize.width - Theme.shellWidth - Theme.frameRadius, Theme.barHeight, width, height)
    }
    Ear {
        anchors.top: parent.top
        anchors.right: parent.right
        radius: Theme.frameRadius
        holeCorner: "bottomLeft"
        frost: Config.glass ? frost1 : null
    }

    WallFrost {
        id: frost2
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: Theme.frameRadius
        height: Theme.frameRadius
        visible: Config.glass
        show: false
        screenSize: corners.screenSize
        area: Qt.rect(Theme.shellWidth, corners.screenSize.height - Theme.bottomHeight - Theme.frameRadius, width, height)
    }
    Ear {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        radius: Theme.frameRadius
        holeCorner: "topRight"
        frost: Config.glass ? frost2 : null
    }

    WallFrost {
        id: frost3
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: Theme.frameRadius
        height: Theme.frameRadius
        visible: Config.glass
        show: false
        screenSize: corners.screenSize
        area: Qt.rect(corners.screenSize.width - Theme.shellWidth - Theme.frameRadius, corners.screenSize.height - Theme.bottomHeight - Theme.frameRadius, width, height)
    }
    Ear {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        radius: Theme.frameRadius
        holeCorner: "topLeft"
        frost: Config.glass ? frost3 : null
    }
}
