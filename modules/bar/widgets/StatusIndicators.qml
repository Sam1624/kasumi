import QtQuick
import Quickshell.Services.Pipewire
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components

BarPill {
    id: root

    // Apps recording audio, excluding our own cava. Only a node's constant
    // fields: its properties need a PwObjectTracker, and a tracker fed by a
    // list built from those properties loops, then rebinds nodes while a
    // reload tears PipeWire down (a crash in pw_proxy_destroy)
    readonly property var micUsers: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioInStream && n.name.toLowerCase().indexOf("cava") < 0)
    readonly property bool micInUse: micUsers.length > 0
    readonly property bool any: Caffeine.enabled || NightLight.enabled || micInUse

    visible: any
    interactive: true
    spacing: 6
    onClicked: PopupState.openDashboard(4)
    tooltip: {
        const lines = [];
        if (micInUse)
            lines.push("󰍬  " + I18n.tr("bar.status.mic", {
                apps: micUsers.map(n => n.description || n.nickname || n.name).join(", ")
            }));
        if (Caffeine.enabled)
            lines.push("󰅶  " + I18n.tr("bar.status.caffeine"));
        if (NightLight.enabled)
            lines.push("󰖔  " + I18n.tr("bar.status.nightLight", {
                temp: Config.nightTemp
            }));
        return lines.join("\n");
    }

    StyledText {
        visible: root.micInUse
        anchors.verticalCenter: parent.verticalCenter
        text: "󰍬"
        color: Theme.error
        font.family: Theme.iconFontFamily
        font.pixelSize: Theme.fontSizeNormal + 2
        opacity: micPulse.value

        PulseTimer {
            id: micPulse
            running: root.micInUse
            low: 0.45
        }
    }
    StyledText {
        visible: Caffeine.enabled
        anchors.verticalCenter: parent.verticalCenter
        text: "󰅶"
        color: Theme.warning
        font.family: Theme.iconFontFamily
        font.pixelSize: Theme.fontSizeNormal + 2
    }
    StyledText {
        visible: NightLight.enabled
        anchors.verticalCenter: parent.verticalCenter
        text: "󰖔"
        color: Theme.accentAlt
        font.family: Theme.iconFontFamily
        font.pixelSize: Theme.fontSizeNormal + 2
    }
}
