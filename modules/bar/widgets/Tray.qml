import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import qs.theme
import qs.config
import qs.services

Rectangle {
    id: root

    property var activeMenu: null
    property var menuStack: []
    property var activeItem: null

    // Apps the tray shows: all but those hidden in the settings
    readonly property int shownCount: SystemTray.items.values.filter(i => Config.trayHidden.indexOf(i.id) < 0 && !(Demo.active && Demo.hidesTrayItem(i))).length

    visible: Config.trayShown && shownCount > 0
    width: system_tray.implicitWidth + (Theme.barPad * 2)
    height: Theme.barHeight
    color: Theme.pillFill
    border.width: 1
    border.color: Theme.pillBorder
    radius: Theme.radius

    function closeMenu() {
        menuPopup.visible = false;
        menuStack = [];
    }

    Row {
        id: system_tray
        anchors.centerIn: parent
        spacing: Theme.barGap

        Repeater {
            model: SystemTray.items

            delegate: MouseArea {
                id: itemMouseArea
                required property var modelData

                readonly property bool hidden: Config.trayHidden.indexOf(modelData.id) >= 0 || (Demo.active && Demo.hidesTrayItem(modelData))
                // In one colour like the rest of the bar; the app's own
                // colours come back under the pointer
                readonly property bool tinted: Config.trayStyle !== "color" && !containsMouse

                visible: !hidden
                width: 16
                height: 16
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                Item {
                    anchors.fill: parent
                    scale: itemMouseArea.pressed ? 0.85 : (itemMouseArea.containsMouse ? 1.15 : 1.0)

                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animFast
                            easing.type: Easing.OutBack
                        }
                    }

                    Image {
                        id: trayIcon
                        anchors.fill: parent
                        visible: false
                        source: itemMouseArea.modelData.icon
                        sourceSize.width: 48
                        sourceSize.height: 48
                        smooth: true
                        mipmap: true
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: trayIcon
                        colorization: itemMouseArea.tinted ? 1 : 0
                        colorizationColor: Config.trayStyle === "accent" ? Theme.accent : Theme.text
                        // Lifts the dark parts of colour icons, so the tinted
                        // shape reads as a whole
                        brightness: itemMouseArea.tinted ? 0.25 : 0

                        Behavior on colorization {
                            NumberAnimation {
                                duration: Theme.animFast
                            }
                        }
                        Behavior on brightness {
                            NumberAnimation {
                                duration: Theme.animFast
                            }
                        }
                    }
                }

                onWheel: wheel => itemMouseArea.modelData.scroll(wheel.angleDelta.y, false)

                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        root.closeMenu();
                        modelData.activate();
                    } else if (mouse.button === Qt.RightButton) {
                        if (modelData.hasMenu && modelData.menu) {
                            root.menuStack = [];
                            root.activeMenu = modelData.menu;
                            root.activeItem = itemMouseArea;
                            menuPopup.visible = true;
                        } else {
                            root.closeMenu();
                            // No DBus menu: ask the application to show its own
                            itemMouseArea.modelData.secondaryActivate();
                        }
                    } else if (mouse.button === Qt.MiddleButton) {
                        root.closeMenu();
                        modelData.secondaryActivate();
                    }
                }
            }
        }
    }

    QsMenuOpener {
        id: menuOpener
        menu: root.activeMenu
    }

    PopupWindow {
        id: menuPopup
        visible: false
        color: "transparent"
        // An xdg_popup grab: the compositor dismisses the menu on any click outside it
        grabFocus: true

        onVisibleChanged: if (!visible)
            root.menuStack = []

        anchor.item: root.activeItem
        anchor.edges: Edges.Bottom | Edges.Left
        anchor.gravity: Edges.Bottom | Edges.Right
        anchor.margins.top: 6

        implicitWidth: mainFrame.implicitWidth
        implicitHeight: mainFrame.implicitHeight

        Rectangle {
            id: mainFrame
            anchors.fill: parent
            color: Theme.base
            radius: Theme.radius / 2
            border.color: Theme.surface
            border.width: 1

            implicitWidth: Math.max(180, menuColumn.implicitWidth + (Theme.padding * 2))
            implicitHeight: menuColumn.implicitHeight + (Theme.padding * 2)

            focus: true
            Keys.onEscapePressed: root.closeMenu()

            ColumnLayout {
                id: menuColumn
                anchors.fill: parent
                anchors.margins: Theme.padding
                spacing: 4

                Rectangle {
                    visible: root.menuStack.length > 0
                    Layout.fillWidth: true
                    implicitHeight: visible ? 28 : 0
                    radius: Theme.radius / 4
                    color: backArea.containsMouse ? Theme.surface : "transparent"

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        text: "←  " + I18n.tr("common.back")
                        color: Theme.subtext
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    MouseArea {
                        id: backArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            const s = root.menuStack.slice();
                            root.activeMenu = s.pop();
                            root.menuStack = s;
                        }
                    }
                }

                Repeater {
                    model: menuOpener.children

                    delegate: Item {
                        id: itemWrapper
                        required property var modelData

                        Layout.fillWidth: true
                        implicitHeight: modelData.isSeparator ? 9 : 28

                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: 1
                            color: Theme.overlay
                            visible: itemWrapper.modelData.isSeparator
                        }

                        Rectangle {
                            anchors.fill: parent
                            visible: !itemWrapper.modelData.isSeparator
                            color: (itemArea.containsMouse && itemWrapper.modelData.enabled) ? Theme.surface : "transparent"
                            radius: Theme.radius / 4

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8

                                Text {
                                    visible: itemWrapper.modelData.buttonType !== QsMenuButtonType.None
                                    text: itemWrapper.modelData.checkState === Qt.Checked ? "" : ""
                                    color: Theme.accent
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                }

                                Image {
                                    visible: itemWrapper.modelData.icon !== ""
                                    source: itemWrapper.modelData.icon
                                    Layout.preferredWidth: 16
                                    Layout.preferredHeight: 16
                                    sourceSize.width: 16
                                    sourceSize.height: 16
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: itemWrapper.modelData.text.replace(/_/g, "")
                                    color: itemWrapper.modelData.enabled ? Theme.text : Theme.subtext
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                    elide: Text.ElideRight
                                    verticalAlignment: Text.AlignVCenter
                                }

                                Text {
                                    visible: itemWrapper.modelData.hasChildren
                                    text: ""
                                    color: Theme.subtext
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                }
                            }

                            MouseArea {
                                id: itemArea
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: itemWrapper.modelData.enabled
                                onClicked: {
                                    if (itemWrapper.modelData.hasChildren) {
                                        root.menuStack = root.menuStack.concat([root.activeMenu]);
                                        root.activeMenu = itemWrapper.modelData;
                                    } else {
                                        itemWrapper.modelData.triggered();
                                        root.closeMenu();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
