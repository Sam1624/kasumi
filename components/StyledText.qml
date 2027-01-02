import QtQuick
import qs.theme

Text {
    // Only icons (private-use glyphs, the Nerd Font ones included): drawn
    // with the icon face rather than whatever face fontconfig falls back to
    readonly property bool glyphsOnly: /^(?:\s|[\uE000-\uF8FF]|[\uDB80-\uDBFF][\uDC00-\uDFFF])+$/.test(text)

    color: Theme.text
    font.family: glyphsOnly ? Theme.glyphFontFamily : Theme.fontFamily
    font.pixelSize: Theme.fontSizeNormal
    font.weight: Theme.fontWeightNormal
}
