pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Current wallpaper path: Config.lockWallpaper if set, otherwise asked from
// the wallpaper daemon (skwd-wall, swww, hyprpaper). Skwd Wall reports a
// change at once through its event stream; the others are polled.
Singleton {
    id: root

    property string detected: ""
    readonly property string path: Config.lockWallpaper !== "" ? Config.lockWallpaper : detected
    // Each part encoded: a "#" or "%" in a file name would otherwise break it
    readonly property string url: path !== "" ? "file://" + path.split("/").map(encodeURIComponent).join("/") : ""

    // What the glass is made from: follows url Config.glassRedrawDelay seconds
    // later, once the wallpaper's own transition has finished
    property string frostUrl: ""
    // Bumped by redraw(): the glass reloads the picture even if the path is
    // the same (a file rewritten in place)
    property int frostGeneration: 0

    onUrlChanged: {
        if (frostUrl === "")
            frostUrl = url;
        else
            frostLater.restart();
    }
    Component.onCompleted: frostUrl = url

    function redraw() {
        frostLater.stop();
        frostUrl = url;
        frostGeneration++;
    }

    Timer {
        id: frostLater
        interval: Math.max(0, Config.glassRedrawDelay * 1000)
        onTriggered: root.redraw()
    }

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

    // A request while a query runs is not dropped: the query runs again
    property bool refreshAgain: false
    function refresh() {
        if (proc.running)
            refreshAgain = true;
        else
            proc.running = true;
    }

    Process {
        id: proc
        // Skwd Wall answers at once; the others only when it gave nothing
        // (swww query alone takes half a second when swww is not running)
        // Skwd's JSON keeps a path whole, spaces included; the others print
        // it among other words, so there it ends at the first space
        command: ["sh", "-c", "p=$(skwd-helm current --json 2>/dev/null | sed -n 's/.*\"path\": *\"\\([^\"]*\\.\\(png\\|jpe\\?g\\|webp\\|bmp\\|gif\\)\\)\".*/\\1/Ip' | head -n1); " + "[ -n \"$p\" ] || p=$( (pgrep -a 'skwd-wall|hyprpaper|swaybg|wpaperd|mpvpaper'; timeout 1 swww query 2>/dev/null) | grep -oiE '" + root.imagePattern + "' | head -n1); " + "printf '%s\\n' \"$p\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim();
                if (p !== "")
                    root.detected = p;
            }
        }
        onExited: if (root.refreshAgain) {
            root.refreshAgain = false;
            running = true;
        }
    }

    readonly property string imagePattern: "/[^ \"]+\\.(png|jpe?g|webp|bmp|gif)"

    // Skwd Wall's events. "applied" names the new picture, so the glass
    // starts its countdown at once; anything else may be a change too, so ask.
    Process {
        id: watch
        command: ["sh", "-c", "command -v skwd-helm >/dev/null || exit 127; exec skwd-helm watch"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                let ev = null;
                try {
                    ev = JSON.parse(line);
                } catch (e) {}
                const p = ev && ev.event === "skwd.wall.applied" && ev.data ? String(ev.data.path || "") : "";
                if (p.charAt(0) === "/" && /\.(png|jpe?g|webp|bmp|gif)$/i.test(p))
                    root.detected = p;
                else if (!ev || ev.event !== "skwd.wall.apply_result" && ev.event !== "skwd.wall.theme_done")
                    refreshSoon.restart();
            }
        }
        onExited: code => {
            // Not installed (127 from sh) or the daemon went away: retry later
            if (code !== 127)
                rewatch.restart();
        }
    }
    Timer {
        id: refreshSoon
        interval: 150
        onTriggered: root.refresh()
    }
    Timer {
        id: rewatch
        interval: 10000
        onTriggered: watch.running = true
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
