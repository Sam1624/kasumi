import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

// Slider for a number in [from, to] with a step and a value label.
// moved(v) fires while dragging, committed(v) once on release.
RowLayout {
    id: vs

    property real from: 0
    property real to: 1
    property real stepSize: 0.01
    property real value: 0
    property int decimals: 0
    property string unit: ""
    property real preferredWidth: 220
    // Optional text for the value instead of number + unit
    property var format: null
    signal moved(real v)
    signal committed(real v)

    property bool dragging: false
    property real dragValue: 0
    readonly property real shown: dragging ? dragValue : value
    readonly property real frac: to > from ? Math.max(0, Math.min(1, (shown - from) / (to - from))) : 0

    spacing: 10

    function snap(v) {
        const s = Math.round((v - from) / stepSize) * stepSize + from;
        return Math.max(from, Math.min(to, parseFloat(s.toFixed(6))));
    }

    Item {
        Layout.preferredWidth: vs.preferredWidth
        Layout.preferredHeight: 22

        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: 3
            color: Qt.alpha(Theme.text, 0.09)

            Rectangle {
                width: Math.max(height, track.width * vs.frac)
                height: parent.height
                radius: 3
                color: Theme.accent
            }
        }

        Rectangle {
            x: (parent.width - width) * vs.frac
            anchors.verticalCenter: parent.verticalCenter
            width: area.pressed ? 20 : (area.containsMouse ? 18 : 16)
            height: width
            radius: width / 2
            color: Theme.accent
            border.width: 3
            border.color: Theme.base

            Behavior on width {
                NumberAnimation {
                    duration: Theme.animFast
                }
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.PointingHandCursor

            function valueAt(x) {
                const f = Math.max(0, Math.min(1, (x - 6) / Math.max(1, width - 12)));
                return vs.snap(vs.from + f * (vs.to - vs.from));
            }

            onPressed: mouse => {
                vs.dragging = true;
                vs.dragValue = valueAt(mouse.x);
                vs.moved(vs.dragValue);
            }
            onPositionChanged: mouse => {
                if (!vs.dragging)
                    return;
                const v = valueAt(mouse.x);
                if (v !== vs.dragValue) {
                    vs.dragValue = v;
                    vs.moved(v);
                }
            }
            onReleased: {
                vs.dragging = false;
                vs.committed(vs.dragValue);
            }
            onCanceled: vs.dragging = false
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse
            onWheel: event => {
                const v = vs.snap(vs.value + (event.angleDelta.y > 0 ? vs.stepSize : -vs.stepSize));
                vs.moved(v);
                vs.committed(v);
            }
        }
    }

    function label(v) {
        return format ? format(v) : v.toFixed(decimals) + unit;
    }

    // Widest label the slider can show: the label keeps that width, so the
    // row does not shift (and move the track under the pointer) while dragging
    TextMetrics {
        id: widest
        font: valueLabel.font
        text: {
            const vals = [vs.from, vs.to];
            const n = vs.stepSize > 0 ? Math.min(200, Math.round((vs.to - vs.from) / vs.stepSize)) : 0;
            for (let i = 1; i < n; i++)
                vals.push(vs.snap(vs.from + i * vs.stepSize));
            return vals.map(v => vs.label(v)).reduce((a, b) => b.length > a.length ? b : a, "");
        }
    }

    StyledText {
        id: valueLabel
        Layout.minimumWidth: 56
        Layout.preferredWidth: Math.ceil(widest.advanceWidth) + 2
        horizontalAlignment: Text.AlignRight
        text: vs.label(vs.shown)
        color: Theme.subtext
        font.pixelSize: Theme.fontSizeSmall - 2
        font.features: {
            "tnum": 1
        }
    }
}
