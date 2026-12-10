pragma Singleton
import QtQuick
import Quickshell
import qs.components

// Popup panel state. Triggers (bar, screen edges) and the panels set hover
// flags; HoverReveal turns them into `open` with a close delay.
Singleton {
    id: root

    property bool dashboardTrigger: false
    property bool dashboardHover: false
    property bool dashboardPinned: false
    readonly property bool dashboardOpen: dashboardReveal.open
    // Soft open from a click (e.g. the CPU pill): keeps the dashboard open until
    // the cursor reaches it, then releases it like a hover open.
    property bool dashboardSoft: false
    property int dashboardRequestedTab: -1

    function openDashboard(tab) {
        dashboardRequestedTab = tab;
        dashboardSoft = true;
        softTimer.restart();
    }

    property bool notificationsTrigger: false
    property bool notificationsHover: false
    property bool notificationsPinned: false
    readonly property bool notificationsOpen: notificationsReveal.open

    property bool powerTrigger: false
    property bool powerHover: false
    readonly property bool powerOpen: powerReveal.open

    function closeAll() {
        dashboardPinned = false;
        dashboardSoft = false;
        notificationsPinned = false;
        dashboardTrigger = dashboardHover = false;
        notificationsTrigger = notificationsHover = false;
        powerTrigger = powerHover = false;
    }

    HoverReveal {
        id: dashboardReveal
        interval: 200
        wanted: root.dashboardTrigger || root.dashboardHover || root.dashboardPinned || root.dashboardSoft
    }

    onDashboardHoverChanged: if (dashboardHover)
        softTimer.stop()
    else if (dashboardSoft)
        dashboardSoft = false
    Timer {
        id: softTimer
        interval: 4000
        onTriggered: if (!root.dashboardHover)
            root.dashboardSoft = false
    }

    HoverReveal {
        id: notificationsReveal
        interval: 200
        wanted: root.notificationsTrigger || root.notificationsHover || root.notificationsPinned
    }

    HoverReveal {
        id: powerReveal
        interval: 250
        wanted: root.powerTrigger || root.powerHover
    }
}
