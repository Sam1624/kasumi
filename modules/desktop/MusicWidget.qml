import QtQuick
import qs.theme
import qs.services
import qs.components

// Now playing over its own blurred cover
Item {
    id: root

    property var opts: ({})
    property bool live: true
    readonly property int pad: 0

    implicitWidth: 380
    implicitHeight: root.opts.controls === false ? 116 : 156

    Watch {
        target: Media
    }

    BlurredArt {
        anchors.fill: parent
        visible: root.opts.art !== false
        radius: Theme.cardRadius
        source: cover.image
        ready: cover.ready
        strength: 0.6
        dim: 0.5
    }

    Row {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 18

        CoverArt {
            id: cover
            anchors.verticalCenter: parent.verticalCenter
            width: parent.height
            height: parent.height
            radius: 18
            shadow: true
            url: Media.artUrl
            fallbackUrl: Media.defaultArtUrl
        }

        Column {
            width: parent.width - cover.width - parent.spacing
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Marquee {
                width: parent.width
                text: Media.displayTitle
                pixelSize: 17
                weight: Theme.fontWeightBold
                run: Media.playing && root.live
                runFor: 15000
            }
            StyledText {
                width: parent.width
                text: Media.displayArtist
                color: Theme.subtext
                elide: Text.ElideRight
            }

            Item {
                width: 1
                height: 8
            }

            WaveSeek {
                width: parent.width
                height: 14
                progress: Media.progress
                playing: Media.playing
                animate: root.opts.wave !== false && root.live
                fps: 30
                canSeek: false
            }

            Item {
                visible: controls.visible
                width: 1
                height: 4
            }

            Row {
                id: controls
                visible: root.opts.controls !== false
                spacing: 10

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "\uDB81\uDCAE"
                    idleColor: "transparent"
                    onClicked: Media.previous()
                }
                PlayButton {
                    size: 40
                    playing: Media.playing
                    enabledBtn: Media.hasPlayer
                    onClicked: Media.togglePlaying()
                }
                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "\uDB81\uDCAD"
                    idleColor: "transparent"
                    onClicked: Media.next()
                }
            }
        }
    }
}
