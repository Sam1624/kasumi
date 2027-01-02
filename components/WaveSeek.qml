import QtQuick
import qs.theme

Item {
    id: seek

    property real progress: 0        // 0..1
    property bool playing: false
    property bool canSeek: false
    property bool animate: true
    // Frames per second of the wave; 0 = every frame of the screen
    property int fps: 0
    property real amplitude: 3
    property real waveLength: 22
    property real lineWidth: 4
    property color waveColor: Theme.accent
    property color trackColor: Qt.alpha(Theme.text, 0.22)

    readonly property bool seeking: area.seeking
    readonly property real shown: area.seeking ? area.dragRatio : progress
    signal seekRequested(real ratio)

    readonly property real px: Math.max(0, Math.min(width, shown * width))
    readonly property real gap: 6
    property real phase: 0
    property real ampNow: playing ? amplitude : 0

    implicitHeight: 24

    Behavior on ampNow {
        NumberAnimation {
            duration: Theme.animPanel
            easing.type: Easing.OutCubic
        }
    }

    onPxChanged: wave.requestPaint()
    onPhaseChanged: wave.requestPaint()
    onAmpNowChanged: wave.requestPaint()
    onWaveColorChanged: wave.requestPaint()
    onTrackColorChanged: wave.requestPaint()
    onWidthChanged: wave.requestPaint()

    NumberAnimation on phase {
        from: 0
        to: Math.PI * 2
        duration: 1600
        loops: Animation.Infinite
        running: seek.fps <= 0 && seek.animate && seek.playing
    }
    // A fixed, lower rate where the wave runs all the time (desktop)
    Timer {
        interval: Math.round(1000 / Math.max(1, seek.fps))
        repeat: true
        running: seek.fps > 0 && seek.animate && seek.playing
        onTriggered: seek.phase = (seek.phase + Math.PI * 2 * interval / 1600) % (Math.PI * 2)
    }

    Canvas {
        id: wave
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const w = width;
            const cy = height / 2;
            const px = seek.px;

            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.lineWidth = seek.lineWidth;

            const rs = px + seek.gap;
            if (rs < w - 8) {
                ctx.strokeStyle = seek.trackColor;
                ctx.beginPath();
                ctx.moveTo(rs, cy);
                ctx.lineTo(w - 8, cy);
                ctx.stroke();
            }

            ctx.fillStyle = seek.waveColor;
            ctx.beginPath();
            ctx.arc(w - 3, cy, seek.lineWidth * 0.62, 0, Math.PI * 2);
            ctx.fill();

            const pe = px - seek.gap + 2;
            if (pe > 2) {
                ctx.strokeStyle = seek.waveColor;
                ctx.beginPath();
                ctx.moveTo(0, cy);
                for (let x = 0; x <= pe; x += 1.5) {
                    const env = Math.max(0, Math.min(1, x / 14, (pe - x) / 10));
                    ctx.lineTo(x, cy + Math.sin(x / seek.waveLength * Math.PI * 2 - seek.phase) * seek.ampNow * env);
                }
                ctx.lineTo(pe, cy);
                ctx.stroke();
            }
        }
    }

    Rectangle {
        width: seek.lineWidth
        height: area.seeking || area.containsMouse ? seek.height - 2 : seek.height - 6
        radius: width / 2
        color: seek.waveColor
        visible: seek.canSeek
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(seek.width - width, seek.px - width / 2))

        Behavior on height {
            NumberAnimation {
                duration: Theme.animFast
            }
        }
    }

    MouseArea {
        id: area
        property bool seeking: false
        property real dragRatio: 0

        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: seek.canSeek ? Qt.PointingHandCursor : Qt.ArrowCursor

        function ratioAt(x) {
            return Math.max(0, Math.min(1, x / width));
        }

        onPressed: mouse => {
            if (!seek.canSeek)
                return;
            seeking = true;
            dragRatio = ratioAt(mouse.x);
        }
        onPositionChanged: mouse => {
            if (seeking)
                dragRatio = ratioAt(mouse.x);
        }
        onReleased: mouse => {
            if (!seeking)
                return;
            seek.seekRequested(ratioAt(mouse.x));
            seeking = false;
        }
        onCanceled: seeking = false
    }
}
