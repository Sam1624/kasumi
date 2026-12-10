import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Card {
    id: card

    property bool active: true
    signal openMedia

    readonly property int pad: 14

    implicitHeight: 140
    radius: Theme.radius / 2
    clip: true

    Watch {
        target: Media
        when: card.active
    }

    HoverHandler {
        id: cardHover
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => Media.changeVolume(event.angleDelta.y > 0 ? 0.05 : -0.05)
    }

    BlurredArt {
        anchors.fill: parent
        radius: card.radius
        source: cover.image
        ready: cover.ready
        strength: 0.5
        dim: 0.4
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: card.pad
        spacing: 16

        CoverArt {
            id: cover
            Layout.preferredWidth: card.height - card.pad * 2
            Layout.preferredHeight: card.height - card.pad * 2
            url: Media.artUrl
            fallbackUrl: Media.defaultArtUrl
            radius: Theme.tileRadius + 4
            shadow: true
            scale: Media.playing ? 1 : 0.94

            Behavior on scale {
                NumberAnimation {
                    duration: Theme.animSlow
                    easing.type: Easing.OutBack
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: card.openMedia()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 2

            Marquee {
                Layout.fillWidth: true
                text: Media.displayTitle
                pixelSize: Theme.fontSizeNormal + 4
                weight: Theme.fontWeightBold
                run: cardHover.hovered && card.active
            }

            Marquee {
                Layout.fillWidth: true
                text: Media.displayArtist
                color: Theme.subtext
                pixelSize: Theme.fontSizeSmall - 1
                weight: Theme.fontWeightMedium
                run: cardHover.hovered && card.active
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                StyledText {
                    text: Media.fmt(seek.seeking ? seek.shown * Media.length : Media.position)
                    font.pixelSize: Theme.fontSizeNormal + 2
                    font.weight: Theme.fontWeightBold
                }

                StyledText {
                    text: "/ " + Media.fmt(Media.length)
                    color: Theme.subtext
                    font.weight: Theme.fontWeightMedium
                }

                EqBars {
                    running: card.active && Media.playing
                    visible: Media.playing
                }

                Item {
                    Layout.fillWidth: true
                }

                PlayButton {
                    size: 50
                    playing: Media.playing
                    enabledBtn: Media.hasPlayer && Media.player.canTogglePlaying
                    onClicked: Media.togglePlaying()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                IconButton {
                    size: 30
                    iconSize: 20
                    icon: "󰒮"
                    idleColor: "transparent"
                    hoverColor: Qt.alpha(Theme.text, 0.14)
                    enabledBtn: Media.hasPlayer && Media.player.canGoPrevious
                    onClicked: Media.previous()
                }

                WaveSeek {
                    id: seek
                    Layout.fillWidth: true
                    implicitHeight: 28
                    progress: Media.progress
                    playing: Media.playing
                    canSeek: Media.canSeek
                    animate: card.active
                    onSeekRequested: ratio => Media.seekTo(ratio)
                }

                IconButton {
                    size: 30
                    iconSize: 20
                    icon: "󰒭"
                    idleColor: "transparent"
                    hoverColor: Qt.alpha(Theme.text, 0.14)
                    enabledBtn: Media.hasPlayer && Media.player.canGoNext
                    onClicked: Media.next()
                }
            }
        }
    }
}
