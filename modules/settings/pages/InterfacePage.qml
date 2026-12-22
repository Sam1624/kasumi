import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.config
import qs.services
import qs.components
import qs.modules.dashboard.cards
import ".."
import "../glyphs.js" as G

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
        icon: G.clockOutline
        title: I18n.tr("prefs.interface.card.bar")

        ConfigToggle {
            skey: "prefs.interface.row.barSpectrum"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.barSpectrum")
            icon: G.chartAreaspline
            key: "barSpectrum"
        }
    }

    SettingsCard {
        icon: G.viewDashboard
        title: I18n.tr("prefs.interface.card.dashboard")

        ConfigField {
            skey: "prefs.interface.row.weatherLocation"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.interface.hint.weatherLocation")
            icon: G.mapMarker
            key: "weatherLocation"
            placeholder: I18n.tr("prefs.interface.autoLocation")
        }
        ConfigToggle {
            skey: "prefs.interface.row.showMonthTitle"
            title: I18n.tr(skey)
            icon: G.calendar
            key: "showMonthTitle"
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
