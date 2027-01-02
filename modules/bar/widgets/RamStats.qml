import QtQuick
import qs.theme
import qs.state
import qs.services
import qs.components

BarPill {
    interactive: true
    onClicked: PopupState.openDashboard(2)
    tooltip: I18n.tr("bar.ram", {
        used: SystemStats.ramUsed.toFixed(1),
        total: SystemStats.ramTotal.toFixed(1),
        pct: Math.round(SystemStats.ramFrac * 100)
    }) + (SystemStats.swapTotal > 0 ? "\n" + I18n.tr("bar.swap", {
            used: SystemStats.swapUsed.toFixed(1),
            total: SystemStats.swapTotal.toFixed(1)
        }) : "") + "\n\n" + I18n.tr("bar.clickSystemTab")
    level: SystemStats.ramFrac
    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰍛"
        color: Theme.barAccent
        font.pixelSize: Theme.fontSizeNormal + (Theme.barCompact ? 6 : 10)
        font.weight: Theme.fontWeightBold
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: !SystemStats.ready ? "…" : Theme.barCompact ? Math.round(SystemStats.ramFrac * 100) + "%" : SystemStats.ramUsed.toFixed(2) + " / " + SystemStats.ramTotal.toFixed(0) + " GB"
        font.weight: Theme.fontWeightBold
    }
}
