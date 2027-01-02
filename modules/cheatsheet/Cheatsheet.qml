import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.state
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

// Hyprland keybind cheatsheet, grouped by modifiers, with search.
//   qs ipc call binds toggle
PanelWindow {
    id: win

    // Opens on the monitor in use (see PopupState.panelScreen)
    ScreenLatch {
        window: win
    }

    property bool open: false
    property string query: ""

    readonly property var filtered: {
        const q = query.trim().toLowerCase();
        if (q === "")
            return Keybinds.groups;
        return Keybinds.groups.map(g => ({
                    name: g.name,
                    items: g.items.filter(b => (b.action + " " + b.detail + " " + b.key + " " + b.mods.join(" ")).toLowerCase().indexOf(q) >= 0)
                })).filter(g => g.items.length > 0);
    }

    function prettyMod(m) {
        return ({
                SUPER: "Super",
                SHIFT: "Shift",
                CTRL: "Ctrl",
                CONTROL: "Ctrl",
                ALT: "Alt"
            })[m] || m;
    }

    function prettyKey(k) {
        return ({
                RETURN: "Enter",
                period: ".",
                COMMA: ",",
                EQUAL: "=",
                left: "←",
                right: "→",
                up: "↑",
                down: "↓",
                TAB: "Tab",
                AudioRaiseVolume: "Vol+",
                AudioLowerVolume: "Vol−",
                AudioMute: "Mute",
                AudioMicMute: "Mic",
                MonBrightnessUp: "Bri+",
                MonBrightnessDown: "Bri−",
                AudioNext: "⏭",
                AudioPrev: "⏮",
                AudioPlay: "⏯",
                AudioPause: "⏯"
            })[k] || (k.length === 1 ? k.toUpperCase() : k);
    }

    property real reveal: open ? 1 : 0
    visible: open || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: win.open ? Theme.animPanel : Theme.animNormal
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
    WlrLayershell.namespace: "qs-cheatsheet"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: {
        if (open) {
            query = "";
            search.text = "";
            search.forceActiveFocus();
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.base, 0.55)
        opacity: win.reveal

        MouseArea {
            anchors.fill: parent
            onClicked: win.open = false
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(parent.width - 80, 1180)
        height: Math.min(parent.height - 80, 720)
        radius: Theme.radius / 2
        color: Theme.panel
        border.width: 1
        border.color: Theme.outline
        opacity: win.reveal
        scale: 0.95 + 0.05 * win.reveal

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                StyledText {
                    text: "󰌌"
                    color: Theme.accent
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 28
                }

                ColumnLayout {
                    spacing: 0
                    StyledText {
                        text: I18n.tr("binds.title")
                        font.pixelSize: Theme.fontSizeLarge + 4
                        font.weight: Theme.fontWeightBold
                    }
                    StyledText {
                        text: I18n.tr("binds.subtitle", {
                            n: Keybinds.binds.length
                        })
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Rectangle {
                    Layout.preferredWidth: 300
                    Layout.preferredHeight: 38
                    radius: 19
                    color: Theme.surface
                    border.width: 1
                    border.color: search.activeFocus ? Theme.accent : Theme.outline

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 8

                        StyledText {
                            text: "󰍉"
                            color: Theme.subtext
                            font.family: Theme.iconFontFamily
                            font.pixelSize: 16
                        }

                        TextInput {
                            id: search
                            Layout.fillWidth: true
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall - 1
                            clip: true
                            onTextChanged: win.query = text
                            Keys.onEscapePressed: {
                                if (text !== "")
                                    text = "";
                                else
                                    win.open = false;
                            }

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: search.text === ""
                                text: I18n.tr("binds.search")
                                color: Theme.subtext
                                font.pixelSize: Theme.fontSizeSmall - 1
                            }
                        }
                    }
                }
            }

            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentHeight: flow.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                Flow {
                    id: flow
                    width: parent.width
                    spacing: 12

                    readonly property int columns: Math.max(1, Math.floor((width + spacing) / (360 + spacing)))
                    readonly property real colW: (width - spacing * (columns - 1)) / columns

                    Repeater {
                        model: win.filtered

                        delegate: Card {
                            id: group
                            required property var modelData
                            width: flow.colW
                            implicitHeight: groupCol.implicitHeight + 24

                            ColumnLayout {
                                id: groupCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 12
                                spacing: 6

                                StyledText {
                                    text: group.modelData.name.split(" + ").map(m => win.prettyMod(m)).join(" + ")
                                    color: Theme.accent
                                    font.pixelSize: Theme.fontSizeSmall - 1
                                    font.weight: Theme.fontWeightBold
                                    Layout.bottomMargin: 2
                                }

                                Repeater {
                                    model: group.modelData.items

                                    delegate: RowLayout {
                                        id: bindRow
                                        required property var modelData
                                        Layout.fillWidth: true
                                        spacing: 4

                                        Repeater {
                                            model: bindRow.modelData.mods
                                            delegate: Keycap {
                                                required property string modelData
                                                text: win.prettyMod(modelData)
                                                accent: modelData === "SUPER"
                                            }
                                        }

                                        Keycap {
                                            text: win.prettyKey(bindRow.modelData.key)
                                        }

                                        StyledText {
                                            Layout.fillWidth: true
                                            Layout.leftMargin: 6
                                            text: bindRow.modelData.action
                                            font.pixelSize: Theme.fontSizeSmall - 2
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                visible: win.filtered.length === 0
                text: I18n.tr(Keybinds.binds.length === 0 ? "binds.readFailed" : "common.nothingFound")
                color: Theme.subtext
            }
        }
    }

    IpcHandler {
        target: "binds"

        function toggle(): void {
            win.open = !win.open;
        }
        function reload(): void {
            Keybinds.reload();
        }
    }
}
