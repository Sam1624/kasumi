import QtQuick
import Quickshell
import qs.theme
import qs.state

PanelWindow {
    anchors {
        top: true
        right: true
        bottom: true
    }
    implicitWidth: Theme.shellWidth
    color: Theme.base

    MouseArea {
        anchors.centerIn: parent
        width: parent.width
        height: parent.height * 0.45
        hoverEnabled: true
        onContainsMouseChanged: PopupState.notificationsTrigger = containsMouse
    }
}
