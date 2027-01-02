import QtQuick
import Quickshell
import qs.theme
import qs.config
import qs.components

PanelWindow {
    id: edge

    readonly property size screenSize: screen ? Qt.size(screen.width, screen.height) : Qt.size(0, 0)

    anchors {
        bottom: true
        left: true
        right: true
    }
    implicitHeight: Theme.bottomHeight
    color: Config.glass ? "transparent" : Theme.base

    WallFrost {
        anchors.fill: parent
        visible: Config.glass
        screenSize: edge.screenSize
        area: Qt.rect(0, edge.screenSize.height - height, width, height)
    }
}
