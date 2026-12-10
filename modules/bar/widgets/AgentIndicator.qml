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
        font.bold: true

        SequentialAnimation on opacity {
            running: AgentActivity.active
            loops: Animation.Infinite
            NumberAnimation {
                to: 0.35
                duration: 600
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                to: 1.0
                duration: 600
                easing.type: Easing.InOutQuad
            }
            onRunningChanged: if (!running)
                icon.opacity = 1.0
        }
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: AgentActivity.lastAction !== "" ? AgentActivity.lastAction : I18n.tr("bar.agent")
        font.bold: true
    }
}
