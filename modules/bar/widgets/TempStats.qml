import QtQuick
import qs.theme
import qs.state
import qs.services
import qs.components

BarPill {
    interactive: true
    onClicked: PopupState.openDashboard(2)
    tooltip: I18n.tr("bar.cpuTemp", {
        temp: SystemStats.cpuTemp,
        state: SystemStats.tempState.toLowerCase()
    }) + (SystemStats.gpuUsage >= 0 ? "\n" + I18n.tr("bar.gpuLoad", {
            n: SystemStats.gpuUsage
        }) : "") + "\n\n" + I18n.tr("bar.clickSystemTab")
    level: SystemStats.tempFrac
    levelColor: SystemStats.cpuTemp >= 80 ? Theme.error : (SystemStats.cpuTemp >= 65 ? Theme.warning : Theme.barAccent)
    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰔏"
        color: SystemStats.cpuTemp >= 80 ? Theme.error : Theme.barAccent
        font.pixelSize: Theme.fontSizeNormal + 3
        font.weight: Theme.fontWeightBold
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: SystemStats.cpuTemp + (Theme.barCompact ? "°" : "°C")
        font.weight: Theme.fontWeightBold
    }
}
