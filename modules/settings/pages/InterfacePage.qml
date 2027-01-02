import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.config
import qs.services
import qs.components
import qs.modules.dashboard.cards
import ".."
import "../glyphs.js" as G
import "../../bar/elements.js" as E

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.interface")
    subtitle: I18n.tr("prefs.interface.subtitle")

    SettingsCard {
        icon: G.account
        title: I18n.tr("prefs.interface.card.profile")

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.topMargin: 4
            Layout.bottomMargin: 6
            spacing: 14

            Avatar {
                implicitWidth: 64
                implicitHeight: 64
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                StyledText {
                    text: Config.displayName !== "" ? Config.displayName : HostInfo.userName
                    font.pixelSize: Theme.fontSizeLarge + 2
                    font.weight: Theme.fontWeightBold
                }
                StyledText {
                    text: HostInfo.userName + " · " + HostInfo.osName
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 2
                }
            }
        }

        ConfigField {
            skey: "prefs.interface.row.displayName"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.displayName")
            icon: G.formatText
            key: "displayName"
            placeholder: HostInfo.userName
        }

        ImagePathRow {
            skey: "prefs.interface.row.avatar"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.avatar")
            icon: G.accountCircle
            key: "avatarPath"
        }
    }

    SettingsCard {
        icon: G.formatText
        title: I18n.tr("prefs.interface.card.font")

        SettingRow {
            skey: "prefs.interface.row.fontFamily"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.fontFamily")
            icon: G.formatText
            modified: Config.isSet("fontFamily")
            onResetRequested: Config.reset("fontFamily")

            Dropdown {
                preferredWidth: 260
                options: [
                    {
                        value: "",
                        label: I18n.tr("prefs.interface.fontDefault")
                    }
                ].concat(Qt.fontFamilies().map(f => ({
                                value: f,
                                label: f
                            })))
                value: Config.fontFamily
                onPicked: v => Config.set("fontFamily", v)
            }
        }
        ConfigSlider {
            skey: "prefs.interface.row.fontSize"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.fontSize")
            icon: G.formatText
            key: "fontSize"
            from: 10
            to: 20
            stepSize: 1
            unit: " px"
        }
        SettingRow {
            skey: "prefs.interface.row.fontWeight"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.fontWeight")
            icon: G.formatText
            modified: Config.isSet("fontWeight")
            onResetRequested: Config.reset("fontWeight")

            Choice {
                options: ["normal", "medium", "bold"].map(v => ({
                            value: v,
                            label: I18n.tr("prefs.interface.fontWeight." + v)
                        }))
                value: Config.fontWeight
                onPicked: v => Config.set("fontWeight", v)
            }
        }
        // How the chosen font looks
        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: 10
            Layout.bottomMargin: 8
            text: I18n.tr("prefs.interface.fontSample")
            color: Theme.subtext
            wrapMode: Text.WordWrap
        }
    }

    SettingsCard {
        icon: G.viewDashboard
        title: I18n.tr("prefs.interface.card.dashboard")

        SettingRow {
            skey: "prefs.interface.row.dashElement"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.dashElement")
            icon: G.cursorDefault
            modified: Config.isSet("dashboardElement")
            onResetRequested: Config.reset("dashboardElement")

            Dropdown {
                options: [{
                        value: "",
                        label: I18n.tr("prefs.interface.dashNone")
                    }].concat(E.all.map(e => ({
                                value: e.id,
                                label: I18n.tr("bar.element." + e.id)
                            })))
                value: Config.dashboardElement
                onPicked: v => Config.set("dashboardElement", v)
            }
        }
        SettingRow {
            skey: "prefs.interface.row.dashPosition"
            title: I18n.tr(skey)
            description: I18n.tr(Config.dashboardPosition === "element" && Config.dashboardElement === "" ? "prefs.interface.hint.dashPositionNone" : "prefs.interface.hint.dashPosition")
            icon: G.arrowExpandAll
            modified: Config.isSet("dashboardPosition")
            onResetRequested: Config.reset("dashboardPosition")

            Choice {
                options: ["element", "left", "center", "right"].map(v => ({
                            value: v,
                            label: I18n.tr("prefs.interface.dashPos." + v)
                        }))
                value: Config.dashboardPosition
                onPicked: v => Config.set("dashboardPosition", v)
            }
        }

        ConfigToggle {
            skey: "prefs.interface.row.showMonthTitle"
            title: I18n.tr(skey)
            icon: G.calendar
            key: "showMonthTitle"
        }
        ConfigField {
            skey: "prefs.interface.row.todoTxt"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.todoTxt")
            icon: G.formatListBulleted
            key: "todoTxtPath"
            isPath: true
            placeholder: I18n.tr("common.off")
        }
        ConfigSlider {
            skey: "prefs.interface.row.agentWindow"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.agentWindow")
            icon: G.creation
            key: "agentActiveWindowSec"
            from: 5
            to: 120
            stepSize: 5
            unit: " " + I18n.tr("prefs.unit.sec")
        }
    }

    // Everything kasumi asks the internet for, in one place
    SettingsCard {
        icon: G.earth
        title: I18n.tr("prefs.interface.card.online")

        ConfigToggle {
            skey: "prefs.interface.row.weatherEnabled"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.weatherEnabled")
            icon: G.weatherNight
            key: "weatherEnabled"
        }
        ConfigField {
            skey: "prefs.interface.row.weatherLocation"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.weatherLocation")
            icon: G.mapMarker
            enabled: Config.weatherEnabled
            key: "weatherLocation"
            placeholder: I18n.tr("prefs.interface.autoLocation")
        }
        ConfigToggle {
            skey: "prefs.interface.row.lyricsEnabled"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.lyricsEnabled")
            icon: G.noteText
            key: "lyricsEnabled"
        }
    }

    SettingsCard {
        icon: G.layers
        title: I18n.tr("prefs.interface.card.osd")

        ConfigToggle {
            skey: "prefs.interface.row.osdEnabled"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.osdEnabled")
            icon: G.volumeHigh
            key: "osdEnabled"
        }
        ConfigSlider {
            skey: "prefs.interface.row.osdTimeout"
            title: I18n.tr(skey)
            icon: G.timerOutline
            enabled: Config.osdEnabled
            key: "osdTimeout"
            from: 500
            to: 5000
            stepSize: 100
            format: v => (v / 1000).toFixed(1) + " " + I18n.tr("prefs.unit.sec")
        }
        ConfigToggle {
            skey: "prefs.interface.row.osdLockKeys"
            title: I18n.tr(skey)
            icon: G.keyboard
            enabled: Config.osdEnabled
            key: "osdLockKeys"
        }
        ConfigToggle {
            skey: "prefs.interface.row.osdLayout"
            title: I18n.tr(skey)
            icon: G.translate
            enabled: Config.osdEnabled
            key: "osdLayout"
        }
    }
}
