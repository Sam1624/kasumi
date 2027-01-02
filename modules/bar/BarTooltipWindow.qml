import QtQuick
import Quickshell
import qs.theme
import qs.state
import qs.components

PopupWindow {
    id: tip

    required property var barWindow
    // With a bar on every monitor, only the one holding the hovered pill shows it
    required property Item barContent
    readonly property bool mine: {
        for (let i = BarTooltip.owner; i; i = i.parent)
            if (i === barContent)
                return true;
        return false;
    }

    anchor.window: barWindow
    anchor.rect.x: Math.round(BarTooltip.centerX - implicitWidth / 2)
    anchor.rect.y: Theme.barHeight + 6
    anchor.adjustment: PopupAdjustment.Slide

    property real reveal: BarTooltip.shown && mine ? 1 : 0
    visible: (BarTooltip.shown && mine) || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: BarTooltip.shown && tip.mine ? Theme.animNormal : Theme.animFast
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
        color: Theme.panel
        border.width: 1
        border.color: Theme.outline
        opacity: tip.reveal
        y: -6 * (1 - tip.reveal)

        // One row per line; an icon at the start of a line gets its own face
        Column {
            id: label
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: BarTooltip.text.split("\n")

                IconLabel {
                    required property string modelData
                    readonly property var parts: modelData.match(/^((?:[\uE000-\uF8FF]|[\uDB80-\uDBFF][\uDC00-\uDFFF])+)\s*(.*)$/)
                    icon: parts ? parts[1] : ""
                    text: parts ? parts[2] : modelData
                    pixelSize: Theme.fontSizeSmall - 2
                }
            }
        }
    }
}
