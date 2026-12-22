pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services

// Login screen themes: a palette, a layout, a clock and an animated scene shown
// when no background is set. See greeter/themes/README.md.
Singleton {
    id: root

    // Colours of the wallpaper, copied from the shell
    property var wallpaper: ({})

    readonly property var list: [
        {
            id: "auto",
            name: I18n.tr("greeter.themeAuto"),
            layout: "center",
            clock: "bold",
            scene: "mist",
            colors: null
        }
    ].concat(GreeterLists.themes)
    readonly property var current: list.find(t => t.id === GreeterConfig.theme) ?? list[0]
    readonly property string layout: ["center", "side", "split"].includes(current.layout) ? current.layout : "center"
    readonly property string clock: current.clock || "bold"
    readonly property string scene: current.scene || "mist"

    // Theme colour names → names used by the palette of the shell
    readonly property var names: ({
            background: "background",
            text: "foreground",
            muted: "color8",
            accent: "color4",
            accent2: "color5",
            red: "color1",
            green: "color2",
            yellow: "color3"
        })
    readonly property var fallback: ({
            background: "#1E1E2E",
            text: "#D2ECEB",
            muted: "#93A5A4",
            accent: "#ECB3EF",
            accent2: "#AFEB75",
            red: "#F8516F",
            green: "#7194F9",
            yellow: "#ECB699"
        })

    function palette(theme) {
        if (theme && theme.colors)
            return Object.assign({}, fallback, theme.colors);
        const out = Object.assign({}, fallback);
        for (const key in names)
            if (wallpaper[names[key]])
                out[key] = wallpaper[names[key]];
        return out;
    }

    function apply() {
        const colors = palette(current), out = {};
        for (const key in names)
            out[names[key]] = colors[key];
        WallustColors.apply(JSON.stringify(out));
    }

    onCurrentChanged: apply()
    onWallpaperChanged: apply()

    FileView {
        path: GreeterConfig.dataDir + "/colors.json"
        blockLoading: true
        printErrors: false
        onLoaded: {
            try {
                root.wallpaper = JSON.parse(text());
            } catch (e) {
                console.warn("GreeterThemes: failed to parse colors.json:", e);
            }
        }
    }
}
