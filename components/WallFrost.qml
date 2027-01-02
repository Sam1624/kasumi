import QtQuick
import QtQuick.Effects
import qs.theme
import qs.config
import qs.services

// Glass made from the wallpaper itself: the blurred piece of it under this
// item, then the tint. Every surface that meets the screen frame (bar,
// edges, corners, panels) uses it with the same settings, so they match
// where they meet. Hyprland's blur would also show windows behind, but it
// redoes the whole screen whenever anything below changes.
Item {
    id: root

    // Screen size, and where this item sits on that screen
    required property size screenSize
    required property rect area
    property color tint: Theme.panel
    // What is drawn instead while there is no glass (off, or still loading)
    property color fallback: Theme.base
    property real blur: Config.glassBlur
    property real saturation: Config.glassSaturation
    property real brightness: Config.glassBrightness
    // false: draw nothing here, only feed `texture` (corner shapes fill from it)
    property bool show: true

    // Wide enough that the blur near an edge sees the same wallpaper as the
    // neighbouring surface does
    readonly property int spread: Math.ceil(Math.max(16, blur))
    readonly property bool ready: Config.glass && wall.status === Image.Ready
    // The wallpaper the blur reads: `spread` px beyond each edge, cut at the
    // screen's edges, where the blur repeats the last pixels instead of
    // fading into nothing
    readonly property rect reach: {
        const x0 = Math.max(0, area.x - spread);
        const y0 = Math.max(0, area.y - spread);
        const x1 = Math.max(x0 + 1, Math.min(screenSize.width, area.x + area.width + spread));
        const y1 = Math.max(y0 + 1, Math.min(screenSize.height, area.y + area.height + spread));
        return Qt.rect(x0, y0, x1 - x0, y1 - y0);
    }
    // The tinted glass around this item (reach): its top-left corner is at
    // texturePos in this item's coordinates
    readonly property Item texture: tex
    readonly property point texturePos: Qt.point(reach.x - area.x, reach.y - area.y)

    clip: true

    Image {
        id: wall
        width: root.screenSize.width
        height: root.screenSize.height
        source: Config.glass && Wallpaper.frostUrl !== "" ? Wallpaper.frostUrl + (Wallpaper.frostGeneration > 0 ? "#" + Wallpaper.frostGeneration : "") : ""
        fillMode: Image.PreserveAspectCrop
        // A small copy: cheaper, and the blur spreads wider
        sourceSize.width: root.screenSize.width / 4
        sourceSize.height: root.screenSize.height / 4
        asynchronous: true
    }
    ShaderEffectSource {
        id: part
        visible: false
        sourceItem: wall
        hideSource: true
        sourceRect: root.reach
        textureSize: Qt.size(Math.max(1, Math.ceil(sourceRect.width / 4)), Math.max(1, Math.ceil(sourceRect.height / 4)))
    }

    Item {
        id: glassLayer
        x: root.texturePos.x
        y: root.texturePos.y
        width: root.reach.width
        height: root.reach.height

        MultiEffect {
            anchors.fill: parent
            visible: root.ready
            source: part
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            blurMax: Math.max(1, Math.round(root.blur))
            blurMultiplier: 1
            saturation: root.saturation
            brightness: root.brightness
        }
        Rectangle {
            anchors.fill: parent
            color: root.ready ? root.tint : root.fallback
        }
    }

    ShaderEffectSource {
        id: tex
        visible: false
        sourceItem: glassLayer
        hideSource: !root.show
    }
}
