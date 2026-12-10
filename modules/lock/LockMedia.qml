import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Rectangle {
    id: card

    implicitWidth: 420
    implicitHeight: 84
    radius: 26
    color: Qt.alpha(Theme.surface, 0.6)
    border.width: 1
    border.color: Qt.alpha(Theme.text, 0.08)
    clip: true

    BlurredArt {
        anchors.fill: parent
        radius: card.radius
        source: cover.image
        ready: cover.ready
        strength: 0.45
        dim: 0.35
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        CoverArt {
            id: cover
            Layout.preferredWidth: 60
            Layout.preferredHeight: 60
            url: Media.artUrl
            fallbackUrl: Media.defaultArtUrl
            radius: 16
            textureSize: 256
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Marquee {
                Layout.fillWidth: true
                text: Media.displayTitle
                weight: Theme.fontWeightBold
                run: true
            }
            StyledText {
                Layout.fillWidth: true
                text: Media.displayArtist
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 3
                elide: Text.ElideRight
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 5
                implicitHeight: 4
                radius: 2
                color: Qt.alpha(Theme.text, 0.15)

                Rectangle {
                    height: parent.height
                    radius: 2
                    width: parent.width * Media.progress
                    color: Theme.accent

                    Behavior on width {
                        NumberAnimation {
                            duration: 250
                        }
                    }
                }
            }
        }

        IconButton {
            size: 34
            iconSize: 20
            icon: "󰒮"
            idleColor: "transparent"
            hoverColor: Qt.alpha(Theme.text, 0.12)
            onClicked: Media.previous()
        }

        PlayButton {
            size: 44
            playing: Media.playing
            onClicked: Media.togglePlaying()
        }

        IconButton {
            size: 34
            iconSize: 20
            icon: "󰒭"
            idleColor: "transparent"
            hoverColor: Qt.alpha(Theme.text, 0.12)
            onClicked: Media.next()
        }
    }
}
