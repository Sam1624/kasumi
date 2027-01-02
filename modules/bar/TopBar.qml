import QtQuick
import Quickshell
import qs.theme
import qs.config
import qs.state
import qs.components

PanelWindow {
    id: bar

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Theme.barHeight
    color: Config.glass ? "transparent" : Theme.base

    WallFrost {
        anchors.fill: parent
        visible: Config.glass
        screenSize: bar.screen ? Qt.size(bar.screen.width, bar.screen.height) : Qt.size(0, 0)
        area: Qt.rect(0, 0, width, height)
    }

    DebugFrame {
        label: "bar"
    }

    // Tells the panels which monitor is in use before one of them opens
    HoverHandler {
        onHoveredChanged: if (hovered)
            PopupState.pointerScreen = bar.screen
    }

    BarSection {
        id: leftSection
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        barScreen: bar.screen
        ids: Config.barLeft
    }

    // In the middle of the bar unless a side reaches it: then it moves away
    // from that side instead of being drawn over
    BarSection {
        id: centerSection
        readonly property real gap: Theme.barGap
        x: Math.round(Math.max(leftSection.width + gap, Math.min(bar.width - rightSection.width - 2 - gap - width, (bar.width - width) / 2)))
        anchors.verticalCenter: parent.verticalCenter
        barScreen: bar.screen
        ids: Config.barCenter
    }

    BarSection {
        id: rightSection
        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        barScreen: bar.screen
        ids: Config.barRight
    }

    BarTooltipWindow {
        barWindow: bar
        barContent: leftSection.parent
    }
}
