import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import qs.theme
import qs.services
import qs.config
import qs.components

ColumnLayout {
    id: page

    property bool active: false
    property int gap: 10

    // Playback streams. audio/properties are only filled in for tracked nodes,
    // so track every stream first and filter on audio afterwards.
    readonly property var streamNodes: Pipewire.nodes.values.filter(n => n.isStream)
    readonly property var streams: streamNodes.filter(n => n.audio && n.properties && n.properties["media.class"] === "Stream/Output/Audio")

    function appName(node) {
        const p = node.properties || {};
        return p["application.name"] || node.description || node.nickname || node.name || I18n.tr("media.app");
    }

    function appIcon(node) {
        const p = node.properties || {};
        const ic = p["application.icon-name"] || p["application.process.binary"] || "";
        return ic !== "" ? Quickshell.iconPath(ic, true) : "";
    }

    spacing: gap

    PwObjectTracker {
        objects: page.streamNodes
    }

    Watch {
        target: Media
        when: page.active
    }
    Watch {
        target: Cava
        when: page.active && Media.playing
    }
    Watch {
        target: Lyrics
        when: page.active
    }

    DashCard {
        id: hero
        Layout.fillWidth: true
        implicitHeight: 220
        clip: true

        HoverHandler {
            id: heroHover
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => Media.changeVolume(event.angleDelta.y > 0 ? 0.05 : -0.05)
        }

        BlurredArt {
            anchors.fill: parent
            radius: hero.radius
            source: cover.image
            ready: cover.ready
            strength: 0.6
            dim: 0.42
        }

        Row {
            id: bars
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            height: parent.height * 0.62
            spacing: 3
            opacity: Media.playing ? 0.32 : 0

            readonly property int count: Cava.bars
            readonly property real barW: (hero.width - 8 - spacing * (count - 1)) / count

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animPanel
                }
            }

            Repeater {
                model: bars.count

                delegate: Item {
                    required property int index
                    width: bars.barW
                    height: bars.height

                    readonly property real v: Media.playing && Cava.values.length > index ? Cava.values[index] : 0

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: Math.max(3, parent.height * parent.v)
                        topLeftRadius: width / 2
                        topRightRadius: width / 2
                        gradient: Gradient {
                            GradientStop {
                                position: 0
                                color: Theme.accent
                            }
                            GradientStop {
                                position: 1
                                color: Qt.alpha(Theme.accentAlt, 0.1)
                            }
                        }

                        Behavior on height {
                            NumberAnimation {
                                duration: 70
                            }
                        }
                    }
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 22

            CoverArt {
                id: cover
                Layout.preferredWidth: 176
                Layout.preferredHeight: 176
                url: Media.artUrl
                fallbackUrl: Media.defaultArtUrl
                radius: Theme.cardRadius - 6
                shadow: true
                scale: Media.playing ? 1 : 0.93

                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.animSlow
                        easing.type: Easing.OutBack
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 3

                Row {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: Media.players

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool current: modelData === Media.player

                            visible: Media.players.length > 1 || current
                            implicitWidth: chipText.implicitWidth + 18
                            implicitHeight: 22
                            radius: 11
                            color: current ? Qt.alpha(Theme.accent, Media.players.length > 1 ? 1 : 0.18) : (chipArea.containsMouse ? Theme.overlay : Qt.alpha(Theme.base, 0.5))

                            Behavior on color {
                                ColorAnimation {
                                    duration: Theme.animFast
                                }
                            }

                            IconLabel {
                                id: chipText
                                anchors.centerIn: parent
                                icon: "󰎈"
                                text: parent.modelData.identity
                                color: parent.current && Media.players.length > 1 ? Theme.base : (parent.current ? Theme.accent : Theme.text)
                                pixelSize: Theme.fontSizeSmall - 4
                                weight: Theme.fontWeightBold
                            }

                            MouseArea {
                                id: chipArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Media.selectPlayer(parent.modelData)
                            }
                        }
                    }

                    StyledText {
                        visible: !Media.hasPlayer
                        text: I18n.tr("media.noPlayer")
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                }

                Item {
                    implicitHeight: 4
                }

                Marquee {
                    Layout.fillWidth: true
                    text: Media.displayTitle
                    pixelSize: Theme.fontSizeLarge + 10
                    weight: Font.Black
                    run: page.active && heroHover.hovered
                }

                Marquee {
                    Layout.fillWidth: true
                    text: Media.hasPlayer ? Media.displayArtist + (Media.album !== "" ? "  ·  " + Media.album : "") : I18n.tr("media.startMusic")
                    color: Theme.subtext
                    pixelSize: Theme.fontSizeSmall - 1
                    weight: Theme.fontWeightMedium
                    run: page.active && heroHover.hovered
                }

                Item {
                    Layout.fillHeight: true
                }

                WaveSeek {
                    id: seek
                    Layout.fillWidth: true
                    implicitHeight: 26
                    progress: Media.progress
                    playing: Media.playing
                    canSeek: Media.canSeek
                    animate: page.active
                    amplitude: 3.5
                    waveLength: 26
                    onSeekRequested: ratio => Media.seekTo(ratio)
                }

                RowLayout {
                    Layout.fillWidth: true

                    StyledText {
                        text: Media.fmt(seek.seeking ? seek.shown * Media.length : Media.position)
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                        font.weight: Theme.fontWeightBold
                    }

                    // Why shuffle or repeat does nothing: the player does not
                    // offer it over MPRIS (browsers never do)
                    StyledText {
                        id: unsupportedHint
                        readonly property string what: shuffleBtn.pointerOver && !shuffleBtn.enabledBtn || flash.running && flash.what === "shuffle" ? "shuffle" : loopBtn.pointerOver && !loopBtn.enabledBtn || flash.running && flash.what === "loop" ? "loop" : ""
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        opacity: what !== "" && Media.hasPlayer ? 1 : 0
                        text: what === "" ? "" : I18n.tr(what === "shuffle" ? "media.noShuffle" : "media.noLoop", {
                            player: Media.identity || I18n.tr("media.thisPlayer")
                        })
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3

                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.animFast
                            }
                        }

                        Timer {
                            id: flash
                            property string what: ""
                            interval: 2500
                        }
                    }

                    StyledText {
                        text: Media.fmt(Media.length)
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                        font.weight: Theme.fontWeightBold
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10

                    IconButton {
                        id: shuffleBtn
                        size: 32
                        iconSize: 15
                        icon: "󰒝"
                        idleColor: "transparent"
                        hoverColor: Qt.alpha(Theme.text, 0.12)
                        active: Media.hasPlayer && Media.player.shuffle
                        enabledBtn: Media.hasPlayer && Media.player.shuffleSupported
                        onClicked: Media.player.shuffle = !Media.player.shuffle
                        onRefused: {
                            flash.what = "shuffle";
                            flash.restart();
                        }
                    }

                    IconButton {
                        size: 38
                        iconSize: 22
                        icon: "󰒮"
                        idleColor: "transparent"
                        hoverColor: Qt.alpha(Theme.text, 0.12)
                        enabledBtn: Media.hasPlayer && Media.player.canGoPrevious
                        onClicked: Media.previous()
                    }

                    PlayButton {
                        size: 52
                        playing: Media.playing
                        enabledBtn: Media.hasPlayer && Media.player.canTogglePlaying
                        onClicked: Media.togglePlaying()
                    }

                    IconButton {
                        size: 38
                        iconSize: 22
                        icon: "󰒭"
                        idleColor: "transparent"
                        hoverColor: Qt.alpha(Theme.text, 0.12)
                        enabledBtn: Media.hasPlayer && Media.player.canGoNext
                        onClicked: Media.next()
                    }

                    IconButton {
                        id: loopBtn
                        size: 32
                        iconSize: 15
                        icon: Media.hasPlayer && Media.player.loopState === MprisLoopState.Track ? "󰑘" : "󰑖"
                        idleColor: "transparent"
                        hoverColor: Qt.alpha(Theme.text, 0.12)
                        active: Media.hasPlayer && Media.player.loopState !== MprisLoopState.None
                        enabledBtn: Media.hasPlayer && Media.player.loopSupported
                        onClicked: {
                            const s = Media.player.loopState;
                            Media.player.loopState = s === MprisLoopState.None ? MprisLoopState.Playlist : (s === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None);
                        }
                        onRefused: {
                            flash.what = "loop";
                            flash.restart();
                        }
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: page.gap

        LyricsCard {
            visible: Config.lyricsEnabled
            Layout.fillWidth: true
            implicitHeight: 230
            active: page.active
        }

        DashCard {
            Layout.preferredWidth: 250
            Layout.fillWidth: !Config.lyricsEnabled
            implicitHeight: 230

            ColumnLayout {
                id: mixCol
                anchors.fill: parent
                anchors.margins: Theme.cardPad
                spacing: 8

                DashLabel {
                    Layout.fillWidth: true
                    icon: ""
                    title: I18n.tr("media.mixer")
                }

                QuickSlider {
                    Layout.fillWidth: true
                    icon: Audio.icon
                    value: Audio.muted ? 0 : Audio.volume
                    onMoved: v => Audio.setVolume(v)
                    onIconClicked: Audio.toggleMute()
                }

                Repeater {
                    model: page.streams.slice(0, 3)

                    delegate: StreamRow {
                        Layout.fillWidth: true
                        name: page.appName(modelData)
                        iconSource: page.appIcon(modelData)
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: page.streams.length === 0
                    text: I18n.tr("media.noStreams")
                    color: Theme.subtext
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSizeSmall - 3
                }

                Item {
                    Layout.fillHeight: true
                }
            }
        }
    }
}
