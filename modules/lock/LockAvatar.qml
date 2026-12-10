import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import qs.theme
import qs.components
import qs.config

Item {
    id: root

    property int size: 104
    property bool busy: false
    property bool failed: false
    readonly property int ring: 4
    readonly property int gapW: 5

    implicitWidth: size + (ring + gapW) * 2
    implicitHeight: implicitWidth

    Rectangle {
        anchors.centerIn: parent
        width: parent.width
        height: width
        radius: width / 2
        color: root.failed ? Theme.error : Theme.accent
        opacity: root.busy ? 0.35 : 0.16
        layer.enabled: true
        layer.effect: MultiEffect {
            blurEnabled: true
            blurMax: 48
            blur: 1
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animSlow
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: Theme.animSlow
            }
        }
    }

    Shape {
        id: ringShape
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        readonly property real r: width / 2

        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            fillGradient: ConicalGradient {
                centerX: ringShape.r
                centerY: ringShape.r
                angle: 90
                GradientStop {
                    position: 0
                    color: root.failed ? Theme.error : Theme.accent
                }
                GradientStop {
                    position: 0.5
                    color: root.failed ? Qt.darker(Theme.error, 1.6) : Theme.accentAlt
                }
                GradientStop {
                    position: 1
                    color: root.failed ? Theme.error : Theme.accent
                }
            }

            PathAngleArc {
                centerX: ringShape.r
                centerY: ringShape.r
                radiusX: ringShape.r
                radiusY: ringShape.r
                startAngle: 0
                sweepAngle: 360
            }
            PathMove {
                x: ringShape.r * 2 - root.ring
                y: ringShape.r
            }
            PathAngleArc {
                centerX: ringShape.r
                centerY: ringShape.r
                radiusX: ringShape.r - root.ring
                radiusY: ringShape.r - root.ring
                startAngle: 0
                sweepAngle: 360
            }
        }

        RotationAnimation on rotation {
            from: 0
            to: 360
            duration: root.busy ? 900 : 9000
            loops: Animation.Infinite
            running: true
        }
    }

    Rectangle {
        id: mask
        anchors.centerIn: parent
        width: root.size
        height: root.size
        radius: width / 2
        visible: false
        layer.enabled: true
    }

    Rectangle {
        anchors.centerIn: parent
        width: root.size
        height: root.size
        radius: width / 2
        color: Theme.overlay
        visible: img.status !== Image.Ready

        StyledText {
            anchors.centerIn: parent
            text: ""
            color: Theme.accent
            font.pixelSize: 44
        }
    }

    Image {
        id: img
        anchors.centerIn: parent
        width: root.size
        height: root.size
        visible: false
        source: Config.avatarPath !== "" ? "file://" + Config.avatarPath : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 256
        sourceSize.height: 256
        asynchronous: true
    }

    MultiEffect {
        anchors.centerIn: parent
        width: root.size
        height: root.size
        source: img
        visible: img.status === Image.Ready
        maskEnabled: true
        maskSource: mask
    }
}
