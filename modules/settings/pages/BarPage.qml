import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G
import "../../bar/wsicons.js" as WsIcons

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.bar")
    subtitle: I18n.tr("prefs.bar.subtitle")

    // Selected icon in the order editor, swapped with the next one clicked
    property int pickedIcon: -1
    readonly property var iconOrder: {
        const o = Config.workspaceIconOrder[Config.workspaceIcons];
        return o && o.length === 10 ? o : [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
    }

    function swapIcons(a, b) {
        const o = iconOrder.slice();
        const t = o[a];
        o[a] = o[b];
        o[b] = t;
        const all = Object.assign({}, Config.workspaceIconOrder);
        all[Config.workspaceIcons] = o;
        Config.set("workspaceIconOrder", all);
    }

    SettingsCard {
        icon: G.viewDashboard
        title: I18n.tr("prefs.bar.card.elements")
        labelActions: PillButton {
            text: I18n.tr("prefs.bar.resetElements")
            onClicked: {
                Config.reset("barLeft");
                Config.reset("barCenter");
                Config.reset("barRight");
            }
        }

        BarLayoutEditor {}

        // Search lands here
        SettingRow {
            skey: "prefs.bar.row.elements"
            visible: false
        }
    }

    SettingsCard {
        icon: G.palette
        title: I18n.tr("prefs.bar.card.look")

        SettingRow {
            skey: "prefs.bar.row.style"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.style")
            icon: G.palette
            modified: Config.isSet("barStyle")
            onResetRequested: Config.reset("barStyle")

            Choice {
                options: ["pills", "islands", "outline", "flat"].map(v => ({
                            value: v,
                            label: I18n.tr("prefs.bar.style." + v)
                        }))
                value: Config.barStyle
                onPicked: v => Config.set("barStyle", v)
            }
        }
        SettingRow {
            skey: "prefs.bar.row.size"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.size")
            icon: G.viewQuilt
            modified: Config.isSet("barSize")
            onResetRequested: Config.reset("barSize")

            Choice {
                options: ["full", "compact"].map(v => ({
                            value: v,
                            label: I18n.tr("prefs.bar.size." + v)
                        }))
                value: Config.barSize
                onPicked: v => Config.set("barSize", v)
            }
        }
        SettingRow {
            skey: "prefs.bar.row.iconColor"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.iconColor")
            icon: G.palette
            modified: Config.isSet("barIconColor")
            onResetRequested: Config.reset("barIconColor")

            Choice {
                options: ["accent", "text"].map(v => ({
                            value: v,
                            label: I18n.tr("prefs.bar.iconColor." + v)
                        }))
                value: Config.barIconColor
                onPicked: v => Config.set("barIconColor", v)
            }
        }
        // Shown once there is more than one monitor to choose from
        SettingRow {
            visible: Quickshell.screens.length > 1 || Config.barScreen !== ""
            skey: "prefs.bar.row.screen"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.screen")
            icon: G.monitor
            modified: Config.isSet("barScreen")
            onResetRequested: Config.reset("barScreen")

            Choice {
                options: [
                    {
                        value: "",
                        label: I18n.tr("prefs.bar.screenAll")
                    }
                ].concat(Quickshell.screens.map(s => ({
                            value: s.name,
                            label: s.name
                        })))
                value: Config.barScreen
                onPicked: v => Config.set("barScreen", v)
            }
        }
        ConfigToggle {
            skey: "prefs.bar.row.tooltips"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.tooltips")
            icon: G.messageBadge
            key: "barTooltips"
        }
    }

    SettingsCard {
        icon: G.viewQuilt
        title: I18n.tr("prefs.bar.card.workspaces")

        SettingRow {
            skey: "prefs.bar.row.wsIcons"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.wsIcons")
            icon: G.palette
            modified: Config.isSet("workspaceIcons")
            onResetRequested: Config.reset("workspaceIcons")

            Dropdown {
                options: WsIcons.packs.map(v => ({
                            value: v,
                            label: I18n.tr("prefs.bar.ws." + v)
                        }))
                value: Config.workspaceIcons
                onPicked: v => {
                    page.pickedIcon = -1;
                    Config.set("workspaceIcons", v);
                }
            }
        }
        ConfigSlider {
            skey: "prefs.bar.row.wsMin"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.wsMin")
            icon: G.viewQuilt
            key: "workspaceMinCount"
            from: 0
            to: 10
            stepSize: 1
            format: v => v === 0 ? I18n.tr("prefs.bar.wsMinOff") : String(v)
        }
        ConfigToggle {
            skey: "prefs.bar.row.wsScroll"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.wsScroll")
            icon: G.arrowDown
            key: "workspaceScroll"
        }

        // Workspaces 1-10 in the chosen pack; for packs that allow it, click
        // two icons to swap them
        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            Layout.bottomMargin: 8
            spacing: 6

            Flow {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: 10

                    delegate: Rectangle {
                        id: cell
                        required property int index
                        readonly property bool glyph: WsIcons.isGlyph(Config.workspaceIcons)
                        readonly property bool canMove: WsIcons.reorderable(Config.workspaceIcons)
                        width: 46
                        height: 46
                        radius: 12
                        color: page.pickedIcon === index ? Qt.alpha(Theme.accent, 0.3) : cellArea.containsMouse && canMove ? Theme.surfaceHover : Qt.alpha(Theme.text, 0.05)
                        border.width: page.pickedIcon === index ? 1 : 0
                        border.color: Theme.accent

                        StyledText {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -5
                            text: WsIcons.label(Config.workspaceIcons, cell.index + 1, page.iconOrder)
                            font.family: cell.glyph ? Theme.iconFontFamily : Config.workspaceIcons === "japanese" ? WsIcons.cjkFamily : Theme.fontFamily
                            font.pixelSize: cell.glyph ? 20 : Config.workspaceIcons === "japanese" ? 17 : 15
                            font.weight: Config.workspaceIcons === "japanese" ? Font.Black : Theme.fontWeightBold
                        }
                        StyledText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 3
                            text: cell.index + 1
                            color: Theme.subtext
                            font.pixelSize: 9
                        }
                        MouseArea {
                            id: cellArea
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: cell.canMove
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (page.pickedIcon < 0)
                                    page.pickedIcon = cell.index;
                                else {
                                    if (page.pickedIcon !== cell.index)
                                        page.swapIcons(page.pickedIcon, cell.index);
                                    page.pickedIcon = -1;
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: WsIcons.reorderable(Config.workspaceIcons)

                StyledText {
                    Layout.fillWidth: true
                    text: I18n.tr("prefs.bar.ws.orderHint")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 2
                    wrapMode: Text.WordWrap
                }
                PillButton {
                    text: I18n.tr("prefs.bar.ws.resetOrder")
                    visible: !!Config.workspaceIconOrder[Config.workspaceIcons]
                    onClicked: {
                        const all = Object.assign({}, Config.workspaceIconOrder);
                        delete all[Config.workspaceIcons];
                        Config.set("workspaceIconOrder", all);
                        page.pickedIcon = -1;
                    }
                }
            }
        }
    }

    SettingsCard {
        icon: G.clockOutline
        title: I18n.tr("prefs.bar.card.clock")

        ConfigToggle {
            skey: "prefs.bar.row.clockSeconds"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.clockSeconds")
            icon: G.timerOutline
            key: "clockSeconds"
        }
        ConfigToggle {
            skey: "prefs.bar.row.clockDate"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.clockDate")
            icon: G.clockOutline
            key: "clockDateOnHover"
        }
        ConfigToggle {
            skey: "prefs.bar.row.barSpectrum"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.barSpectrum")
            icon: G.chartAreaspline
            key: "barSpectrum"
        }
    }

    SettingsCard {
        icon: G.trayFull
        title: I18n.tr("prefs.bar.card.extras")

        ConfigToggle {
            skey: "prefs.bar.row.trayShown"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.trayShown")
            icon: G.trayFull
            key: "trayShown"
        }
        SettingRow {
            skey: "prefs.bar.row.trayStyle"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.bar.hint.trayStyle")
            icon: G.palette
            enabled: Config.trayShown
            modified: Config.isSet("trayStyle")
            onResetRequested: Config.reset("trayStyle")

            Choice {
                options: [
                    {
                        value: "mono",
                        label: I18n.tr("prefs.bar.trayMono")
                    },
                    {
                        value: "accent",
                        label: I18n.tr("prefs.bar.trayAccent")
                    },
                    {
                        value: "color",
                        label: I18n.tr("prefs.bar.trayColor")
                    }
                ]
                value: Config.trayStyle
                onPicked: v => Config.set("trayStyle", v)
            }
        }

        // One switch per app: those in the tray now and those hidden earlier
        Repeater {
            model: {
                const out = [];
                for (const it of SystemTray.items.values)
                    if (out.every(o => o.id !== it.id))
                        out.push({
                            id: it.id,
                            title: it.title || it.tooltipTitle || it.id,
                            running: true
                        });
                for (const id of Config.trayHidden)
                    if (out.every(o => o.id !== id))
                        out.push({
                            id: id,
                            title: id,
                            running: false
                        });
                return out;
            }

            delegate: SettingRow {
                required property var modelData
                title: modelData.title
                description: !modelData.running ? I18n.tr("prefs.bar.trayNotRunning") : modelData.title !== modelData.id ? modelData.id : ""
                icon: G.application
                enabled: Config.trayShown

                Toggle {
                    checked: Config.trayHidden.indexOf(modelData.id) < 0
                    onToggled: next => Config.set("trayHidden", next ? Config.trayHidden.filter(i => i !== modelData.id) : Config.trayHidden.concat([modelData.id]))
                }
            }
        }
    }
}
