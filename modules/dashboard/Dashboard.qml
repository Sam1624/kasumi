import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.config
import qs.state
import qs.components
import qs.services

PanelWindow {
    id: popup

    // Opens on the monitor in use (see PopupState.panelScreen)
    ScreenLatch {
        window: popup
    }

    readonly property bool open: PopupState.dashboardOpen
    readonly property real cardW: 700
    readonly property int gap: 10
    readonly property int pad: 16

    readonly property var tabs: [
        {
            icon: "\uDB82\uDE1D",
            label: I18n.tr("dashboard.tab.overview")
        },
        {
            icon: "\uDB81\uDF5A",
            label: I18n.tr("dashboard.tab.media")
        },
        {
            icon: "\uDB83\uDEE0",
            label: I18n.tr("dashboard.tab.system")
        },
        {
            icon: "\uDB81\uDF56",
            label: I18n.tr("dashboard.tab.tasks")
        },
        {
            icon: "\uDB85\uDD42",
            label: I18n.tr("dashboard.tab.settings")
        }
    ]
    property int currentTab: 0

    readonly property var pageHosts: [overviewHost, mediaHost, systemHost, tasksHost, settingsHost]
    readonly property real maxPageH: Math.max(overviewHost.implicitHeight, mediaHost.implicitHeight, systemHost.implicitHeight, tasksHost.implicitHeight, settingsHost.implicitHeight)

    function selectTab(i) {
        currentTab = Math.max(0, Math.min(tabs.length - 1, i));
    }
    onCurrentTabChanged: PopupState.dashboardPulse++

    // 0 = hidden, 1 = open. Visibility follows the animated value instead of the
    // animation's running flag, which would unmap the surface for a frame on close.
    property real reveal: open ? 1 : 0
    visible: open || reveal > 0

    Behavior on reveal {
        NumberAnimation {
            duration: popup.open ? Theme.animPanel : Theme.animSlow
            easing.type: Easing.BezierSpline
            easing.bezierCurve: popup.open ? Theme.curveEmphasized : Theme.curveEmphasizedAccel
        }
    }

    WlrLayershell.namespace: "qs-dashboard"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: -1
    // OnDemand: keyboard focus only after a click (needed for the task input)
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors.top: true
    anchors.left: true
    margins.top: Theme.barHeight
    margins.left: placeX

    // Left edge of the window. Chosen when the panel opens and kept while it
    // is shown, so it does not follow the clock widening under it. Both
    // corners (the window's side margins) stay inside the screen frame.
    property real placeX: centreX(screenW / 2)
    readonly property real screenW: screen ? screen.width : 1920
    function centreX(cx) {
        const lo = Theme.shellWidth;
        const hi = screenW - Theme.shellWidth - implicitWidth;
        return Math.round(Math.max(lo, Math.min(hi, cx - implicitWidth / 2)));
    }
    function place() {
        const pos = Config.dashboardPosition;
        const a = PopupState.dashboardAnchor;
        if (pos === "left")
            placeX = centreX(0);
        else if (pos === "right")
            placeX = centreX(screenW);
        else if (pos === "element" && a && a.visible)
            placeX = centreX(a.mapToItem(null, a.width / 2, 0).x);
        else
            placeX = centreX(screenW / 2);
    }

    // Fixed-height window (tallest tab) so the surface is not resized on every
    // animation frame. Only the panel itself receives input (see mask).
    implicitWidth: cardW + Theme.radius * 2
    implicitHeight: header.implicitHeight + maxPageH + gap + 2 + pad * 2 + 4
    color: "transparent"

    mask: Region {
        x: container.x - Theme.radius
        y: 0
        width: container.width + Theme.radius * 2
        height: Math.max(0, container.height + container.slide)
    }

    Connections {
        target: PopupState
        function onDashboardRequestedTabChanged() {
            if (PopupState.dashboardRequestedTab >= 0) {
                popup.selectTab(PopupState.dashboardRequestedTab);
                PopupState.dashboardRequestedTab = -1;
            }
        }
    }

    onOpenChanged: {
        if (open && reveal === 0)
            place();
        if (open)
            PopupState.dashboardPulse++;
        else
            PopupState.dashboardPinned = false;
    }

    Item {
        id: viewport
        anchors.fill: parent
        clip: true

        Item {
            id: container

            readonly property real slide: -height * (1 - popup.reveal)

            anchors.horizontalCenter: parent.horizontalCenter
            width: popup.cardW
            height: contentColumn.implicitHeight + popup.pad * 2
            y: slide

            HoverHandler {
                onHoveredChanged: PopupState.dashboardHover = hovered
            }

            DebugFrame {
                label: "dashboard (mask)"
            }

            Ear {
                anchors.top: parent.top
                anchors.right: parent.left
                holeCorner: "bottomLeft"
                frost: cardGlass.visible ? cardGlass.frost : null
            }

            Ear {
                anchors.top: parent.top
                anchors.left: parent.right
                holeCorner: "bottomRight"
                frost: cardGlass.visible ? cardGlass.frost : null
            }

            Rectangle {
                id: mainCard
                anchors.fill: parent
                color: cardGlass.visible ? "transparent" : Theme.panel
                bottomLeftRadius: Theme.radius
                bottomRightRadius: Theme.radius

                PanelGlass {
                    id: cardGlass
                    bottomLeftRadius: Theme.radius
                    bottomRightRadius: Theme.radius
                    screenSize: popup.screen ? Qt.size(popup.screen.width, popup.screen.height) : Qt.size(0, 0)
                    area: Qt.rect(popup.placeX + container.x, Theme.barHeight + container.y, container.width, container.height)
                }

                FocusScope {
                    id: scope
                    anchors.fill: parent
                    focus: true

                    Keys.onEscapePressed: PopupState.dashboardPinned = false
                    Keys.onPressed: event => {
                        if (event.modifiers & Qt.ControlModifier) {
                            if (event.key === Qt.Key_Tab) {
                                popup.selectTab((popup.currentTab + 1) % popup.tabs.length);
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Backtab) {
                                popup.selectTab((popup.currentTab + popup.tabs.length - 1) % popup.tabs.length);
                                event.accepted = true;
                            }
                        } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_5 && !(event.modifiers & Qt.AltModifier)) {
                            popup.selectTab(event.key - Qt.Key_1);
                            event.accepted = true;
                        }
                    }

                    ColumnLayout {
                        id: contentColumn
                        anchors.fill: parent
                        anchors.margins: popup.pad
                        spacing: popup.gap
                        opacity: popup.visible ? 1 : 0
                        scale: popup.visible ? 1 : 0.97
                        transformOrigin: Item.Top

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

                        DashHeader {
                            id: header
                            Layout.fillWidth: true
                            tabs: popup.tabs
                            current: popup.currentTab
                            onSelected: index => popup.selectTab(index)
                            onPowerRequested: popup.selectTab(4)
                            showEdit: popup.currentTab === 0
                            editActive: overviewHost.page ? overviewHost.page.editMode : false
                            onEditRequested: if (overviewHost.page)
                                overviewHost.page.editMode = !overviewHost.page.editMode
                        }

                        Item {
                            id: stack
                            Layout.topMargin: 2
                            Layout.fillWidth: true
                            Layout.preferredHeight: popup.pageHosts[popup.currentTab].implicitHeight
                            clip: true

                            Behavior on Layout.preferredHeight {
                                enabled: popup.visible
                                NumberAnimation {
                                    duration: Theme.animPanel
                                    easing.type: Easing.BezierSpline
                                    easing.bezierCurve: Theme.curveEmphasized
                                }
                            }

                            PageHost {
                                id: overviewHost
                                index: 0
                                preloadDelay: 0
                                currentIndex: popup.currentTab
                                pageWidth: stack.width
                                animate: popup.visible
                                pageComponent: Component {
                                    OverviewPage {
                                        width: stack.width
                                        onOpenTasks: popup.selectTab(3)
                                        onOpenMedia: popup.selectTab(1)
                                        onOpenSystem: popup.selectTab(2)
                                        gap: popup.gap
                                        active: popup.visible && overviewHost.current
                                    }
                                }
                            }

                            PageHost {
                                id: mediaHost
                                index: 1
                                currentIndex: popup.currentTab
                                pageWidth: stack.width
                                animate: popup.visible
                                pageComponent: Component {
                                    MediaPage {
                                        width: stack.width
                                        gap: popup.gap
                                        active: popup.visible && mediaHost.current
                                    }
                                }
                            }

                            PageHost {
                                id: systemHost
                                index: 2
                                currentIndex: popup.currentTab
                                pageWidth: stack.width
                                animate: popup.visible
                                pageComponent: Component {
                                    SystemPage {
                                        width: stack.width
                                        gap: popup.gap
                                        active: popup.visible && systemHost.current
                                    }
                                }
                            }

                            PageHost {
                                id: tasksHost
                                index: 3
                                currentIndex: popup.currentTab
                                pageWidth: stack.width
                                animate: popup.visible
                                pageComponent: Component {
                                    TasksPage {
                                        width: stack.width
                                        gap: popup.gap
                                        active: popup.visible && tasksHost.current
                                    }
                                }
                            }

                            PageHost {
                                id: settingsHost
                                index: 4
                                currentIndex: popup.currentTab
                                pageWidth: stack.width
                                animate: popup.visible
                                pageComponent: Component {
                                    QuickSettingsPage {
                                        width: stack.width
                                        gap: popup.gap
                                        active: popup.visible && settingsHost.current
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "dashboard"

        function toggle(): void {
            PopupState.dashboardPinned = !PopupState.dashboardPinned;
        }
        function open(tab: int): void {
            popup.selectTab(tab);
            PopupState.dashboardPinned = true;
        }
    }
}
