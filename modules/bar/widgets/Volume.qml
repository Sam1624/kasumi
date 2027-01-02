import QtQuick
import qs.theme
import qs.services
import qs.components

BarPill {
    id: root
    interactive: true
    tooltip: (Audio.sink ? (Audio.sink.description || Audio.sink.nickname || I18n.tr("bar.sound")) : I18n.tr("bar.sound")) + "\n" + I18n.tr("bar.volumeHint")
    level: Audio.muted ? 0 : Audio.volume
    onClicked: Audio.toggleMute()
    onWheel: delta => Audio.changeVolume(delta > 0 ? 0.05 : -0.05)

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Audio.icon
        color: Audio.muted ? Theme.subtext : Theme.barAccent
        font.pixelSize: Theme.fontSizeNormal + 5
        font.weight: Theme.fontWeightBold
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        visible: !Theme.barCompact
        text: Math.round(Audio.volume * 100) + "%"
        color: Audio.muted ? Theme.subtext : Theme.text
        font.weight: Theme.fontWeightBold
    }
}
