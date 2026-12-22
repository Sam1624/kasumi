pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Current wallpaper path: Config.lockWallpaper if set, otherwise asked from
// the wallpaper daemon (skwd-wall, swww, hyprpaper).
Singleton {
    id: root

    property string detected: ""
    readonly property string path: Config.lockWallpaper !== "" ? Config.lockWallpaper : detected
    readonly property string url: path !== "" ? "file://" + path : ""

    function apply(file) {
        Quickshell.execDetached(Config.wallpaperCommand.map(a => a.replace("%s", file)));
        detected = file;
        if (Config.wallustAfterWallpaper)
            wallustLater.restart();
        refreshLater.restart();
    }

    Timer {
        id: wallustLater
        interval: 800
        onTriggered: Wallust.regenerate()
    }

    Timer {
        id: refreshLater
        interval: 1500
        onTriggered: root.refresh()
    }

    function refresh() {
        if (!proc.running)
            proc.running = true;
    }

    Process {
        id: proc
        command: ["sh", "-c", "{ pgrep -a 'skwd-wall|hyprpaper|swaybg|wpaperd|mpvpaper'; swww query 2>/dev/null; } " + "| grep -oE '/[^ ]+\\.(png|jpe?g|webp|bmp|gif)' | tail -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim();
                if (p !== "")
                    root.detected = p;
            }
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
