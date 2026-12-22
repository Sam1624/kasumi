import QtQuick
import QtQuick.Shapes
import qs.theme

// Slowly drifting clouds of colour ("kasumi" is Japanese for mist).
Item {
    id: root

    Repeater {
        model: 7

        Shape {
            id: cloud
            required property int index
            readonly property real size: root.width * (0.45 + 0.12 * (index % 4))
            readonly property color tint: index % 3 === 0 ? Theme.accentAlt : Theme.accent
            property real phase: index / 7

            width: size
            height: size
            x: root.width * (0.5 + 0.48 * Math.cos(2 * Math.PI * (phase + index * 0.37))) - size / 2
            y: root.height * (0.55 + 0.42 * Math.sin(2 * Math.PI * (phase * (index % 2 ? 1 : -1) + index * 0.21))) - size / 2
            opacity: 0.30 + 0.10 * Math.sin(2 * Math.PI * (phase * 2 + index / 5))
            preferredRendererType: Shape.CurveRenderer

            NumberAnimation on phase {
                from: cloud.index / 7
                to: cloud.index / 7 + 1
                duration: 60000 + cloud.index * 9000
                loops: Animation.Infinite
            }

            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: cloud.size / 2
                    centerY: cloud.size / 2
                    centerRadius: cloud.size / 2
                    focalX: centerX
                    focalY: centerY
                    GradientStop {
                        position: 0
                        color: cloud.tint
                    }
                    GradientStop {
                        position: 0.5
                        color: Qt.alpha(cloud.tint, 0.35)
                    }
                    GradientStop {
                        position: 1
                        color: Qt.alpha(cloud.tint, 0)
                    }
                }
                PathAngleArc {
                    centerX: cloud.size / 2
                    centerY: cloud.size / 2
                    radiusX: cloud.size / 2
                    radiusY: cloud.size / 2
                    startAngle: 0
                    sweepAngle: 360
                }
            }
        }
    }
}
