import QtQuick
import QtQuick.Shapes
import qs.theme

// Circular gauge: a track and a rounded progress arc. The default is an open
// ring with the gap at the bottom; sweep 360 with start -90 makes a full circle.
Item {
    id: ring

    property real value: 0
    property color color: Theme.accent
    property color trackColor: Qt.alpha(Theme.text, 0.08)
    property real thickness: 6
    property real startAngle: 135
    property real sweep: 270
    property int duration: 500

    property real shown: Math.max(0, Math.min(1, value))
    Behavior on shown {
        NumberAnimation {
            duration: ring.duration
            easing.type: Easing.OutCubic
        }
    }

    readonly property real r: Math.min(width, height) / 2 - thickness / 2

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: ring.trackColor
            strokeWidth: ring.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: ring.width / 2
                centerY: ring.height / 2
                radiusX: ring.r
                radiusY: ring.r
                startAngle: ring.startAngle
                sweepAngle: ring.sweep
            }
        }

        ShapePath {
            strokeColor: ring.shown > 0.004 ? ring.color : "transparent"
            strokeWidth: ring.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: ring.width / 2
                centerY: ring.height / 2
                radiusX: ring.r
                radiusY: ring.r
                startAngle: ring.startAngle
                sweepAngle: ring.sweep * ring.shown
            }
        }
    }
}
