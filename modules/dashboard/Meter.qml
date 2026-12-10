import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

ColumnLayout {
    property string icon: ""
    property string title: ""
    property string detail: ""
    property real value: 0
    property color barColor: Theme.accent
    spacing: 4

    RowLayout {
        Layout.fillWidth: true
        StyledText {
            text: parent.parent.icon + "  " + parent.parent.title
            font.pixelSize: Theme.fontSizeSmall - 2
            font.weight: Theme.fontWeightBold
        }
        Item {
            Layout.fillWidth: true
        }
        StyledText {
            text: parent.parent.detail
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 3
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 6
        radius: 3
        color: Theme.overlay

        Rectangle {
            height: parent.height
            radius: 3
            width: Math.max(height, parent.width * Math.max(0, Math.min(1, parent.parent.value)))
            color: parent.parent.barColor

            Behavior on width {
                NumberAnimation {
                    duration: 400
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
