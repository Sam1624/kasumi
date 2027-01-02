import QtQuick
import QtQuick.Shapes

// Soft light behind an element: an ellipse of colour fading to nothing at
// its edge. Put it under the element, larger than it.
Shape {
    id: glow

    property color color: "white"
    property real strength: 0.35

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: "transparent"
        strokeWidth: 0
        fillGradient: RadialGradient {
            centerX: glow.width / 2
            centerY: glow.height / 2
            centerRadius: Math.max(glow.width, glow.height) / 2
            focalX: centerX
            focalY: centerY
            GradientStop {
                position: 0
                color: Qt.alpha(glow.color, glow.strength)
            }
            GradientStop {
                position: 0.45
                color: Qt.alpha(glow.color, glow.strength * 0.45)
            }
            GradientStop {
                position: 1
                color: Qt.alpha(glow.color, 0)
            }
        }
        // The gradient is round: squash it into the item's shape
        fillTransform: PlanarTransform.fromScale(glow.width >= glow.height ? 1 : glow.width / Math.max(1, glow.height), glow.height > glow.width ? 1 : glow.height / Math.max(1, glow.width), glow.width / 2, glow.height / 2)

        PathRectangle {
            x: 0
            y: 0
            width: glow.width
            height: glow.height
        }
    }
}
