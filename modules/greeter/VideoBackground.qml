import QtQuick
import QtMultimedia

// Muted looping video. Loaded only when a video is set, so the greeter still
// works without qt6-multimedia.
Item {
    id: root

    property url source
    property real speed: 1
    readonly property bool ready: player.hasVideo && player.playbackState === MediaPlayer.PlayingState

    MediaPlayer {
        id: player
        source: root.source
        videoOutput: output
        loops: MediaPlayer.Infinite
        playbackRate: root.speed
        onSourceChanged: play()
        onErrorOccurred: (error, text) => console.warn("Greeter video:", text)
    }

    VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
}
