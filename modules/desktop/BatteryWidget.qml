import QtQuick
import qs.theme
import qs.services
import qs.components

// Battery charge as a ring, with the state and the time left
Item {
    id: root

    readonly property color tint: BatteryInfo.low ? Theme.error : (BatteryInfo.plugged ? Theme.success : Theme.accent)

    implicitWidth: Math.max(250, row.implicitWidth)
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: 18

        Item {
            width: 96
            height: 96

            ArcRing {
                anchors.fill: parent
                startAngle: -90
                sweep: 360
                thickness: 9
                value: BatteryInfo.available ? BatteryInfo.percent / 100 : 0
                color: root.tint
            }
            Column {
                anchors.centerIn: parent

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: BatteryInfo.charging
                    text: "\uDB80\uDC84"
                    color: root.tint
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 14
                }
                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: BatteryInfo.available ? BatteryInfo.percent + "%" : "—"
                    font.pixelSize: 22
                    font.weight: Theme.fontWeightBold
                }
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            StyledText {
                text: !BatteryInfo.available ? I18n.tr("battery.none") : (BatteryInfo.charging ? I18n.tr("battery.charging") : (BatteryInfo.full ? I18n.tr("battery.full") : I18n.tr("battery.discharging")))
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Theme.fontWeightBold
            }
            StyledText {
                visible: BatteryInfo.timeText !== ""
                text: BatteryInfo.charging ? I18n.tr("battery.untilFull", {
                    time: BatteryInfo.timeText
                }) : I18n.tr("battery.left", {
                    time: BatteryInfo.timeText
                })
                color: Theme.subtext
                font.pixelSize: 12
            }
            StyledText {
                visible: BatteryInfo.powerW >= 0.5
                text: I18n.tr("battery.power", {
                    n: BatteryInfo.powerW.toFixed(1)
                })
                color: Theme.subtext
                font.pixelSize: 12
            }
            StyledText {
                visible: BatteryInfo.health > 0
                text: I18n.tr("battery.health", {
                    n: BatteryInfo.health
                })
                color: Theme.subtext
                font.pixelSize: 12
            }
        }
    }
}
