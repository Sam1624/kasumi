import QtQuick
import qs.config
import qs.services
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.glass")
    subtitle: I18n.tr("prefs.glass.subtitle")

    function percent(v) {
        return Math.round(v * 100) + "%";
    }

    function signedPercent(v) {
        const p = Math.round(v * 100);
        return (p > 0 ? "+" : "") + p + "%";
    }

    SettingsCard {
        icon: G.blur
        title: I18n.tr("prefs.glass.card.main")

        ConfigToggle {
            skey: "prefs.glass.row.enabled"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.enabled")
            icon: G.blur
            key: "glass"
        }
        ConfigToggle {
            skey: "prefs.glass.row.liveBlur"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.liveBlur")
            icon: G.viewDashboard
            enabled: Config.glass
            key: "glassLiveBlur"
        }
    }

    SettingsCard {
        icon: G.palette
        title: I18n.tr("prefs.glass.card.look")
        enabled: Config.glass

        ConfigSlider {
            skey: "prefs.glass.row.tint"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.tint")
            icon: G.water
            key: "glassTint"
            from: 0.3
            to: 1
            stepSize: 0.01
            format: page.percent
        }
        ConfigSlider {
            skey: "prefs.glass.row.widgetTint"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.widgetTint")
            icon: G.viewQuilt
            key: "glassWidgetTint"
            from: 0.1
            to: 1
            stepSize: 0.01
            format: page.percent
        }
        ConfigSlider {
            skey: "prefs.glass.row.blur"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.blur")
            icon: G.blur
            key: "glassBlur"
            from: 4
            to: 64
            stepSize: 2
            unit: " px"
        }
        ConfigSlider {
            skey: "prefs.glass.row.saturation"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.saturation")
            icon: G.contrastCircle
            key: "glassSaturation"
            from: -1
            to: 1
            stepSize: 0.05
            format: page.signedPercent
        }
        ConfigSlider {
            skey: "prefs.glass.row.brightness"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.brightness")
            icon: G.brightness6
            key: "glassBrightness"
            from: -0.5
            to: 0.5
            stepSize: 0.02
            format: page.signedPercent
        }
        ConfigToggle {
            skey: "prefs.glass.row.highlight"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.highlight")
            icon: G.creation
            key: "glassHighlight"
        }
    }

    SettingsCard {
        icon: G.refresh
        title: I18n.tr("prefs.glass.card.redraw")
        enabled: Config.glass

        ConfigSlider {
            skey: "prefs.glass.row.redrawDelay"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.redrawDelay")
            icon: G.timerOutline
            key: "glassRedrawDelay"
            from: 0
            to: 5
            stepSize: 0.25
            format: v => (v === 0 ? I18n.tr("prefs.glass.now") : v.toFixed(2).replace(/0$/, "").replace(/\.0$/, "") + " " + I18n.tr("prefs.unit.sec"))
        }
        SettingRow {
            skey: "prefs.glass.row.redrawNow"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.glass.hint.redrawNow")
            icon: G.refresh

            PillButton {
                text: I18n.tr("prefs.glass.redraw")
                onClicked: Wallpaper.redraw()
            }
        }
    }
}
