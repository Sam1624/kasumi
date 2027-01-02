import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

// Group title: a coloured dot, the name, the count and a fading rule
Item {
    id: head
    property string title: ""
    property int count: 0
    property color tint: Theme.subtext

    width: parent ? parent.width : 0
    height: 30

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 12
        spacing: 8

        Rectangle {
            implicitWidth: 7
            implicitHeight: 7
            radius: 3.5
            color: head.tint
        }
        StyledText {
            text: head.title
            color: head.tint
            font.pixelSize: Theme.labelSize
            font.weight: Theme.fontWeightBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1.0
        }
        StyledText {
            text: head.count
            color: Theme.subtext
            font.pixelSize: Theme.labelSize
            font.weight: Theme.fontWeightBold
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: Qt.alpha(head.tint, 0.3)
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }
    }
}
