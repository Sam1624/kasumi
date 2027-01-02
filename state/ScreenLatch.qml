import QtQuick
import qs.state

// Keeps a panel window on PopupState.panelScreen, but moves it only while it
// is hidden: a panel that is shown stays on the monitor it opened on.
QtObject {
    id: latch

    required property var window

    function sync() {
        const s = PopupState.panelScreen;
        if (window && !window.visible && s && window.screen !== s)
            window.screen = s;
    }

    property Connections _panel: Connections {
        target: PopupState
        function onPanelScreenChanged() {
            latch.sync();
        }
    }
    property Connections _window: Connections {
        target: latch.window
        function onVisibleChanged() {
            latch.sync();
        }
    }
    Component.onCompleted: sync()
}
