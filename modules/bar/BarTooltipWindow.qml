import QtQuick
import Quickshell
import qs.theme
import qs.state
import qs.components

PopupWindow {
    id: tip

    required property var barWindow

    anchor.window: barWindow
    anchor.rect.x: Math.round(BarTooltip.centerX - implicitWidth / 2)
    anchor.rect.y: Theme.barHeight + 6
    anchor.adjustment: PopupAdjustment.Slide

    property real reveal: BarTooltip.shown ? 1 : 0
    visible: BarTooltip.shown || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: BarTooltip.shown ? Theme.animNormal : Theme.animFast
            easing.type: Easing.OutCubic
        }
    }
    color: "transparent"
    implicitWidth: label.implicitWidth + 24
    implicitHeight: label.implicitHeight + 16

    Rectangle {
        id: bubble
        anchors.fill: parent
        radius: Theme.tileRadius - 2
        color: Theme.base
        border.width: 1
        border.color: Theme.outline
        opacity: tip.reveal
        y: -6 * (1 - tip.reveal)

        StyledText {
            id: label
            anchors.centerIn: parent
            text: BarTooltip.text
            font.pixelSize: Theme.fontSizeSmall - 2
            lineHeight: 1.15
        }
    }
}
