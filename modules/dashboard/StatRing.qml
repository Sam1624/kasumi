import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import qs.theme
import qs.components

Card {
    id: sr
    property string icon: ""
    property string title: ""
    property real value: 0
    property string centerText: ""
    property string detail: ""
    property color ringColor: Theme.accent
    property real shown: value

    Behavior on shown {
        NumberAnimation {
            duration: 450
            easing.type: Easing.OutCubic
        }
    }

    implicitHeight: 148

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 6

        Item {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 78
            Layout.preferredHeight: 78

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: Theme.overlay
                    strokeWidth: 7
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: 39
                        centerY: 39
                        radiusX: 34
                        radiusY: 34
                        startAngle: 135
                        sweepAngle: 270
                    }
                }

                ShapePath {
                    strokeColor: sr.shown > 0.004 ? sr.ringColor : "transparent"
                    strokeWidth: 7
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: 39
                        centerY: 39
                        radiusX: 34
                        radiusY: 34
                        startAngle: 135
                        sweepAngle: 270 * Math.max(0, Math.min(1, sr.shown))
                    }
                }
            }

            StyledText {
                anchors.centerIn: parent
                text: sr.centerText
                font.pixelSize: Theme.fontSizeNormal + 2
                font.weight: Theme.fontWeightBold
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                text: sr.icon
                color: sr.ringColor
                font.pixelSize: Theme.fontSizeNormal
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: sr.title
            font.pixelSize: Theme.fontSizeSmall - 1
            font.weight: Theme.fontWeightBold
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: sr.detail
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 3
        }
    }
}
