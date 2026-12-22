pragma Singleton
import QtQuick
import Quickshell

// Design tokens: colours, geometry, fonts and animations.
Singleton {
    id: root

    readonly property color base: WallustColors.background
    readonly property color surface: Qt.lighter(WallustColors.background, 2.0)
    readonly property color overlay: Qt.lighter(WallustColors.background, 1.30)
    readonly property color surfaceHover: Qt.lighter(surface, 1.25)
    readonly property color outline: Qt.alpha(text, 0.07)
    // Card fill and tonal accent wash for highlighted cards
    readonly property color card: Qt.alpha(surface, 0.72)
    readonly property color tonal: Qt.alpha(accent, 0.16)

    readonly property color text: WallustColors.foreground
    readonly property color subtext: WallustColors.color8

    readonly property color accent: WallustColors.color4
    readonly property color accentAlt: WallustColors.color5
    readonly property color success: WallustColors.color2
    readonly property color warning: WallustColors.color3
    readonly property color error: WallustColors.color1

    readonly property int barHeight: 25
    readonly property int bottomHeight: 5
    readonly property int shellWidth: 7
    readonly property int radius: 40
    readonly property int tileRadius: 14
    readonly property int frameRadius: 18
    readonly property int spacing: 10
    // Dashboard cards: radii are concentric with the panel (radius - padding)
    readonly property int cardRadius: 24
    readonly property int innerRadius: 14
    readonly property int cardPad: 14
    readonly property int labelSize: 11
    readonly property int padding: 12

    readonly property string fontFamily: "JetBrainsMono Nerd Font Mono"
    readonly property string iconFontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSizeSmall: 14
    readonly property int fontSizeNormal: 14
    readonly property int fontSizeLarge: 16

    readonly property int fontWeightNormal: Font.Normal
    readonly property int fontWeightMedium: Font.Medium
    readonly property int fontWeightBold: Font.Bold

    readonly property int animFast: 120
    readonly property int animNormal: 200
    readonly property int animSlow: 320
    readonly property int animPanel: 420

    // Material 3 style curves (for Easing.BezierSpline)
    readonly property var curveEmphasized: [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
    readonly property var curveEmphasizedAccel: [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]
    readonly property var curveStandard: [0.2, 0.0, 0.0, 1.0, 1.0, 1.0]
    readonly property var curveSpring: [0.34, 1.45, 0.64, 1.0, 1.0, 1.0]
}
