import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.state
import qs.services
import qs.components

PanelWindow {
    id: popup

    // Opens on the monitor in use (see PopupState.panelScreen)
    ScreenLatch {
        window: popup
    }

    readonly property bool open: PopupState.notificationsOpen
    readonly property real panelW: 400
    readonly property real earR: 24

    property real reveal: open ? 1 : 0
    visible: open || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: popup.open ? Theme.animPanel : Theme.animSlow
            easing.type: Easing.BezierSpline
            easing.bezierCurve: popup.open ? Theme.curveEmphasized : Theme.curveEmphasizedAccel
        }
    }

    WlrLayershell.namespace: "qs-notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors {
        right: true
        top: true
        bottom: true
    }

    margins {
        top: Theme.barHeight
        bottom: Theme.bottomHeight
        right: Theme.shellWidth
    }

    implicitWidth: panelW + earR
    color: "transparent"

    mask: Region {
        x: Math.max(0, container.x)
        y: 0
        width: Math.max(0, popup.width - Math.max(0, container.x))
        height: popup.height
    }

    onOpenChanged: {
        if (!open)
            PopupState.notificationsPinned = false;
    }

    Item {
        id: container
        width: popup.panelW
        height: parent.height
        x: popup.earR + (popup.panelW + popup.earR) * (1 - popup.reveal)

        Ear {
            anchors.right: parent.left
            anchors.top: parent.top
            radius: popup.earR
            holeCorner: "bottomLeft"
            frost: cardGlass.visible ? cardGlass.frost : null
        }

        Ear {
            anchors.right: parent.left
            anchors.bottom: parent.bottom
            radius: popup.earR
            holeCorner: "topLeft"
            frost: cardGlass.visible ? cardGlass.frost : null
        }

        Rectangle {
            id: panel
            anchors.fill: parent
            color: cardGlass.visible ? "transparent" : Theme.panel

            PanelGlass {
                id: cardGlass
                edges: ["top", "right"]
                screenSize: popup.screen ? Qt.size(popup.screen.width, popup.screen.height) : Qt.size(0, 0)
                // The window hangs from the right edge of the frame, under the bar
                area: Qt.rect(screenSize.width - Theme.shellWidth - popup.width + container.x, Theme.barHeight + container.y, container.width, container.height)
            }

            HoverHandler {
                onHoveredChanged: PopupState.notificationsHover = hovered
            }

            DebugFrame {
                label: "notifications"
            }

            FocusScope {
                id: focusScope
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: PopupState.notificationsPinned = false

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Theme.padding + 2
                    spacing: Theme.spacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            RowLayout {
                                spacing: 8

                                Text {
                                    text: I18n.tr("notifications.title")
                                    color: Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeLarge + 8
                                    font.weight: Theme.fontWeightBold
                                }

                                Rectangle {
                                    visible: Notifications.count > 0
                                    Layout.alignment: Qt.AlignVCenter
                                    implicitWidth: Math.max(24, countText.implicitWidth + 14)
                                    implicitHeight: 22
                                    radius: 11
                                    color: Theme.accent

                                    Text {
                                        id: countText
                                        anchors.centerIn: parent
                                        text: Notifications.count
                                        color: Theme.base
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeSmall - 1
                                        font.weight: Theme.fontWeightBold
                                    }
                                }
                            }

                            Text {
                                text: I18n.tr(Notifications.dnd ? "notifications.dndOn" : "notifications.hint")
                                color: Notifications.dnd ? Theme.warning : Theme.subtext
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                            }
                        }

                        IconButton {
                            size: 36
                            iconSize: Theme.fontSizeLarge + 2
                            icon: Notifications.dnd ? "\uf1f6" : "\uf0f3"
                            active: Notifications.dnd
                            onClicked: Notifications.toggleDnd()
                        }

                        IconButton {
                            size: 36
                            iconSize: Theme.fontSizeLarge + 2
                            icon: "\uf1f8"
                            enabledBtn: Notifications.count > 0
                            onClicked: Notifications.clearAll()
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Theme.overlay
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 10
                            visible: Notifications.count === 0
                            opacity: visible ? 1 : 0

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "\uf1f6"
                                color: Theme.subtext
                                opacity: 0.35
                                font.family: Theme.fontFamily
                                font.pixelSize: 54
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: I18n.tr("notifications.allRead")
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeLarge + 4
                                font.weight: Theme.fontWeightBold
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: I18n.tr("notifications.empty")
                                color: Theme.subtext
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeNormal
                            }
                        }

                        Flickable {
                            id: flick
                            anchors.fill: parent
                            contentWidth: width
                            contentHeight: listCol.implicitHeight
                            boundsBehavior: Flickable.StopAtBounds
                            clip: true
                            visible: Notifications.count > 0

                            ColumnLayout {
                                id: listCol
                                width: flick.width - 8
                                spacing: 14

                                Repeater {
                                    model: Notifications.groups

                                    delegate: ColumnLayout {
                                        id: groupItem
                                        required property var modelData
                                        readonly property bool isCollapsed: Notifications.collapsed[modelData.app] === true

                                        Layout.fillWidth: true
                                        spacing: 6

                                        Rectangle {
                                            Layout.fillWidth: true
                                            implicitHeight: 28
                                            radius: 8
                                            color: groupHover.containsMouse ? Theme.surface : "transparent"

                                            MouseArea {
                                                id: groupHover
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: Notifications.toggleGroup(groupItem.modelData.app)
                                            }

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 6
                                                anchors.rightMargin: 4
                                                spacing: 8

                                                Text {
                                                    text: groupItem.isCollapsed ? "\uf054" : "\uf078"
                                                    color: Theme.subtext
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.fontSizeNormal
                                                }

                                                Text {
                                                    text: groupItem.modelData.app
                                                    color: Theme.text
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.fontSizeNormal
                                                    font.weight: Theme.fontWeightBold
                                                }

                                                Rectangle {
                                                    implicitWidth: Math.max(20, gCount.implicitWidth + 10)
                                                    implicitHeight: 18
                                                    radius: 9
                                                    color: Theme.overlay

                                                    Text {
                                                        id: gCount
                                                        anchors.centerIn: parent
                                                        text: groupItem.modelData.items.length
                                                        color: Theme.text
                                                        font.family: Theme.fontFamily
                                                        font.pixelSize: Theme.fontSizeNormal
                                                        font.weight: Theme.fontWeightBold
                                                    }
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    visible: groupItem.isCollapsed
                                                    text: groupItem.modelData.items[0] ? groupItem.modelData.items[0].summary : ""
                                                    color: Theme.subtext
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.fontSizeNormal
                                                    elide: Text.ElideRight
                                                }

                                                Item {
                                                    Layout.fillWidth: true
                                                    visible: !groupItem.isCollapsed
                                                }

                                                Rectangle {
                                                    implicitWidth: 22
                                                    implicitHeight: 22
                                                    radius: 11
                                                    color: clearGroupArea.containsMouse ? Theme.overlay : "transparent"

                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "\uf00d"
                                                        color: Theme.subtext
                                                        font.family: Theme.fontFamily
                                                        font.pixelSize: Theme.fontSizeNormal
                                                    }

                                                    MouseArea {
                                                        id: clearGroupArea
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: Notifications.clearGroup(groupItem.modelData.items)
                                                    }
                                                }
                                            }
                                        }

                                        Repeater {
                                            model: groupItem.isCollapsed ? [] : groupItem.modelData.items

                                            delegate: NotificationCard {
                                                required property var modelData
                                                Layout.fillWidth: true
                                                notif: modelData
                                            }
                                        }
                                    }
                                }

                                Item {
                                    implicitHeight: 4
                                }
                            }
                        }

                        Rectangle {
                            visible: flick.contentHeight > flick.height
                            x: parent.width - 4
                            width: 3
                            radius: 1.5
                            color: Theme.overlay
                            height: Math.max(28, flick.height * flick.height / flick.contentHeight)
                            y: flick.contentHeight > flick.height ? (flick.height - height) * flick.contentY / (flick.contentHeight - flick.height) : 0
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: PopupState
        function onNotificationsOpenChanged() {
            Notifications.centerOpen = PopupState.notificationsOpen;
            if (PopupState.notificationsOpen)
                focusScope.forceActiveFocus();
        }
    }

    // The rightSide target is kept for older binds
    IpcHandler {
        target: "rightSide"
        function toggle(): void {
            PopupState.notificationsPinned = !PopupState.notificationsPinned;
        }
    }

    IpcHandler {
        target: "notifications"
        function toggle(): void {
            PopupState.notificationsPinned = !PopupState.notificationsPinned;
        }
        function toggleDnd(): void {
            Notifications.toggleDnd();
        }
        function clear(): void {
            Notifications.clearAll();
        }
    }
}
