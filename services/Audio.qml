pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Volume and microphone through native PipeWire, no wpctl polling.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property bool ready: sink !== null && sink.ready && sink.audio !== null
    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property bool muted: ready ? sink.audio.muted : false

    readonly property bool micReady: source !== null && source.ready && source.audio !== null
    readonly property real micVolume: micReady ? source.audio.volume : 0
    readonly property bool micMuted: micReady ? source.audio.muted : false

    readonly property string icon: {
        if (muted || volume <= 0.001)
            return "󰝟";
        if (volume >= 0.7)
            return "󰕾";
        if (volume >= 0.3)
            return "󰖀";
        return "󰕿";
    }
    readonly property string micIcon: micMuted ? "" : ""

    function setVolume(v) {
        if (!ready)
            return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function changeVolume(delta) {
        setVolume(volume + delta);
    }

    function toggleMute() {
        if (ready)
            sink.audio.muted = !sink.audio.muted;
    }

    function setMicVolume(v) {
        if (!micReady)
            return;
        source.audio.muted = false;
        source.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleMicMute() {
        if (micReady)
            source.audio.muted = !source.audio.muted;
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }
}
