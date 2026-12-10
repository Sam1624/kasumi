import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

RowLayout {
    property string icon: ""
    property real value: 0
    property color barColor: Theme.accent
    spacing: 8

    StyledText {
        Layout.preferredWidth: 16
        text: parent.icon
        color: parent.barColor
        font.pixelSize: Theme.fontSizeSmall - 1
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 5
        radius: 2.5
        color: Theme.overlay

        Rectangle {
            height: parent.height
            radius: 2.5
            width: Math.max(height, parent.width * Math.max(0, Math.min(1, parent.parent.value)))
            color: parent.parent.barColor

            Behavior on width {
                NumberAnimation {
                    duration: Theme.animSlow
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    StyledText {
        Layout.preferredWidth: 34
        horizontalAlignment: Text.AlignRight
        text: Math.round(parent.value * 100) + "%"
        color: Theme.subtext
        font.pixelSize: Theme.fontSizeSmall - 3
    }
}
