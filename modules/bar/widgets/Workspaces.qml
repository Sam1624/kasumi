import QtQuick
import Quickshell.Hyprland
import qs.theme
import qs.config
import qs.components
import "../wsicons.js" as WsIcons

// Workspaces with a liquid indicator: on switch the pill stretches towards
// the target and its trailing edge catches up.
Rectangle {
    id: root

    // Existing workspaces, plus 1..workspaceMinCount kept even while empty
    // (placeholders: Hyprland lists only workspaces that exist)
    readonly property var spaces: {
        const out = Hyprland.workspaces.values.filter(w => w.id > 0);
        for (let id = 1; id <= Config.workspaceMinCount; id++)
            if (!out.some(w => w.id === id))
                out.push({
                    id: id,
                    placeholder: true
                });
        return out.sort((a, b) => a.id - b.id);
    }
    readonly property var specials: Hyprland.workspaces.values.filter(w => w.id < 0 && w.name.startsWith("special:") && w.toplevels && w.toplevels.values.length > 0)
    readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1
    readonly property int activeIndex: Math.max(0, spaces.findIndex(w => w.id === activeId))

    // Roman numerals run up to four letters (VIII)
    readonly property int cellW: (Theme.barCompact ? 26 : 32) + (pack === "roman" ? 8 : 0)
    readonly property int cellH: Theme.barHeight
    readonly property int gap: 3
    readonly property real step: cellW + gap

    // Icon pack from the settings (wsicons.js), in the order saved for it
    readonly property string pack: WsIcons.packs.indexOf(Config.workspaceIcons) >= 0 ? Config.workspaceIcons : "animals"
    readonly property bool glyphPack: WsIcons.isGlyph(pack)
    readonly property var order: Config.workspaceIconOrder[pack] || null

    // With the Lua config, Hyprland dispatchers are hl.dsp.* calls
    function dispatchWorkspace(target: string) {
        Hyprland.dispatch(Hyprland.usingLua ? 'hl.dsp.focus({ workspace = "' + target + '" })' : "workspace " + target);
    }
    function toggleSpecial(name: string) {
        Hyprland.dispatch(Hyprland.usingLua ? 'hl.dsp.workspace.toggle_special("' + name + '")' : "togglespecialworkspace " + name);
    }

    function iconFor(id: int): string {
        return WsIcons.label(pack, id, order);
    }

    implicitWidth: row.implicitWidth + gap * 2 + (specials.length > 0 ? scratch.width + gap : 0)
    implicitHeight: Theme.barHeight
    radius: height / 2
    color: Theme.pillFill
    border.width: 1
    border.color: Theme.pillBorder

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        id: indicator

        // Edges animate independently and are started by hand in moveTo():
        // each has its own target, durations are chosen before starting
        property real leftEdge: root.gap
        property real rightEdge: root.gap + root.cellW

        x: leftEdge
        width: rightEdge - leftEdge
        height: root.cellH
        radius: height / 2
        color: Theme.accent

        NumberAnimation {
            id: leftAnim
            target: indicator
            property: "leftEdge"
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            id: rightAnim
            target: indicator
            property: "rightEdge"
            easing.type: Easing.OutCubic
        }
    }

    readonly property int fastEdgeMs: 200   // leading edge
    readonly property int slowEdgeMs: 380   // trailing edge catches up, which gives the stretch
    property int _prevIndex: -1

    function moveTo(index: int, animate: bool) {
        const left = gap + index * step;
        const right = left + cellW;
        leftAnim.stop();
        rightAnim.stop();
        if (!animate) {
            indicator.leftEdge = left;
            indicator.rightEdge = right;
            return;
        }
        const movingRight = index > _prevIndex;
        leftAnim.to = left;
        leftAnim.duration = movingRight ? slowEdgeMs : fastEdgeMs;
        rightAnim.to = right;
        rightAnim.duration = movingRight ? fastEdgeMs : slowEdgeMs;
        leftAnim.start();
        rightAnim.start();
    }

    onActiveIndexChanged: {
        moveTo(activeIndex, _prevIndex >= 0);
        _prevIndex = activeIndex;
    }
    Component.onCompleted: {
        moveTo(activeIndex, false);
        _prevIndex = activeIndex;
    }

    Row {
        id: row
        x: root.gap
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.gap

        Repeater {
            model: root.spaces

            delegate: Item {
                id: wsItem
                required property var modelData
                required property int index

                readonly property bool active: modelData.id === root.activeId
                readonly property bool hovered: mouseArea.containsMouse

                width: root.cellW
                height: root.cellH

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: Theme.text
                    opacity: wsItem.hovered && !wsItem.active ? 0.08 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: root.iconFor(wsItem.modelData.id)
                    color: wsItem.active ? Theme.base : (wsItem.hovered ? Theme.text : Theme.subtext)
                    opacity: wsItem.modelData.placeholder && !wsItem.active && !wsItem.hovered ? 0.45 : 1
                    font.family: root.glyphPack ? Theme.iconFontFamily : root.pack === "japanese" ? WsIcons.cjkFamily : Theme.fontFamily
                    font.weight: root.glyphPack ? Font.Normal : root.pack === "japanese" ? Font.Black : Theme.fontWeightBold
                    font.pixelSize: root.glyphPack ? (root.pack === "dots" ? (wsItem.active ? 14 : 10) : (wsItem.active ? 21 : 18)) : root.pack === "roman" ? (wsItem.active ? 14 : 12) : root.pack === "japanese" ? (wsItem.active ? 17 : 15) : (wsItem.active ? 16 : 14)
                    scale: mouseArea.pressed ? 0.85 : 1.0

                    Behavior on font.pixelSize {
                        NumberAnimation {
                            duration: Theme.animSlow
                            easing.type: Easing.OutBack
                        }
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.animNormal
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: wsItem.modelData.placeholder ? root.dispatchWorkspace(String(wsItem.modelData.id)) : wsItem.modelData.activate()
                }
            }
        }
    }

    Rectangle {
        id: scratch
        readonly property var ws: root.specials.length > 0 ? root.specials[0] : null
        readonly property int count: ws ? ws.toplevels.values.length : 0

        x: row.x + row.implicitWidth + root.gap
        anchors.verticalCenter: parent.verticalCenter
        width: root.cellW + 6
        height: root.cellH
        radius: height / 2
        visible: root.specials.length > 0
        color: scratchArea.containsMouse ? Qt.alpha(Theme.accentAlt, 0.25) : Qt.alpha(Theme.accentAlt, 0.12)

        Behavior on color {
            ColorAnimation {
                duration: Theme.animFast
            }
        }

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -3
            text: "󰘸"
            color: Theme.accentAlt
            font.family: Theme.iconFontFamily
            font.pixelSize: 17
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 3
            anchors.top: parent.top
            anchors.topMargin: 2
            width: 12
            height: 12
            radius: 6
            color: Theme.accentAlt

            Text {
                anchors.centerIn: parent
                text: scratch.count
                color: Theme.base
                font.family: Theme.fontFamily
                font.pixelSize: 8
                font.weight: Theme.fontWeightBold
            }
        }

        MouseArea {
            id: scratchArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleSpecial(scratch.ws.name.substring(8))
        }
    }

    WheelHandler {
        enabled: Config.workspaceScroll
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        // A touchpad sends many small deltas per swipe: step once per notch
        property real acc: 0
        onWheel: event => {
            acc += event.angleDelta.y || -event.angleDelta.x;
            if (Math.abs(acc) < 120)
                return;
            const back = acc > 0;
            acc = 0;
            // Through the workspaces the bar shows, empty kept ones included,
            // wrapping at the ends
            const ids = root.spaces.map(w => w.id);
            const i = ids.indexOf(root.activeId);
            if (i < 0) {
                root.dispatchWorkspace(back ? "e-1" : "e+1");
                return;
            }
            const j = (i + (back ? -1 : 1) + ids.length) % ids.length;
            root.dispatchWorkspace(String(ids[j]));
        }
    }
}
