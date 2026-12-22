import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.mouse")
    subtitle: I18n.tr("prefs.mouse.subtitle")

    Watch {
        target: HyprSettings
        when: page.active
    }

    HyprError {}

    SettingsCard {
        icon: G.mouse
        title: I18n.tr("prefs.mouse.card.pointer")

        HyprSlider {
            skey: "prefs.mouse.row.sensitivity"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.mouse.hint.sensitivity")
            icon: G.speedometer
            option: "input:sensitivity"
            from: -1
            to: 1
            stepSize: 0.05
            decimals: 2
            format: v => (v > 0 ? "+" : "") + v.toFixed(2)
        }
        HyprChoice {
            skey: "prefs.mouse.row.accel"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.mouse.hint.accel")
            icon: G.chartAreaspline
            option: "input:accel_profile"
            fallback: ""
            options: [
                {
                    value: "",
                    label: I18n.tr("prefs.mouse.accelDefault")
                },
                {
                    value: "adaptive",
                    label: I18n.tr("prefs.mouse.accelAdaptive")
                },
                {
                    value: "flat",
                    label: I18n.tr("prefs.mouse.accelFlat")
                }
            ]
        }
        HyprToggle {
            skey: "prefs.mouse.row.natural"
            title: I18n.tr(skey)
            icon: G.swapHorizontal
            option: "input:natural_scroll"
        }
        HyprSlider {
            skey: "prefs.mouse.row.scrollFactor"
            title: I18n.tr(skey)
            icon: G.arrowDown
            option: "input:scroll_factor"
            from: 0.2
            to: 3
            stepSize: 0.1
            decimals: 1
            fallback: 1
            format: v => "×" + v.toFixed(1)
        }
        HyprToggle {
            skey: "prefs.mouse.row.leftHanded"
            title: I18n.tr(skey)
            icon: G.mouse
            option: "input:left_handed"
        }
        HyprChoice {
            skey: "prefs.mouse.row.follow"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.mouse.hint.follow")
            icon: G.cursorDefault
            option: "input:follow_mouse"
            fallback: 1
            options: [
                {
                    value: 0,
                    label: I18n.tr("common.off")
                },
                {
                    value: 1,
                    label: I18n.tr("prefs.mouse.followAlways")
                },
                {
                    value: 2,
                    label: I18n.tr("prefs.mouse.followLoose")
                }
            ]
        }
        HyprToggle {
            skey: "prefs.mouse.row.hideOnType"
            title: I18n.tr(skey)
            icon: G.keyboard
            option: "cursor:hide_on_key_press"
        }
        HyprSlider {
            skey: "prefs.mouse.row.hideIdle"
            title: I18n.tr(skey)
            icon: G.timerOutline
            option: "cursor:inactive_timeout"
            from: 0
            to: 30
            format: v => v > 0 ? v + " " + I18n.tr("prefs.unit.sec") : I18n.tr("common.off")
        }
    }

    SettingsCard {
        icon: G.gestureTap
        title: I18n.tr("prefs.mouse.card.touchpad")

        HyprToggle {
            skey: "prefs.mouse.row.tap"
            title: I18n.tr(skey)
            icon: G.gestureTap
            option: "input:touchpad:tap-to-click"
            fallback: true
        }
        HyprToggle {
            skey: "prefs.mouse.row.tpNatural"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.mouse.hint.tpNatural")
            icon: G.gestureSwipe
            option: "input:touchpad:natural_scroll"
        }
        HyprToggle {
            skey: "prefs.mouse.row.dwt"
            title: I18n.tr(skey)
            icon: G.keyboard
            option: "input:touchpad:disable_while_typing"
            fallback: true
        }
        HyprChoice {
            skey: "prefs.mouse.row.clickMethod"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.mouse.hint.clickMethod")
            icon: G.gestureTwoTap
            option: "input:touchpad:clickfinger_behavior"
            fallback: false
            options: [
                {
                    value: false,
                    label: I18n.tr("prefs.mouse.clickAreas")
                },
                {
                    value: true,
                    label: I18n.tr("prefs.mouse.clickFingers")
                }
            ]
        }
        HyprToggle {
            skey: "prefs.mouse.row.dragLock"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.mouse.hint.dragLock")
            icon: G.gestureTap
            option: "input:touchpad:drag_lock"
        }
        HyprSlider {
            skey: "prefs.mouse.row.tpScroll"
            title: I18n.tr(skey)
            icon: G.arrowDown
            option: "input:touchpad:scroll_factor"
            from: 0.2
            to: 3
            stepSize: 0.1
            decimals: 1
            fallback: 1
            format: v => "×" + v.toFixed(1)
        }
    }
}
