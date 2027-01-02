import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme
import qs.config
import qs.services
import "widgets.js" as W

// The widgets of one screen. Each widget is a small layer surface of its
// own, so an animated one repaints only itself. While one is moved, a layer
// over the screen shows its snapshot and the snap guides.
Scope {
    id: deskScreen

    required property var modelData
    readonly property var screen: modelData

    // Free area: inside the frame and below the bar. The screen is null for
    // a moment while a monitor is being unplugged.
    readonly property int gap: 20
    readonly property rect area: screen ? Qt.rect(Theme.shellWidth + gap, Theme.barHeight + gap, screen.width - Theme.shellWidth * 2 - gap * 2, screen.height - Theme.barHeight - Theme.bottomHeight - gap * 2) : Qt.rect(0, 0, 0, 0)
    readonly property var shown: W.all.filter(w => Config[w.key])

    // Every monitor keeps a layout of its own. The home monitor uses the
    // plain widget ids (layouts saved before there were several), the others
    // add "@name"; a widget new to a monitor starts from its home spot,
    // shrunk by how much smaller this monitor is.
    readonly property string home: Persist.get("desktopWidgetsHome", "") || (Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "")
    readonly property string keySuffix: !screen || screen.name === home ? "" : "@" + screen.name
    readonly property real homeRatio: {
        if (keySuffix === "")
            return 1;
        const hs = Quickshell.screens.find(s => s.name === home);
        if (!hs)
            return 1;
        const hw = hs.width - Theme.shellWidth * 2 - gap * 2;
        const hh = hs.height - Theme.barHeight - Theme.bottomHeight - gap * 2;
        return hw > 0 && hh > 0 ? Math.min(1, area.width / hw, area.height / hh) : 1;
    }
    // Remember which monitor is home once there is more than one
    Component.onCompleted: if (Quickshell.screens.length > 1 && home !== "" && Persist.get("desktopWidgetsHome", "") === "")
        Persist.set("desktopWidgetsHome", home)

    // Tiled or fullscreen windows hide the desktop: animations then stop
    readonly property var workspace: {
        const m = Hyprland.monitorFor(screen);
        return m ? m.activeWorkspace : null;
    }
    readonly property bool covered: {
        const ws = workspace;
        if (!ws)
            return false;
        if (ws.hasFullscreen)
            return true;
        return ws.toplevels.values.some(t => !(t.lastIpcObject && t.lastIpcObject.floating));
    }
    readonly property bool live: !covered || dragged !== null
    // No window here to take the keyboard from (see DeskItem's keyboardFocus)
    readonly property bool bare: !workspace || workspace.toplevels.values.length === 0

    // The widget being moved and where its snapshot is drawn
    property var dragged: null
    property point ghostPos: Qt.point(0, 0)
    property size ghostSize: Qt.size(0, 0)
    property real ghostRadius: 0
    property url ghostUrl
    property var guides: []         // [{ vertical, pos }]
    property var rects: ({})        // id -> rect of every placed widget

    function setRect(id, r) {
        const o = Object.assign({}, rects);
        o[id] = r;
        rects = o;
    }
    function dropRect(id) {
        if (!(id in rects))
            return;
        const o = Object.assign({}, rects);
        delete o[id];
        rects = o;
    }

    // Snaps a moved widget to the free area's edges and centre and to the
    // edges of the other widgets, and draws a guide for each snap.
    function snap(id, w, h, x, y) {
        const a = area, reach = 10, sep = 16;
        const xs = [
            {
                v: a.x,
                line: a.x
            },
            {
                v: a.x + a.width - w,
                line: a.x + a.width
            },
            {
                v: a.x + (a.width - w) / 2,
                line: a.x + a.width / 2
            }
        ];
        const ys = [
            {
                v: a.y,
                line: a.y
            },
            {
                v: a.y + a.height - h,
                line: a.y + a.height
            },
            {
                v: a.y + (a.height - h) / 2,
                line: a.y + a.height / 2
            }
        ];
        for (const k in rects) {
            if (k === id)
                continue;
            const o = rects[k];
            xs.push({
                v: o.x,
                line: o.x
            }, {
                v: o.x + o.width - w,
                line: o.x + o.width
            }, {
                v: o.x + o.width + sep,
                line: o.x + o.width + sep / 2
            }, {
                v: o.x - w - sep,
                line: o.x - sep / 2
            });
            ys.push({
                v: o.y,
                line: o.y
            }, {
                v: o.y + o.height - h,
                line: o.y + o.height
            }, {
                v: o.y + o.height + sep,
                line: o.y + o.height + sep / 2
            }, {
                v: o.y - h - sep,
                line: o.y - sep / 2
            });
        }
        const pick = (list, v) => {
            let best = null;
            for (const c of list)
                if (Math.abs(c.v - v) <= reach && (!best || Math.abs(c.v - v) < Math.abs(best.v - v)))
                    best = c;
            return best;
        };
        const gx = pick(xs, x), gy = pick(ys, y);
        const g = [];
        if (gx) {
            x = gx.v;
            g.push({
                vertical: true,
                pos: gx.line
            });
        }
        if (gy) {
            y = gy.v;
            g.push({
                vertical: false,
                pos: gy.line
            });
        }
        guides = g;
        return Qt.point(Math.round(Math.max(a.x, Math.min(a.x + a.width - w, x))), Math.round(Math.max(a.y, Math.min(a.y + a.height - h, y))));
    }

    // Free place for a widget nearest its default spot, clear of the others
    function freeSpot(id, w, h, spot) {
        const a = area, sep = 16, step = 20;
        const want = Qt.point(a.x + spot[0] * Math.max(0, a.width - w), a.y + spot[1] * Math.max(0, a.height - h));
        const others = [];
        for (const k in rects)
            if (k !== id)
                others.push(rects[k]);
        const free = (x, y) => others.every(o => x + w + sep <= o.x || o.x + o.width + sep <= x || y + h + sep <= o.y || o.y + o.height + sep <= y);
        let best = null, bestD = Infinity;
        for (let x = a.x; x <= a.x + a.width - w; x += step)
            for (let y = a.y; y <= a.y + a.height - h; y += step) {
                const d = (x - want.x) * (x - want.x) + (y - want.y) * (y - want.y);
                if (d < bestD && free(x, y)) {
                    best = Qt.point(x, y);
                    bestD = d;
                }
            }
        // No room left: keep the default spot
        return best || want;
    }

    // Floating state comes with the full window list, not with the events
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "openwindow" || event.name === "changefloatingmode")
                refresh.restart();
        }
    }
    Timer {
        id: refresh
        interval: 150
        onTriggered: Hyprland.refreshToplevels()
    }

    Variants {
        model: deskScreen.shown

        DeskItem {
            desk: deskScreen
        }
    }

    DeskOverlay {
        desk: deskScreen
    }
}
