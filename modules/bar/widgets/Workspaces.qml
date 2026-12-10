import QtQuick
import Quickshell.Hyprland
import qs.theme
import qs.components

// Workspaces with a liquid indicator: on switch the pill stretches towards
// the target and its trailing edge catches up.
Rectangle {
    id: root

    readonly property var spaces: Hyprland.workspaces.values.filter(w => w.id > 0)
    readonly property var specials: Hyprland.workspaces.values.filter(w => w.id < 0 && w.name.startsWith("special:") && w.toplevels && w.toplevels.values.length > 0)
    readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1
    readonly property int activeIndex: Math.max(0, spaces.findIndex(w => w.id === activeId))

    readonly property int cellW: 32
    readonly property int cellH: Theme.barHeight
    readonly property int gap: 3
    readonly property real step: cellW + gap

    // Material Design Icons codepoints (nf-md-*), one animal per workspace
    readonly property var animals: [0xF0EC0 // 1  penguin
        , 0xF011B // 2  cat
        , 0xF0A43 // 3  dog
        , 0xF023A // 4  fish
        , 0xF0907 // 5  rabbit
        , 0xF03D2 // 6  owl
        , 0xF15C6 // 7  bird
        , 0xF0CD7 // 8  turtle
        , 0xF01E5 // 9  duck
        , 0xF03E9  // 10 paw
    ]

    // With the Lua config, Hyprland dispatchers are hl.dsp.* calls
    function dispatchWorkspace(target: string) {
        Hyprland.dispatch(Hyprland.usingLua ? 'hl.dsp.focus({ workspace = "' + target + '" })' : "workspace " + target);
    }
    function toggleSpecial(name: string) {
        Hyprland.dispatch(Hyprland.usingLua ? 'hl.dsp.workspace.toggle_special("' + name + '")' : "togglespecialworkspace " + name);
    }

    function iconFor(id: int): string {
        return String.fromCodePoint(animals[(id - 1) % animals.length]);
    }

    implicitWidth: row.implicitWidth + gap * 2 + (specials.length > 0 ? scratch.width + gap : 0)
    implicitHeight: Theme.barHeight
    radius: height / 2
    color: Theme.surface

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
                    font.family: Theme.iconFontFamily
                    font.pixelSize: wsItem.active ? 21 : 18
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
                    onClicked: wsItem.modelData.activate()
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
                font.bold: true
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
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.dispatchWorkspace(event.angleDelta.y > 0 ? "e-1" : "e+1")
    }
}
