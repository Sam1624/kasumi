import QtQuick
import qs.theme
import qs.services
import qs.components

BarPill {
    id: root

    readonly property color tint: MouseBattery.low ? Theme.error : (MouseBattery.charging ? Theme.success : Theme.barAccent)

    visible: MouseBattery.present
    interactive: true
    spacing: 4
    level: MouseBattery.hasValue ? MouseBattery.percent / 100 : -1
    levelColor: tint
    opacity: MouseBattery.stale ? 0.6 : 1
    onClicked: MouseBattery.refresh()
    tooltip: {
        const n = MouseBattery.name || I18n.tr("mouse.app");
        if (MouseBattery.status === "noaccess")
            return n + "\n" + I18n.tr("mouse.noAccess");
        if (!MouseBattery.hasValue)
            return n + "\n" + I18n.tr("mouse.noReply");
        const ago = Math.round((Date.now() - MouseBattery.lastSeen.getTime()) / 60000);
        return n + "  " + MouseBattery.percent + "%" + (MouseBattery.charging ? I18n.tr("mouse.charging") : "") + (MouseBattery.stale ? "\n" + I18n.tr("mouse.asleep", {
                n: ago
            }) : "") + "\n" + I18n.tr("bar.clickRefresh");
    }

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.animNormal
        }
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰍽"
        color: root.tint
        font.family: Theme.iconFontFamily
        font.pixelSize: Theme.fontSizeNormal + 2
        font.weight: Theme.fontWeightBold
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        // Compact: the level fill shows the charge
        visible: !Theme.barCompact || !MouseBattery.hasValue
        text: MouseBattery.status === "noaccess" ? "?" : (MouseBattery.hasValue ? MouseBattery.percent + "%" : "…")
        color: MouseBattery.hasValue ? Theme.text : Theme.subtext
        font.weight: Theme.fontWeightBold
    }

    StyledText {
        visible: MouseBattery.charging
        anchors.verticalCenter: parent.verticalCenter
        text: "󱐋"
        color: Theme.success
        font.family: Theme.iconFontFamily
        font.pixelSize: Theme.fontSizeNormal
    }
}
