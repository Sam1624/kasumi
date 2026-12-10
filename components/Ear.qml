import QtQuick
import QtQuick.Shapes
import qs.theme

// Concave corner that blends a panel into the bar or the screen frame.
// holeCorner: corner of the square that holds the centre of the cut-out:
// "topLeft" | "topRight" | "bottomLeft" | "bottomRight".
Shape {
    id: ear

    property string holeCorner: "bottomLeft"
    property real radius: Theme.radius
    property color color: Theme.base

    readonly property real cx: holeCorner.indexOf("Left") >= 0 ? 0 : radius
    readonly property real cy: holeCorner.indexOf("top") === 0 ? 0 : radius
    readonly property real sx: radius - cx
    readonly property real sy: radius - cy
    readonly property real angleA: sy < cy ? 270 : 90
    readonly property real angleB: sx > cx ? 0 : 180

    implicitWidth: radius
    implicitHeight: radius
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: ear.color
        strokeColor: "transparent"
        strokeWidth: 0
        startX: ear.sx
        startY: ear.sy

        PathLine {
            x: ear.cx
            y: ear.sy
        }
        PathAngleArc {
            centerX: ear.cx
            centerY: ear.cy
            radiusX: ear.radius
            radiusY: ear.radius
            startAngle: ear.angleA
            sweepAngle: ((ear.angleB - ear.angleA + 540) % 360) - 180
        }
        PathLine {
            x: ear.sx
            y: ear.sy
        }
    }
}
