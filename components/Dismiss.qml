import QtQuick
import Quickshell
import Quickshell.Wayland

// Invisible full-screen layer under an overlay panel that holds the keyboard:
// a click anywhere outside the panel emits dismissed().
PanelWindow {
    id: root

    property bool active: false
    signal dismissed

    visible: active
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs-dismiss"
    // Below the Overlay layer of the panels
    WlrLayershell.layer: WlrLayer.Top

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: root.dismissed()
    }
}
