import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "glyphs.js" as G

// The last error Hyprland gave for a change made from Settings.
Rectangle {
    Layout.fillWidth: true
    visible: HyprSettings.lastError !== ""
    implicitHeight: msg.implicitHeight + 20
    radius: Theme.innerRadius
    color: Qt.alpha(Theme.error, 0.12)

    StyledText {
        id: msg
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 12
        text: G.alert + "  " + HyprSettings.lastError
        color: Theme.error
        font.pixelSize: Theme.fontSizeSmall - 2
        wrapMode: Text.Wrap
    }
}
