import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.theme
import qs.state
import qs.services
import qs.components
import "glyphs.js" as G

// The settings window: an ordinary toplevel (class org.quickshell, title
// "kasumi"), so Hyprland moves and tiles it like any app. Created only while
// open. qs ipc call settings open <page> | search <text> | toggle | close
Scope {
    id: root

    readonly property var groups: [
        {
            title: I18n.tr("prefs.group.kasumi"),
            pages: [
                {
                    id: "appearance",
                    icon: G.palette,
                    file: "AppearancePage"
                },
                {
                    id: "glass",
                    icon: G.blur,
                    file: "GlassPage"
                },
                {
                    id: "bar",
                    icon: G.viewQuilt,
                    file: "BarPage"
                },
                {
                    id: "interface",
                    icon: G.viewDashboard,
                    file: "InterfacePage"
                },
                {
                    id: "widgets",
                    icon: G.widgets,
                    file: "WidgetsPage"
                },
                {
                    id: "launcher",
                    icon: G.rocketLaunch,
                    file: "LauncherPage"
                },
                {
                    id: "lock",
                    icon: G.lock,
                    file: "LockPage"
                }
            ]
        },
        {
            title: I18n.tr("prefs.group.system"),
            pages: [
                {
                    id: "wifi",
                    icon: G.wifi,
                    file: "WifiPage"
                },
                {
                    id: "bluetooth",
                    icon: G.bluetooth,
                    file: "BluetoothPage"
                },
                {
                    id: "sound",
                    icon: G.volumeHigh,
                    file: "SoundPage"
                },
                {
                    id: "display",
                    icon: G.monitor,
                    file: "DisplayPage"
                },
                {
                    id: "windows",
                    icon: G.windowMaximize,
                    file: "WindowsPage"
                },
                {
                    id: "keyboard",
                    icon: G.keyboard,
                    file: "KeyboardPage"
                },
                {
                    id: "mouse",
                    icon: G.mouse,
                    file: "MousePage"
                },
                {
                    id: "power",
                    icon: G.battery,
                    file: "PowerPage"
                },
                {
                    id: "notifications",
                    icon: G.bell,
                    file: "NotificationsPage"
                },
                {
                    id: "datetime",
                    icon: G.clockOutline,
                    file: "DateTimePage"
                }
            ]
        },
        {
            title: I18n.tr("prefs.group.tools"),
            pages: [
                {
                    id: "tasks",
                    icon: G.chartAreaspline,
                    file: "TaskManagerPage"
                },
                {
                    id: "about",
                    icon: G.information,
                    file: "AboutPage"
                }
            ]
        }
    ]
    readonly property var pages: groups.reduce((a, g) => a.concat(g.pages), [])
    readonly property var pageIcons: pages.reduce((m, p) => {
        m[p.id] = p.icon;
        return m;
    }, {})
    readonly property var pageIds: pages.map(p => p.id)
    // Text for the sidebar search, picked up when the window opens.
    property string pendingSearch: ""
    signal searchRequested

    function show(page) {
        if (page && pageIds.indexOf(page) >= 0)
            PopupState.settingsPage = page;
        if (PopupState.settingsOpen)
            focusWindow();
        PopupState.openSettings("");
    }

    // Raise an already open window. The old dispatcher syntax fails under
    // the Lua config, then the Lua one runs.
    function focusWindow() {
        Quickshell.execDetached(["sh", "-c", "hyprctl dispatch focuswindow 'title:^kasumi$' >/dev/null || hyprctl dispatch 'hl.dsp.focus({ window = \"title:^kasumi$\" })'"]);
    }

    IpcHandler {
        target: "settings"

        function open(page: string): void {
            root.show(page);
        }
        function toggle(): void {
            if (PopupState.settingsOpen)
                PopupState.settingsOpen = false;
            else
                root.show("");
        }
        function close(): void {
            PopupState.settingsOpen = false;
        }
        function pages(): string {
            return root.pageIds.join("\n");
        }
        function search(query: string): void {
            root.pendingSearch = query;
            root.show("");
            root.searchRequested();
        }
    }

    LazyLoader {
        active: PopupState.settingsOpen

        FloatingWindow {
            id: win

            title: "kasumi"
            implicitWidth: 1120
            implicitHeight: 740
            minimumSize: Qt.size(760, 480)
            color: Theme.panel
            visible: true

            onClosed: PopupState.settingsOpen = false

            readonly property var pageInfo: root.pages.find(p => p.id === PopupState.settingsPage) || root.pages[0]

            function select(id) {
                PopupState.settingsHighlight = "";
                if (PopupState.settingsPage !== id) {
                    PopupState.settingsPage = id;
                    PopupState.settingsPulse++;
                }
            }

            function step(d) {
                const i = root.pageIds.indexOf(PopupState.settingsPage);
                select(root.pageIds[(i + d + root.pageIds.length) % root.pageIds.length]);
            }

            Shortcut {
                sequence: "Ctrl+F"
                onActivated: nav.searchField.input.forceActiveFocus()
            }
            Shortcut {
                sequences: ["Ctrl+W", "Ctrl+Q"]
                onActivated: PopupState.settingsOpen = false
            }
            Shortcut {
                sequences: ["Ctrl+PgDown", "Ctrl+Tab"]
                onActivated: win.step(1)
            }
            Shortcut {
                sequences: ["Ctrl+PgUp", "Ctrl+Shift+Tab"]
                onActivated: win.step(-1)
            }

            RowLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    Layout.preferredWidth: 252
                    Layout.fillHeight: true
                    color: Qt.alpha(Theme.surface, 0.28)

                    SettingsNav {
                        id: nav
                        anchors.fill: parent
                        groups: root.groups
                        pageIcons: root.pageIcons
                        current: PopupState.settingsPage
                        onPageSelected: id => win.select(id)
                        onResultSelected: (page, key) => {
                            win.select(page);
                            PopupState.settingsHighlight = key;
                        }

                        function takeSearch() {
                            if (root.pendingSearch === "")
                                return;
                            searchField.input.text = root.pendingSearch;
                            searchField.input.forceActiveFocus();
                            root.pendingSearch = "";
                        }
                        Component.onCompleted: takeSearch()

                        Connections {
                            target: root
                            function onSearchRequested() {
                                nav.takeSearch();
                            }
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Loader {
                        id: pageLoader
                        anchors.fill: parent
                        asynchronous: false
                        source: "pages/" + win.pageInfo.file + ".qml"
                        opacity: status === Loader.Ready ? 1 : 0
                        onLoaded: appear.restart()

                        transform: Translate {
                            id: shift
                            y: 0
                        }

                        Binding {
                            target: pageLoader.item
                            property: "active"
                            value: win.visible
                            when: pageLoader.item !== null
                        }

                        NumberAnimation {
                            id: appear
                            target: shift
                            property: "y"
                            from: 18
                            to: 0
                            duration: Theme.animPanel
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.curveEmphasized
                        }
                    }
                }
            }
        }
    }
}
