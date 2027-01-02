import QtQuick
import qs.theme
import qs.services
import qs.components

BarPill {
    tooltip: BatteryInfo.statusText + "  " + BatteryInfo.percent + "%" + (BatteryInfo.timeText !== "" ? "\n" + I18n.tr(BatteryInfo.charging ? "battery.untilFull" : "battery.remaining", {
            time: BatteryInfo.timeText
        }) : "") + (BatteryInfo.powerW > 0.5 ? "\n" + I18n.tr("battery.power", {
            n: BatteryInfo.powerW.toFixed(1)
        }) : "") + (BatteryInfo.health > 0 ? "\n" + I18n.tr("battery.health", {
            n: BatteryInfo.health
        }) : "") + (BatteryInfo.cycles >= 0 ? "\n" + I18n.tr("battery.cycles", {
            n: BatteryInfo.cycles
        }) : "")
    visible: BatteryInfo.available
    level: BatteryInfo.percent / 100
    levelColor: BatteryInfo.low ? Theme.error : (BatteryInfo.charging ? Theme.success : Theme.barAccent)

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: BatteryInfo.icon
        color: BatteryInfo.low ? Theme.error : (BatteryInfo.charging ? Theme.success : Theme.barAccent)
        font.weight: Theme.fontWeightBold
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: BatteryInfo.percent + "%"
        font.weight: Theme.fontWeightBold
    }
}
