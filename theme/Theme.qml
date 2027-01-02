pragma Singleton
import QtQuick
import Quickshell
import qs.config

// Design tokens: colours, geometry, fonts and animations.
Singleton {
    id: root

    readonly property color base: WallustColors.background
    // Bars and panels: the wallust background, see-through when glass is on,
    // over the frosted wallpaper (WallFrost) or, for panels with live blur
    // on, over Hyprland's blur (it ignores pixels under glassCutoff)
    readonly property real glassAlpha: Config.glassTint
    // Under the tint, so a light tint still gets blurred
    readonly property real glassCutoff: Math.max(0.1, Math.min(0.6, glassAlpha - 0.05))
    readonly property color panel: Config.glass ? Qt.alpha(base, glassAlpha) : base
    readonly property color surface: Qt.lighter(WallustColors.background, 2.0)
    readonly property color overlay: Qt.lighter(WallustColors.background, 1.30)
    readonly property color surfaceHover: Qt.lighter(surface, 1.25)
    readonly property color outline: Qt.alpha(text, 0.07)
    // Card fill and tonal accent wash for highlighted cards
    readonly property color card: Qt.alpha(surface, 0.72)
    // Liquid glass plates (dashboard and settings cards): thinner than
    // `card` over the panel's glass, with a hairline rim and light along
    // the top edge
    readonly property color glassFill: Config.glass ? Qt.alpha(surface, 0.46) : card
    readonly property color glassRim: Qt.alpha(text, Config.glass ? 0.07 : 0.05)
    readonly property color glassSheen: Qt.alpha(text, 0.22)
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

    // Top bar: style and size from the settings. Pills carry their own
    // background in "pills" and a border in "outline"; in "islands" each bar
    // section draws one background behind its elements; "flat" has none.
    readonly property string barStyle: Config.barStyle
    readonly property bool barCompact: Config.barSize === "compact"
    readonly property color pillFill: barStyle === "pills" ? surface : "transparent"
    readonly property color pillHover: barStyle === "pills" ? surfaceHover : Qt.alpha(text, 0.08)
    readonly property color pillBorder: barStyle === "outline" ? Qt.alpha(text, 0.16) : "transparent"
    // Icons and level fills of bar elements: the accent or the text colour
    readonly property color barAccent: Config.barIconColor === "text" ? text : accent
    readonly property int barPad: barCompact ? 7 : padding
    readonly property int barGap: barCompact ? 5 : spacing

    readonly property string fontFamily: Config.fontFamily !== "" ? Config.fontFamily : glyphFontFamily
    // Nerd Font icons keep this face whatever font is chosen, so their size
    // and alignment do not change with it
    readonly property string glyphFontFamily: "JetBrainsMono Nerd Font Mono"
    readonly property string iconFontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSizeSmall: Config.fontSize
    readonly property int fontSizeNormal: Config.fontSize
    readonly property int fontSizeLarge: Config.fontSize + 2

    readonly property int fontWeightNormal: Config.fontWeight === "bold" ? Font.DemiBold : Config.fontWeight === "medium" ? Font.Medium : Font.Normal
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
