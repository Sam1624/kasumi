import QtQuick
import Quickshell
import qs.theme
import qs.state

PanelWindow {
    anchors {
        top: true
        left: true
        bottom: true
    }
    implicitWidth: Theme.shellWidth
    color: Theme.base

    MouseArea {
        anchors.centerIn: parent
        width: parent.width
        height: 200
        hoverEnabled: true
        onContainsMouseChanged: PopupState.powerTrigger = containsMouse
    }
}
