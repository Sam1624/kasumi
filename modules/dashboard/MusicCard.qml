import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

// Player strip for the overview: a round cover that turns while music plays,
// ringed by the track progress (click or drag the ring to seek).
DashCard {
    id: card

    property bool active: true
    signal openMedia

    readonly property int pad: 14
    readonly property real coverBox: height - pad * 2

    implicitHeight: 128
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
        strength: 0.55
        dim: 0.45
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: card.pad
        spacing: 16

        Item {
            id: disc
            Layout.preferredWidth: card.coverBox
            Layout.preferredHeight: card.coverBox

            property bool seeking: false
            property real seekRatio: 0

            ArcRing {
                anchors.fill: parent
                startAngle: -90
                sweep: 360
                thickness: 4
                duration: disc.seeking ? 0 : 900
                value: disc.seeking ? disc.seekRatio : Media.progress
                color: Theme.accent
                trackColor: Qt.alpha(Theme.text, 0.12)
            }

            CoverArt {
                id: cover
                anchors.centerIn: parent
                width: parent.width - 16
                height: width
                radius: width / 2
                url: Media.artUrl
                fallbackUrl: Media.defaultArtUrl
                shadow: true

                NumberAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 24000
                    loops: Animation.Infinite
                    running: card.active && Media.hasPlayer
                    paused: running && !Media.playing
                }
            }

            // Spindle
            Rectangle {
                anchors.centerIn: parent
                width: 12
                height: 12
                radius: 6
                color: Theme.base
                opacity: cover.ready ? 0.85 : 0
                border.width: 2
                border.color: Qt.alpha(Theme.text, 0.25)
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                preventStealing: true

                function onRing(mouse) {
                    const dx = mouse.x - width / 2, dy = mouse.y - height / 2;
                    return Math.sqrt(dx * dx + dy * dy) > cover.width / 2 - 2;
                }
                function ratioAt(mouse) {
                    const a = Math.atan2(mouse.y - height / 2, mouse.x - width / 2) * 180 / Math.PI + 90;
                    return ((a + 360) % 360) / 360;
                }

                onPressed: mouse => {
                    if (Media.canSeek && onRing(mouse)) {
                        disc.seeking = true;
                        disc.seekRatio = ratioAt(mouse);
                    }
                }
                onPositionChanged: mouse => {
                    if (disc.seeking)
                        disc.seekRatio = ratioAt(mouse);
                }
                onReleased: mouse => {
                    if (disc.seeking) {
                        Media.seekTo(disc.seekRatio);
                        disc.seeking = false;
                    } else if (!onRing(mouse))
                        card.openMedia();
                }
                onCanceled: disc.seeking = false
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                StyledText {
                    text: Media.hasPlayer ? Media.player.identity : I18n.tr("media.noPlayer")
                    color: Theme.accent
                    font.pixelSize: Theme.labelSize
                    font.weight: Theme.fontWeightBold
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 1.2
                }

                EqBars {
                    running: card.active && Media.playing
                    visible: Media.playing
                }
            }

            Marquee {
                Layout.fillWidth: true
                Layout.topMargin: 2
                text: Media.displayTitle
                pixelSize: Theme.fontSizeLarge + 3
                weight: Theme.fontWeightBold
                run: cardHover.hovered && card.active
            }

            Marquee {
                Layout.fillWidth: true
                text: Media.hasPlayer ? Media.displayArtist : I18n.tr("media.startMusic")
                color: Theme.subtext
                pixelSize: Theme.fontSizeSmall - 2
                weight: Theme.fontWeightMedium
                run: cardHover.hovered && card.active
            }

            StyledText {
                Layout.topMargin: 4
                visible: Media.hasPlayer
                text: Media.fmt(disc.seeking ? disc.seekRatio * Media.length : Media.position) + "  /  " + Media.fmt(Media.length)
                color: Theme.subtext
                font.pixelSize: Theme.labelSize
                font.weight: Theme.fontWeightMedium
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 4

            IconButton {
                size: 34
                iconSize: 20
                icon: "\uDB81\uDCAE"
                idleColor: "transparent"
                hoverColor: Qt.alpha(Theme.text, 0.14)
                enabledBtn: Media.hasPlayer && Media.player.canGoPrevious
                onClicked: Media.previous()
            }

            PlayButton {
                size: 50
                playing: Media.playing
                enabledBtn: Media.hasPlayer && Media.player.canTogglePlaying
                onClicked: Media.togglePlaying()
            }

            IconButton {
                size: 34
                iconSize: 20
                icon: "\uDB81\uDCAD"
                idleColor: "transparent"
                hoverColor: Qt.alpha(Theme.text, 0.14)
                enabledBtn: Media.hasPlayer && Media.player.canGoNext
                onClicked: Media.next()
            }
        }
    }
}
