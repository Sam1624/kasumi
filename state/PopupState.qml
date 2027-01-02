pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config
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
    // Bumped when the dashboard opens or changes tab; cards replay their entrance
    property int dashboardPulse: 0
    // The bar element the dashboard opens from (Config.dashboardElement),
    // set by the bar while that element is shown
    property Item dashboardAnchor: null

    // ── Monitors ──
    // The bar and the frame are on every monitor, or only on Config.barScreen
    readonly property var frameScreens: {
        const all = Quickshell.screens;
        const only = all.filter(s => s.name === Config.barScreen);
        return only.length > 0 ? only : all;
    }
    // The monitor the pointer was last seen on by a bar or an edge; dropped
    // when Hyprland moves the focus, e.g. with the keyboard
    property var pointerScreen: null
    readonly property var focusedScreen: {
        const m = Hyprland.focusedMonitor;
        return m ? Quickshell.screens.find(s => s.name === m.name) || null : null;
    }
    // Panels open there if it has the frame, otherwise on the first that does
    readonly property var panelScreen: {
        const s = pointerScreen || focusedScreen;
        return s && frameScreens.indexOf(s) >= 0 ? s : (frameScreens[0] || null);
    }
    Connections {
        target: Hyprland
        function onFocusedMonitorChanged() {
            root.pointerScreen = null;
        }
    }

    function openDashboard(tab) {
        dashboardRequestedTab = tab;
        dashboardSoft = true;
        softTimer.restart();
    }

    // Settings window (a normal toplevel, not a popup): page id to show,
    // a setting to point at after a search, and a pulse for card entrances
    property bool settingsOpen: false
    property string settingsPage: "appearance"
    property string settingsHighlight: ""
    property int settingsPulse: 0

    function openSettings(page) {
        if (page)
            settingsPage = page;
        settingsOpen = true;
        dashboardPinned = false;
        dashboardSoft = false;
    }

    property bool notificationsTrigger: false
    property bool notificationsHover: false
    property bool notificationsPinned: false
    readonly property bool notificationsOpen: notificationsReveal.open

    property bool powerTrigger: false
    property bool powerHover: false
    // Opened with a key (qs ipc call power toggle): takes the keyboard, stays until used
    property bool powerKeyboard: false
    readonly property bool powerOpen: powerReveal.open

    function closeAll() {
        dashboardPinned = false;
        dashboardSoft = false;
        notificationsPinned = false;
        dashboardTrigger = dashboardHover = false;
        notificationsTrigger = notificationsHover = false;
        powerTrigger = powerHover = false;
        powerKeyboard = false;
    }

    HoverReveal {
        id: dashboardReveal
        // Longer when the panel does not open right under its element, so
        // the pointer has time to travel to it
        interval: Config.dashboardPosition === "element" ? 200 : 650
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
        wanted: root.powerTrigger || root.powerHover || root.powerKeyboard
    }
}
