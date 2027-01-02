import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme

// Shown only while a widget is moved or resized: its snapshot and
// the snap guides. Takes no input; the moved widget keeps the pointer.
PanelWindow {
    id: root

    required property var desk

    screen: desk.screen
    visible: desk.dragged !== null || linger.running
    WlrLayershell.namespace: "qs-desktop-drag"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.exclusiveZone: -1
    color: "transparent"
    mask: Region {}

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Stays a moment after the drop, until the widget has moved there
    readonly property bool dragging: desk.dragged !== null
    onDraggingChanged: if (!dragging)
        linger.restart()

    Timer {
        id: linger
        interval: 120
    }

    Repeater {
        model: root.desk.guides

        Rectangle {
            required property var modelData
            x: modelData.vertical ? Math.round(modelData.pos) : 0
            y: modelData.vertical ? 0 : Math.round(modelData.pos)
            width: modelData.vertical ? 1 : root.width
            height: modelData.vertical ? root.height : 1
            color: Qt.alpha(Theme.accent, 0.7)
        }
    }

    Image {
        x: root.desk.ghostPos.x
        y: root.desk.ghostPos.y
        width: root.desk.ghostSize.width
        height: root.desk.ghostSize.height
        source: root.desk.ghostUrl
        cache: false
    }

    Rectangle {
        visible: root.dragging
        x: root.desk.ghostPos.x
        y: root.desk.ghostPos.y
        width: root.desk.ghostSize.width
        height: root.desk.ghostSize.height
        radius: root.desk.ghostRadius
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha(Theme.accent, 0.8)
    }
}
