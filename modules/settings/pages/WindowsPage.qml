import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.windows")
    subtitle: I18n.tr("prefs.windows.subtitle", {
        file: Config.contract(Config.hyprOverridesFile)
    })

    Watch {
        target: HyprSettings
        when: page.active
    }

    HyprError {}

    SettingsCard {
        icon: G.borderAll
        title: I18n.tr("prefs.windows.card.layout")

        HyprChoice {
            skey: "prefs.windows.row.layout"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.windows.hint.layout")
            icon: G.viewQuilt
            option: "general:layout"
            fallback: "dwindle"
            options: [
                {
                    value: "dwindle",
                    label: "dwindle"
                },
                {
                    value: "master",
                    label: "master"
                },
                {
                    value: "scrolling",
                    label: "scrolling"
                }
            ]
        }
        HyprSlider {
            skey: "prefs.windows.row.gapsIn"
            title: I18n.tr(skey)
            icon: G.arrowExpandAll
            option: "general:gaps_in"
            to: 30
            unit: " px"
        }
        HyprSlider {
            skey: "prefs.windows.row.gapsOut"
            title: I18n.tr(skey)
            icon: G.arrowExpandAll
            option: "general:gaps_out"
            to: 40
            unit: " px"
        }
        HyprSlider {
            skey: "prefs.windows.row.border"
            title: I18n.tr(skey)
            icon: G.borderAll
            option: "general:border_size"
            to: 8
            unit: " px"
        }
        HyprSlider {
            skey: "prefs.windows.row.rounding"
            title: I18n.tr(skey)
            icon: G.roundedCorner
            option: "decoration:rounding"
            to: 30
            unit: " px"
        }
        HyprToggle {
            skey: "prefs.windows.row.resizeOnBorder"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.windows.hint.resizeOnBorder")
            icon: G.cursorDefault
            option: "general:resize_on_border"
        }
    }

    SettingsCard {
        icon: G.blur
        title: I18n.tr("prefs.windows.card.effects")

        HyprToggle {
            skey: "prefs.windows.row.blur"
            title: I18n.tr(skey)
            icon: G.blur
            option: "decoration:blur:enabled"
        }
        HyprSlider {
            skey: "prefs.windows.row.blurSize"
            title: I18n.tr(skey)
            icon: G.blur
            enabled: !!HyprSettings.value("decoration:blur:enabled", false)
            option: "decoration:blur:size"
            from: 1
            to: 20
        }
        HyprSlider {
            skey: "prefs.windows.row.blurPasses"
            title: I18n.tr(skey)
            icon: G.layers
            enabled: !!HyprSettings.value("decoration:blur:enabled", false)
            option: "decoration:blur:passes"
            from: 1
            to: 6
        }
        HyprToggle {
            skey: "prefs.windows.row.shadow"
            title: I18n.tr(skey)
            icon: G.textureBox
            option: "decoration:shadow:enabled"
        }
        HyprSlider {
            skey: "prefs.windows.row.activeOpacity"
            title: I18n.tr(skey)
            icon: G.eye
            option: "decoration:active_opacity"
            from: 0.5
            to: 1
            stepSize: 0.01
            decimals: 2
            fallback: 1
            format: v => Math.round(v * 100) + "%"
        }
        HyprSlider {
            skey: "prefs.windows.row.inactiveOpacity"
            title: I18n.tr(skey)
            icon: G.eye
            option: "decoration:inactive_opacity"
            from: 0.5
            to: 1
            stepSize: 0.01
            decimals: 2
            fallback: 1
            format: v => Math.round(v * 100) + "%"
        }
        HyprToggle {
            skey: "prefs.windows.row.dimInactive"
            title: I18n.tr(skey)
            icon: G.weatherNight
            option: "decoration:dim_inactive"
        }
        HyprToggle {
            skey: "prefs.windows.row.animations"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.windows.hint.animations")
            icon: G.animation
            option: "animations:enabled"
            fallback: true
        }
    }
}
