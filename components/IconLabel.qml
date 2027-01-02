import QtQuick
import qs.theme

// An icon and a line of text, each in its own face: the icon in the Nerd
// Font face (see StyledText), the text in the chosen font. One string with
// both would leave the icon to fontconfig's fallback.
Item {
    id: root

    property string icon: ""
    property string text: ""
    property color color: Theme.text
    property color iconColor: color
    property int pixelSize: Theme.fontSizeNormal
    property int weight: Theme.fontWeightNormal
    property int elide: Text.ElideNone
    property int wrapMode: Text.NoWrap
    property real lineHeight: 1
    // Gap between icon and text, in spaces of the text's font
    property real spaces: 2
    // Icon after the text instead of before it
    property bool iconAfter: false
    readonly property alias label: lbl

    readonly property real gap: icon !== "" && text !== "" ? metrics.advanceWidth(" ") * spaces : 0

    implicitWidth: ic.implicitWidth + gap + lbl.implicitWidth
    implicitHeight: Math.max(ic.implicitHeight, lbl.implicitHeight)

    FontMetrics {
        id: metrics
        font: lbl.font
    }

    StyledText {
        id: ic
        visible: root.icon !== ""
        width: visible ? implicitWidth : 0
        x: root.iconAfter ? Math.min(lbl.contentWidth, lbl.width) + root.gap : 0
        // Centred on the first line of the text
        y: (Math.min(lbl.implicitHeight, metrics.height * root.lineHeight) - implicitHeight) / 2
        text: root.icon
        color: root.iconColor
        font.pixelSize: root.pixelSize
        font.weight: root.weight
    }

    StyledText {
        id: lbl
        x: root.iconAfter ? 0 : ic.width + root.gap
        width: Math.max(0, root.width - ic.width - root.gap)
        text: root.text
        color: root.color
        font.pixelSize: root.pixelSize
        font.weight: root.weight
        elide: root.elide
        wrapMode: root.wrapMode
        lineHeight: root.lineHeight
    }
}
