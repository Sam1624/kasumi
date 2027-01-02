import QtQuick
import Quickshell
import qs.theme
import qs.config
import qs.components
import qs.state

PanelWindow {
    id: edge

    readonly property size screenSize: screen ? Qt.size(screen.width, screen.height) : Qt.size(0, 0)

    anchors {
        top: true
        right: true
        bottom: true
    }
    implicitWidth: Theme.shellWidth
    color: Config.glass ? "transparent" : Theme.base

    WallFrost {
        anchors.fill: parent
        visible: Config.glass
        screenSize: edge.screenSize
        area: Qt.rect(edge.screenSize.width - width, Theme.barHeight, width, height)
    }

    MouseArea {
        anchors.centerIn: parent
        width: parent.width
        height: parent.height * 0.45
        hoverEnabled: true
        onContainsMouseChanged: {
            if (containsMouse)
                PopupState.pointerScreen = edge.screen;
            PopupState.notificationsTrigger = containsMouse;
        }
    }
}
