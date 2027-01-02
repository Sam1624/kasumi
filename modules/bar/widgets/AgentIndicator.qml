import QtQuick
import qs.theme
import qs.services
import qs.components

BarPill {
    id: root
    interactive: true
    onClicked: AgentActivity.stop()
    visible: AgentActivity.active
    spacing: 6
    border.width: 1
    border.color: Theme.warning

    StyledText {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        text: "󰚩"
        color: Theme.warning
        font.pixelSize: Theme.fontSizeNormal + 3
        font.weight: Theme.fontWeightBold
        opacity: agentPulse.value

        PulseTimer {
            id: agentPulse
            running: AgentActivity.active
            period: 1200
            low: 0.35
        }
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        visible: !Theme.barCompact
        text: AgentActivity.lastAction !== "" ? AgentActivity.lastAction : I18n.tr("bar.agent")
        font.weight: Theme.fontWeightBold
    }
}
