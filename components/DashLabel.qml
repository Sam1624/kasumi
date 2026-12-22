import QtQuick
import QtQuick.Layouts
import qs.theme

// Quiet section label: accent glyph, small spaced capitals, optional trailing note.
RowLayout {
    id: label

    property string icon: ""
    property string title: ""
    property string trailing: ""
    property color iconColor: Theme.accent

    spacing: 7

    StyledText {
        visible: label.icon !== ""
        text: label.icon
        color: label.iconColor
        font.family: Theme.iconFontFamily
        font.pixelSize: 14
    }

    StyledText {
        text: label.title
        color: Theme.subtext
        font.pixelSize: Theme.labelSize
        font.weight: Theme.fontWeightBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1.2
    }

    Item {
        Layout.fillWidth: true
    }

    StyledText {
        visible: label.trailing !== ""
        text: label.trailing
        color: Theme.subtext
        font.pixelSize: Theme.labelSize
    }
}
