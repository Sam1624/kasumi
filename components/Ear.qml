import QtQuick
import QtQuick.Shapes
import qs.theme

// Concave corner that blends a panel into the bar or the screen frame.
// holeCorner: corner of the square that holds the centre of the cut-out:
// "topLeft" | "topRight" | "bottomLeft" | "bottomRight".
// With frost set (a WallFrost that reaches over this corner, such as the
// panel's own) the corner is filled with that glass instead of a colour.
Shape {
    id: ear

    property string holeCorner: "bottomLeft"
    property real radius: Theme.radius
    property color color: Theme.panel
    property WallFrost frost: null

    // Where the frost's texture starts, in this corner's coordinates. The
    // corner and its panel move together, so x and y only mark relayouts.
    readonly property point frostOrigin: {
        void (x + y + width);
        if (!frost || !frost.ready)
            return Qt.point(0, 0);
        void (frost.x + frost.y + frost.width + frost.height);
        return frost.mapToItem(ear, frost.texturePos.x, frost.texturePos.y);
    }
    readonly property bool frosted: !!frost && frost.ready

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
        fillColor: "transparent"
        fillItem: ear.frosted ? ear.frost.texture : null
        fillTransform: PlanarTransform.fromTranslate(ear.frostOrigin.x, ear.frostOrigin.y)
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

    ShapePath {
        fillColor: ear.frosted ? "transparent" : ear.color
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
