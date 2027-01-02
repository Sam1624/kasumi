import QtQuick
import Qt.labs.qmlmodels
import qs.theme
import qs.config
import qs.state
import qs.services
import "widgets"

// One section of the top bar: the elements named in `ids`, in that order.
// In the "islands" style the section draws one background behind them all.
Item {
    id: section

    property var ids: []
    // Monitor of this bar: the dashboard takes its anchor from the bar on
    // the monitor it opens on
    property var barScreen: null
    // Demo mode leaves out the memory pill and the agent's activity
    readonly property var shownIds: Demo.active ? ids.filter(id => id !== "ram" && id !== "agent") : ids
    readonly property bool island: Theme.barStyle === "islands"
    readonly property bool empty: row.implicitWidth <= 0

    implicitWidth: empty ? 0 : row.implicitWidth + (island ? 6 : 0)
    implicitHeight: Theme.barHeight

    Rectangle {
        anchors.fill: parent
        visible: section.island && !section.empty
        radius: height / 2
        color: Theme.surface
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: section.island ? 2 : Theme.barGap

        Repeater {
            model: section.shownIds.map(id => ({
                        kind: id
                    }))
            delegate: chooser
            onItemAdded: (i, item) => anchorProbe.createObject(item, {
                    elementId: section.shownIds[i]
                })
        }
    }

    // Laid over every element: opens the dashboard on hover when it is the
    // chosen element, and tells the dashboard where that element is
    Component {
        id: anchorProbe

        Item {
            id: probe
            property string elementId
            readonly property bool isAnchor: elementId === Config.dashboardElement && section.barScreen === PopupState.panelScreen

            anchors.fill: parent

            function claim() {
                if (isAnchor)
                    PopupState.dashboardAnchor = probe;
                else if (PopupState.dashboardAnchor === probe)
                    PopupState.dashboardAnchor = null;
            }
            onIsAnchorChanged: claim()
            Component.onCompleted: claim()
            Component.onDestruction: if (PopupState.dashboardAnchor === probe)
                PopupState.dashboardAnchor = null

            HoverHandler {
                enabled: probe.isAnchor
                onHoveredChanged: PopupState.dashboardTrigger = hovered
            }
        }
    }

    DelegateChooser {
        id: chooser
        role: "kind"

        DelegateChoice {
            roleValue: "workspaces"
            Workspaces {}
        }
        DelegateChoice {
            roleValue: "temp"
            TempStats {}
        }
        DelegateChoice {
            roleValue: "ram"
            RamStats {}
        }
        DelegateChoice {
            roleValue: "cpu"
            CpuStats {}
        }
        DelegateChoice {
            roleValue: "clock"
            Clock {}
        }
        DelegateChoice {
            roleValue: "media"
            MediaPill {}
        }
        DelegateChoice {
            roleValue: "agent"
            AgentIndicator {}
        }
        DelegateChoice {
            roleValue: "tray"
            Tray {}
        }
        DelegateChoice {
            roleValue: "status"
            StatusIndicators {}
        }
        DelegateChoice {
            roleValue: "notifications"
            NotificationBell {}
        }
        DelegateChoice {
            roleValue: "volume"
            Volume {}
        }
        DelegateChoice {
            roleValue: "layout"
            LayoutIndicator {}
        }
        DelegateChoice {
            roleValue: "mouse"
            MousePill {}
        }
        DelegateChoice {
            roleValue: "battery"
            Battery {}
        }
    }
}
