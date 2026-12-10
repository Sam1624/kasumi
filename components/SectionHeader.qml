import QtQuick
import QtQuick.Layouts
import qs.theme

RowLayout {
    id: header

    property string icon: ""
    property string title: ""
    property string trailing: ""
    property color iconColor: Theme.accent

    spacing: 8

    StyledText {
        visible: header.icon !== ""
        text: header.icon
        color: header.iconColor
        font.pixelSize: Theme.fontSizeNormal
    }

    StyledText {
        text: header.title
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Theme.fontWeightBold
    }

    Item {
        Layout.fillWidth: true
    }

    StyledText {
        visible: header.trailing !== ""
        text: header.trailing
        color: Theme.subtext
        font.pixelSize: Theme.fontSizeSmall - 2
    }
}
