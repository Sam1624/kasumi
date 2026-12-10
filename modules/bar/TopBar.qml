import QtQuick
import Quickshell
import qs.theme
import qs.components
import "widgets"

PanelWindow {
    id: bar

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Theme.barHeight
    color: Theme.base

    DebugFrame {
        label: "bar"
    }

    Row {
        id: leftSection
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing

        Workspaces {}
        TempStats {}
        RamStats {}
        CpuStats {}
    }

    Clock {
        anchors.centerIn: parent
    }

    Row {
        id: rightSection
        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing

        AgentIndicator {}
        // MediaPill {}
        Tray {}
        StatusIndicators {}
        NotificationBell {}
        Volume {}
        LayoutIndicator {}
        MousePill {}
        Battery {}
    }

    BarTooltipWindow {
        barWindow: bar
    }
}
