import QtQuick
import Quickshell.Services.Pipewire
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components

BarPill {
    id: root

    // Apps recording audio, excluding our own cava
    readonly property var micUsers: Pipewire.nodes.values.filter(n => n.isStream && n.properties && n.properties["media.class"] === "Stream/Input/Audio" && n.properties["application.process.binary"] !== "cava" && n.properties["application.name"] !== "cava")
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
                apps: micUsers.map(n => n.properties["application.name"] || n.name).join(", ")
            }));
        if (Caffeine.enabled)
            lines.push("󰅶  " + I18n.tr("bar.status.caffeine"));
        if (NightLight.enabled)
            lines.push("󰖔  " + I18n.tr("bar.status.nightLight", {
                temp: Config.nightTemp
            }));
        return lines.join("\n");
    }

    PwObjectTracker {
        objects: root.micUsers
    }

    StyledText {
        visible: root.micInUse
        anchors.verticalCenter: parent.verticalCenter
        text: "󰍬"
        color: Theme.error
        font.family: Theme.iconFontFamily
        font.pixelSize: Theme.fontSizeNormal + 2

        SequentialAnimation on opacity {
            running: root.micInUse
            loops: Animation.Infinite
            NumberAnimation {
                to: 0.45
                duration: 900
                easing.type: Easing.InOutSine
            }
            NumberAnimation {
                to: 1
                duration: 900
                easing.type: Easing.InOutSine
            }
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
