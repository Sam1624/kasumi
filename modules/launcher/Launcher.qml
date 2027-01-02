import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.state
import qs.services
import qs.components

// App launcher that rises from the bottom edge of the frame.
//   qs ipc call launcher toggle | links | windows | close
PanelWindow {
    id: win

    // Opens on the monitor in use (see PopupState.panelScreen)
    ScreenLatch {
        window: win
    }

    readonly property bool open: LauncherState.open
    property string query: ""
    readonly property var results: Launcher.results(query, LauncherState.mode)
    // Rows that exist when the launcher opens slide in one after another
    property bool entering: false

    readonly property real cardW: Math.min(width - 2 * (Theme.shellWidth + Theme.radius) - 40, 860)
    readonly property real cardH: Math.min(height - Theme.barHeight - Theme.bottomHeight - 70, 470)
    readonly property int pad: 16

    readonly property var modeInfo: ({
            apps: {
                icon: "󰀻",
                label: I18n.tr("launcher.mode.apps")
            },
            windows: {
                icon: "󰖯",
                label: I18n.tr("launcher.mode.windows")
            },
            links: {
                icon: "󰌷",
                label: I18n.tr("launcher.mode.links")
            }
        })

    property real reveal: open ? 1 : 0
    visible: open || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: win.open ? Theme.animPanel : Theme.animSlow
            easing.type: Easing.BezierSpline
            easing.bezierCurve: win.open ? Theme.curveEmphasized : Theme.curveEmphasizedAccel
        }
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function move(step) {
        if (results.length === 0)
            return;
        list.currentIndex = Math.max(0, Math.min(results.length - 1, list.currentIndex + step));
    }

    function activate(i, alt) {
        const item = results[i];
        if (!item)
            return;
        if (Launcher.activate(item, alt))
            LauncherState.open = false;
    }

    onOpenChanged: {
        if (open) {
            input.text = "";
            query = "";
            list.currentIndex = 0;
            entering = true;
            enterTimer.restart();
            input.forceActiveFocus();
            Wallpaper.refresh();
        }
    }
    onQueryChanged: list.currentIndex = 0

    Connections {
        target: LauncherState
        function onModeChanged() {
            list.currentIndex = 0;
        }
    }

    Timer {
        id: enterTimer
        interval: 500
        onTriggered: win.entering = false
    }

    // A click anywhere else closes it
    MouseArea {
        anchors.fill: parent
        onClicked: LauncherState.open = false
    }

    // Dims what is inside the screen frame only: the card rises out of the
    // frame, so the frame keeps the same glass as the card
    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Theme.barHeight
        anchors.bottomMargin: Theme.bottomHeight
        anchors.leftMargin: Theme.shellWidth
        anchors.rightMargin: Theme.shellWidth
        radius: Theme.frameRadius
        color: Qt.alpha(Theme.base, 0.3)
        opacity: win.reveal
    }

    Item {
        id: viewport
        anchors.fill: parent
        // One pixel over the frame: at fractional scales its edge falls inside a pixel and shows a seam
        anchors.bottomMargin: Theme.bottomHeight - 1
        clip: true

        Item {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            width: win.cardW
            height: win.cardH
            y: viewport.height - height * win.reveal

            MouseArea {
                anchors.fill: parent
            }

            Ear {
                anchors.bottom: parent.bottom
                anchors.right: parent.left
                holeCorner: "topLeft"
                frost: cardGlass.visible ? cardGlass.frost : null
            }

            Ear {
                anchors.bottom: parent.bottom
                anchors.left: parent.right
                holeCorner: "topRight"
                frost: cardGlass.visible ? cardGlass.frost : null
            }

            Rectangle {
                anchors.fill: parent
                color: cardGlass.visible ? "transparent" : Theme.panel
                topLeftRadius: Theme.radius
                topRightRadius: Theme.radius

                PanelGlass {
                    id: cardGlass
                    edges: ["bottom"]
                    topLeftRadius: Theme.radius
                    topRightRadius: Theme.radius
                    screenSize: win.screen ? Qt.size(win.screen.width, win.screen.height) : Qt.size(0, 0)
                    // The window covers the whole screen
                    area: Qt.rect(card.x, card.y, card.width, card.height)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: win.pad
                    anchors.bottomMargin: win.pad - 4
                    spacing: win.pad
                    opacity: win.visible ? 1 : 0
                    scale: win.visible ? 1 : 0.97
                    transformOrigin: Item.Bottom

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.animPanel
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animPanel
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.curveEmphasized
                        }
                    }

                    // ── Wallpaper with the tabs ──
                    ClippingRectangle {
                        Layout.preferredWidth: Math.round(win.cardW * 0.27)
                        Layout.fillHeight: true
                        radius: Theme.radius - win.pad
                        color: Theme.surface

                        // Shown until (or instead of) the wallpaper
                        Rectangle {
                            anchors.fill: parent
                            gradient: Gradient {
                                GradientStop {
                                    position: 0
                                    color: Qt.alpha(Theme.accent, 0.55)
                                }
                                GradientStop {
                                    position: 1
                                    color: Qt.alpha(Theme.accentAlt, 0.35)
                                }
                            }
                        }

                        Image {
                            id: wall
                            anchors.fill: parent
                            source: Wallpaper.url
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            sourceSize.height: 720
                            opacity: status === Image.Ready ? 1 : 0
                            scale: win.open ? 1 : 1.08

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: Theme.animSlow
                                }
                            }
                            Behavior on scale {
                                NumberAnimation {
                                    duration: 900
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: parent.height * 0.55
                            gradient: Gradient {
                                GradientStop {
                                    position: 0
                                    color: "transparent"
                                }
                                GradientStop {
                                    position: 1
                                    color: Qt.alpha(Theme.base, 0.85)
                                }
                            }
                        }

                        ColumnLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 12
                            spacing: 6

                            Repeater {
                                model: LauncherState.modes

                                delegate: Rectangle {
                                    id: tab
                                    required property string modelData
                                    required property int index
                                    readonly property bool active: LauncherState.mode === modelData

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 36
                                    radius: height / 2
                                    color: active ? Theme.accent : Qt.alpha(Theme.base, tabArea.containsMouse ? 0.8 : 0.6)

                                    opacity: 0
                                    transform: Translate {
                                        id: tabShift
                                        x: -16
                                    }
                                    states: State {
                                        name: "shown"
                                        when: win.open
                                        PropertyChanges {
                                            tab.opacity: 1
                                            tabShift.x: 0
                                        }
                                    }
                                    transitions: Transition {
                                        to: "shown"
                                        SequentialAnimation {
                                            PauseAnimation {
                                                duration: 120 + tab.index * 50
                                            }
                                            ParallelAnimation {
                                                NumberAnimation {
                                                    target: tab
                                                    property: "opacity"
                                                    duration: Theme.animNormal
                                                }
                                                NumberAnimation {
                                                    target: tabShift
                                                    property: "x"
                                                    duration: Theme.animSlow
                                                    easing.type: Easing.OutBack
                                                }
                                            }
                                        }
                                    }

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: Theme.animNormal
                                        }
                                    }

                                    Row {
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: 14
                                        spacing: 9

                                        StyledText {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: win.modeInfo[tab.modelData].icon
                                            color: tab.active ? Theme.base : Theme.text
                                            font.family: Theme.iconFontFamily
                                            font.pixelSize: 16
                                        }

                                        StyledText {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: win.modeInfo[tab.modelData].label
                                            color: tab.active ? Theme.base : Theme.text
                                            font.pixelSize: Theme.fontSizeSmall - 1
                                            font.weight: tab.active ? Theme.fontWeightBold : Theme.fontWeightMedium
                                        }
                                    }

                                    MouseArea {
                                        id: tabArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            LauncherState.mode = tab.modelData;
                                            input.forceActiveFocus();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ── Search and results ──
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 10

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: height / 2
                            color: Theme.surface
                            border.width: 1
                            border.color: input.activeFocus ? Qt.alpha(Theme.accent, 0.6) : Theme.outline

                            Behavior on border.color {
                                ColorAnimation {
                                    duration: Theme.animNormal
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 8
                                spacing: 10

                                StyledText {
                                    text: win.query.trim().startsWith(">") ? "󰆍" : (win.query.trim().startsWith("=") ? "󰃬" : "󰍉")
                                    color: win.query !== "" ? Theme.accent : Theme.subtext
                                    font.family: Theme.iconFontFamily
                                    font.pixelSize: 18

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: Theme.animNormal
                                        }
                                    }
                                }

                                TextInput {
                                    id: input
                                    Layout.fillWidth: true
                                    color: Theme.text
                                    selectionColor: Qt.alpha(Theme.accent, 0.4)
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeNormal + 1
                                    clip: true
                                    focus: true
                                    onTextChanged: win.query = text

                                    Keys.onPressed: event => {
                                        const ctrl = event.modifiers & Qt.ControlModifier;
                                        const shift = event.modifiers & Qt.ShiftModifier;
                                        if (event.key === Qt.Key_Down || (ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N)))
                                            win.move(1);
                                        else if (event.key === Qt.Key_Up || (ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P)))
                                            win.move(-1);
                                        else if (event.key === Qt.Key_PageDown)
                                            win.move(5);
                                        else if (event.key === Qt.Key_PageUp)
                                            win.move(-5);
                                        else if (event.key === Qt.Key_Tab)
                                            LauncherState.cycle(1);
                                        else if (event.key === Qt.Key_Backtab)
                                            LauncherState.cycle(-1);
                                        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                                            win.activate(list.currentIndex, shift);
                                        else if (event.key === Qt.Key_Escape) {
                                            if (text !== "")
                                                text = "";
                                            else
                                                LauncherState.open = false;
                                        } else
                                            return;
                                        event.accepted = true;
                                    }

                                    StyledText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: input.text === ""
                                        text: I18n.tr("launcher.placeholder." + LauncherState.mode)
                                        color: Theme.subtext
                                        font.pixelSize: Theme.fontSizeNormal
                                    }
                                }

                                LauncherOsd {
                                    id: osdPill
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                StyledText {
                                    Layout.rightMargin: 8
                                    visible: !osdPill.shown && win.results.length > 0
                                    text: win.results.length
                                    color: Theme.subtext
                                    font.pixelSize: Theme.fontSizeSmall - 3
                                }
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            ListView {
                                id: list
                                anchors.fill: parent
                                clip: true
                                model: win.results
                                spacing: 2
                                boundsBehavior: Flickable.StopAtBounds
                                highlightMoveDuration: 140
                                highlightMoveVelocity: -1
                                highlightResizeDuration: 0
                                highlightFollowsCurrentItem: true
                                keyNavigationEnabled: false
                                reuseItems: false

                                highlight: Rectangle {
                                    radius: Theme.tileRadius
                                    color: Theme.surface

                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.leftMargin: 3
                                        width: 3
                                        height: parent.height * 0.45
                                        radius: 2
                                        color: Theme.accent
                                    }
                                }

                                delegate: LauncherRow {
                                    width: ListView.view.width
                                    selected: ListView.isCurrentItem
                                    animateIn: win.entering
                                    onHovered: list.currentIndex = index
                                    onActivated: win.activate(index, false)
                                }
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                visible: win.results.length === 0
                                spacing: 8

                                StyledText {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: LauncherState.mode === "windows" ? "󰖯" : "󰍉"
                                    color: Theme.subtext
                                    font.family: Theme.iconFontFamily
                                    font.pixelSize: 34
                                    opacity: 0.6
                                }

                                StyledText {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: LauncherState.mode === "windows" && win.query === "" ? I18n.tr("launcher.noWindows") : I18n.tr("common.nothingFound")
                                    color: Theme.subtext
                                }
                            }
                        }

                        StyledText {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: I18n.tr("launcher.keys")
                            color: Qt.alpha(Theme.subtext, 0.8)
                            font.pixelSize: Theme.fontSizeSmall - 4
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            LauncherState.toggle("apps");
        }
        function links(): void {
            LauncherState.toggle("links");
        }
        function windows(): void {
            LauncherState.toggle("windows");
        }
        function open(mode: string): void {
            LauncherState.show(mode);
        }
        function close(): void {
            LauncherState.open = false;
        }
        // Open with a query, for scripts: qs ipc call launcher search "fire"
        function search(text: string): void {
            LauncherState.show("apps");
            input.text = text;
        }
        // The titles currently listed, one per line
        function titles(): string {
            return win.results.map(r => r.kind + "\t" + r.title).join("\n");
        }
    }
}
