import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components
import "widgets.js" as W

// One widget: a layer surface of its own on a frosted card (or straight on
// the wallpaper). Drag it to move it, drag its corner to resize it, right
// click it for its settings. Spot and size are kept in the state file.
PanelWindow {
    id: root

    required property var modelData
    required property var desk

    readonly property string wid: modelData.id
    readonly property var opts: W.values(modelData, Config.widgetOptions)
    readonly property var content: loader.item
    readonly property bool card: opts.background === "card"
    readonly property int pad: !card ? 0 : (content && content.pad !== undefined ? content.pad : 20)
    readonly property real natW: (content ? content.implicitWidth : 0) + pad * 2
    readonly property real natH: (content ? content.implicitHeight : 0) + pad * 2
    readonly property real cardRadius: content && content.cardRadius !== undefined ? content.cardRadius : Theme.cardRadius

    // Saved per monitor: the plain id on the home one, id@name elsewhere
    readonly property string key: wid + desk.keySuffix
    readonly property var saved: Persist.get("desktopWidgets", ({}))[key]
    readonly property var homeSaved: desk.keySuffix === "" ? undefined : Persist.get("desktopWidgets", ({}))[wid]
    readonly property var homeSpot: homeSaved ? [homeSaved[0], homeSaved[1]] : modelData.spot
    readonly property bool placed: saved !== undefined
    readonly property var spot: saved ? [saved[0], saved[1]] : homeSpot
    readonly property real savedScale: saved && saved[2] ? saved[2] : Math.round((homeSaved && homeSaved[2] ? homeSaved[2] : 1) * desk.homeRatio * 100) / 100
    // Placed by the shell rather than by hand: finds a new free place when
    // its size changes (the weather arrives, an option is switched)
    readonly property bool autoPlaced: !!saved && saved[3] === 1

    readonly property bool moving: move.active
    readonly property bool resizing: grip.active
    property real liveScale: 1
    property point holdPos: Qt.point(0, 0)

    readonly property real s: savedScale
    readonly property int w: Math.ceil(natW * s)
    readonly property int h: Math.ceil(natH * s)
    readonly property point pos: resizing ? holdPos : place(spot, w, h)
    readonly property rect rect: Qt.rect(pos.x, pos.y, w, h)

    // Faded in its old spot while its snapshot is moved
    property bool faded: false
    // Mapped again to come out on top of the widgets it was dropped on
    property bool raising: false

    screen: desk.screen
    visible: !!content && natW > 0 && !raising
    WlrLayershell.namespace: "qs-desktop"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.exclusiveZone: -1
    // Hyprland keeps the pointer on the pressed surface only when that
    // surface has the keyboard focus; without it a drag ends as soon as the
    // pointer leaves the widget. So a widget takes it while under the pointer.
    // Hyprland keeps a pressed pointer on its surface only while something
    // has the keyboard focus; on a workspace without windows nothing has it,
    // and a drag ended as soon as the pointer left the widget. There a
    // widget under the pointer takes the focus: no window loses it.
    WlrLayershell.keyboardFocus: (content && content.wantsKeyboard === true) || (desk.bare && (hover.hovered || moving || resizing)) ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    color: "transparent"
    implicitWidth: Math.max(1, w)
    implicitHeight: Math.max(1, h)

    anchors {
        top: true
        left: true
    }
    margins {
        left: pos.x
        top: pos.y
    }

    mask: Region {
        item: stage
        radius: root.card ? root.cardRadius * root.s : 0
    }

    function overlapsOthers() {
        const r = rect;
        for (const k in desk.rects) {
            const o = desk.rects[k];
            if (k !== wid && r.x < o.x + o.width && o.x < r.x + r.width && r.y < o.y + o.height && o.y < r.y + r.height)
                return true;
        }
        return false;
    }

    function raise() {
        if (overlapsOthers()) {
            raising = true;
            raiseTimer.restart();
        }
    }

    function place(sp, ww, hh) {
        const a = desk.area;
        return Qt.point(Math.round(a.x + sp[0] * Math.max(0, a.width - ww)), Math.round(a.y + sp[1] * Math.max(0, a.height - hh)));
    }

    // Spot as fractions of the free area, so it survives a new resolution:
    // [x, y] plus the scale and an auto-placed mark when they are needed
    function save(p, sc, auto) {
        const a = desk.area, ww = Math.ceil(natW * sc), hh = Math.ceil(natH * sc);
        const all = Object.assign({}, Persist.get("desktopWidgets", ({})));
        const v = [a.width > ww ? (p.x - a.x) / (a.width - ww) : 0, a.height > hh ? (p.y - a.y) / (a.height - hh) : 0];
        if (Math.abs(sc - 1) > 0.001 || auto)
            v.push(Math.round(sc * 100) / 100);
        if (auto)
            v.push(1);
        all[key] = v;
        Persist.set("desktopWidgets", all);
    }

    // A widget without a saved spot takes the free place nearest its default one
    function autoPlace() {
        if ((placed && !autoPlaced) || !content || natW <= 0 || moving || resizing)
            return;
        save(desk.freeSpot(wid, w, h, homeSpot), s, true);
    }

    onRectChanged: if (placed)
        desk.setRect(wid, rect)
    onPlacedChanged: {
        if (placed)
            desk.setRect(wid, rect);
        placeTimer.restart();
    }
    onNatWChanged: placeTimer.restart()
    onNatHChanged: if (autoPlaced)
        placeTimer.restart()
    Component.onDestruction: desk.dropRect(wid)

    Timer {
        id: raiseTimer
        interval: 30
        onTriggered: root.raising = false
    }

    Timer {
        id: placeTimer
        interval: 50
        onTriggered: root.autoPlace()
    }

    Item {
        id: stage
        anchors.fill: parent
        opacity: root.faded ? 0.25 : 1

        // Frosted glass: the blurred piece of wallpaper under the card
        ClippingRectangle {
            id: glass
            anchors.fill: parent
            visible: root.card
            radius: root.cardRadius * root.s
            color: "transparent"

            WallFrost {
                anchors.fill: parent
                screenSize: Qt.size(root.screen.width, root.screen.height)
                area: root.rect
                tint: Qt.alpha(Theme.base, Config.glassWidgetTint)
                fallback: Qt.alpha(Theme.base, 0.9)
                // Widgets float on the wallpaper: blurrier and a little darker
                // than the frame, so their text reads on any picture
                blur: Config.glassBlur * 2
                brightness: Config.glassBrightness - 0.12
            }
            Rectangle {
                anchors.fill: parent
                visible: Config.glass && Config.glassHighlight
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: Qt.alpha(Theme.text, 0.07)
                    }
                    GradientStop {
                        position: 0.5
                        color: "transparent"
                    }
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            visible: root.card || hover.hovered || root.resizing
            radius: root.card ? root.cardRadius * root.s : Theme.innerRadius
            color: "transparent"
            border.width: 1
            border.color: root.resizing ? Qt.alpha(Theme.accent, 0.8) : Qt.alpha(Theme.text, root.card ? 0.1 : 0.15)

            Behavior on border.color {
                ColorAnimation {
                    duration: Theme.animFast
                }
            }
        }

        // The widget at its own size, scaled as a whole
        Item {
            width: root.natW
            height: root.natH
            scale: root.s
            transformOrigin: Item.TopLeft

            Loader {
                id: loader
                x: root.pad
                y: root.pad
                source: root.modelData.file
                onLoaded: {
                    if (item.live !== undefined)
                        item.live = Qt.binding(() => root.desk.live);
                    if (item.opts !== undefined)
                        item.opts = Qt.binding(() => root.opts);
                }
            }
        }
    }

    HoverHandler {
        id: hover
    }

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: {
            PopupState.openSettings("widgets");
            PopupState.settingsHighlight = "prefs.widgets.row." + root.wid;
        }
    }

    // Move: the window stays put while its snapshot follows the pointer,
    // then jumps to where it was dropped
    DragHandler {
        id: move
        target: null
        enabled: !gripHover.hovered && !grip.active
        cursorShape: Qt.ClosedHandCursor

        property point start

        onActiveChanged: {
            if (active) {
                start = root.pos;
                root.desk.ghostPos = start;
                root.desk.ghostSize = Qt.size(root.w, root.h);
                root.desk.ghostRadius = root.card ? root.cardRadius * root.s : 0;
                root.desk.ghostUrl = "";
                root.desk.dragged = root;
                stage.grabToImage(r => {
                    if (root.desk.dragged === root) {
                        root.desk.ghostUrl = r.url;
                        root.faded = true;
                    }
                });
            } else {
                root.save(root.desk.ghostPos, root.s);
                root.faded = false;
                root.raise();
                root.desk.guides = [];
                root.desk.dragged = null;
            }
        }
        onTranslationChanged: {
            if (active)
                root.desk.ghostPos = root.desk.snap(root.wid, root.w, root.h, start.x + translation.x, start.y + translation.y);
        }
    }

    readonly property color gripColor: resizing || gripHover.hovered ? Theme.accent : Qt.alpha(Theme.text, 0.6)
    // A round card (the analog clock) gets its grip as two arcs on the rim
    readonly property bool round: card && cardRadius * 2 >= Math.min(natW, natH) - 1

    Shape {
        anchors.fill: parent
        visible: root.round
        opacity: gripArea.opacity
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.gripColor
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.w / 2
                centerY: root.h / 2
                radiusX: Math.min(root.w, root.h) / 2 - 8
                radiusY: radiusX
                // Centred on the bottom-right diagonal
                startAngle: 28
                sweepAngle: 34
            }
        }
        ShapePath {
            strokeColor: root.gripColor
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.w / 2
                centerY: root.h / 2
                radiusX: Math.min(root.w, root.h) / 2 - 14
                radiusY: radiusX
                // Centred on the bottom-right diagonal
                startAngle: 36
                sweepAngle: 18
            }
        }
    }

    // Resize from the bottom-right corner; the top-left corner stays put, so
    // the pointer keeps its place in the growing window. The grip sits where
    // the diagonal meets the card's rounded corner: the input mask follows the
    // card, so a grip in the very corner of a round card cannot be reached.
    Item {
        id: gripArea
        readonly property real inset: root.card ? Math.max(0, root.cardRadius * root.s * (1 - Math.SQRT1_2) - (root.round ? 10 : 6)) : 0
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: inset
        anchors.bottomMargin: inset
        width: root.round ? 38 : 28
        height: width
        opacity: hover.hovered || root.resizing ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animFast
            }
        }

        Repeater {
            model: root.round ? 0 : 2

            Rectangle {
                required property int index
                x: gripArea.width - 9 - width
                y: gripArea.height - 9 - index * 6 - 2
                width: 12 - index * 6
                height: 2
                radius: 1
                color: root.gripColor
            }
        }
        Repeater {
            model: root.round ? 0 : 2

            Rectangle {
                required property int index
                x: gripArea.width - 9 - index * 6 - 2
                y: gripArea.height - 9 - height
                width: 2
                height: 12 - index * 6
                radius: 1
                color: root.gripColor
            }
        }

        HoverHandler {
            id: gripHover
            cursorShape: Qt.SizeFDiagCursor
        }

        DragHandler {
            id: grip
            target: null
            cursorShape: Qt.SizeFDiagCursor
            // Pulling outwards leaves the small corner at once: a handler
            // only sees points inside its item until it takes the drag
            dragThreshold: 1

            property real startScale: 1

            // Like a move, the window keeps its size while its snapshot is
            // scaled: resizing a surface under the held pointer makes the
            // compositor re-enter it, and Qt takes that for a release
            onActiveChanged: {
                if (active) {
                    root.holdPos = root.pos;
                    root.liveScale = root.savedScale;
                    startScale = root.savedScale;
                    root.desk.ghostPos = root.pos;
                    root.desk.ghostSize = Qt.size(root.w, root.h);
                    root.desk.ghostRadius = root.card ? root.cardRadius * root.s : 0;
                    root.desk.ghostUrl = "";
                    root.desk.dragged = root;
                    stage.grabToImage(r => {
                        if (root.desk.dragged === root) {
                            root.desk.ghostUrl = r.url;
                            root.faded = true;
                        }
                    });
                } else {
                    root.save(root.holdPos, root.liveScale);
                    root.faded = false;
                    root.raise();
                    root.desk.dragged = null;
                }
            }
            onCentroidChanged: {
                if (!active)
                    return;
                // Scene coordinates: the window grows from its fixed corner
                const d = centroid.scenePosition;
                const p = centroid.scenePressPosition;
                const w0 = root.natW * startScale, h0 = root.natH * startScale;
                const k = Math.max((w0 + d.x - p.x) / w0, (h0 + d.y - p.y) / h0);
                const a = root.desk.area;
                const fit = Math.min((a.x + a.width - root.holdPos.x) / root.natW, (a.y + a.height - root.holdPos.y) / root.natH);
                root.liveScale = Math.round(Math.max(W.minScale, Math.min(W.maxScale, fit, startScale * k)) * 100) / 100;
                root.desk.ghostSize = Qt.size(Math.ceil(root.natW * root.liveScale), Math.ceil(root.natH * root.liveScale));
                root.desk.ghostRadius = root.card ? root.cardRadius * root.liveScale : 0;
            }
        }
    }
}
