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

    title: I18n.tr("prefs.page.display")

    // Trial of a monitor change: { name, rule, previous }
    property var trial: null
    property int countdown: 0

    function tryRule(name, rule, previous) {
        trial = {
            name: name,
            rule: rule,
            previous: previous
        };
        countdown = 15;
        HyprSettings.previewMonitor(name, rule);
        tick.restart();
    }

    function keep() {
        if (!trial)
            return;
        HyprSettings.keepMonitor(trial.name, trial.rule);
        trial = null;
        tick.stop();
    }

    function revert() {
        if (!trial)
            return;
        HyprSettings.previewMonitor(trial.name, trial.previous);
        trial = null;
        tick.stop();
    }

    // Leaving the page or closing the window must not keep an unconfirmed mode
    Component.onDestruction: revert()

    Timer {
        id: tick
        interval: 1000
        repeat: true
        onTriggered: {
            page.countdown--;
            if (page.countdown <= 0)
                page.revert();
        }
    }

    Watch {
        target: HyprSettings
        when: page.active
    }

    HyprError {}

    // Keep / revert prompt
    Rectangle {
        Layout.fillWidth: true
        visible: page.trial !== null
        implicitHeight: 64
        radius: Theme.cardRadius
        color: Theme.tonal

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 12
            spacing: 10

            StyledText {
                text: G.monitor
                color: Theme.accent
                font.family: Theme.iconFontFamily
                font.pixelSize: 20
            }
            StyledText {
                Layout.fillWidth: true
                text: I18n.tr("prefs.display.keepPrompt", {
                    n: page.countdown
                })
                font.pixelSize: Theme.fontSizeSmall - 1
                font.weight: Theme.fontWeightMedium
                wrapMode: Text.Wrap
            }
            PillButton {
                text: I18n.tr("prefs.display.revert")
                onClicked: page.revert()
            }
            PillButton {
                primary: true
                text: I18n.tr("prefs.display.keep")
                onClicked: page.keep()
            }
        }
    }

    SettingsCard {
        icon: G.brightness6
        title: I18n.tr("prefs.display.card.screen")

        SettingRow {
            skey: "prefs.display.row.brightness"
            title: I18n.tr(skey)
            icon: G.brightness6
            enabled: Backlight.available
            description: Backlight.available ? "" : I18n.tr("prefs.display.noBacklight")

            ValueSlider {
                preferredWidth: 260
                from: 0.01
                to: 1
                stepSize: 0.01
                value: Backlight.brightness
                format: v => Math.round(v * 100) + "%"
                onMoved: v => Backlight.setBrightness(v)
            }
        }
        SettingRow {
            skey: "prefs.display.row.nightLight"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.display.hint.nightLight")
            icon: G.weatherNight

            Toggle {
                checked: NightLight.enabled
                onToggled: NightLight.toggle()
            }
        }
        SettingRow {
            skey: "prefs.display.row.nightTemp"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.display.hint.nightTemp")
            icon: G.whiteBalanceSunny
            modified: Config.isSet("nightTemp")
            onResetRequested: Config.reset("nightTemp")

            ValueSlider {
                preferredWidth: 260
                from: 2000
                to: 6500
                stepSize: 100
                value: Config.nightTemp
                unit: " K"
                onCommitted: v => NightLight.setTemperature(v)
            }
        }
        HyprChoice {
            skey: "prefs.display.row.vrr"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.display.hint.vrr")
            icon: G.speedometer
            option: "misc:vrr"
            fallback: 0
            options: [
                {
                    value: 0,
                    label: I18n.tr("common.off")
                },
                {
                    value: 1,
                    label: I18n.tr("prefs.display.vrrAlways")
                },
                {
                    value: 2,
                    label: I18n.tr("prefs.display.vrrFullscreen")
                }
            ]
        }
    }

    Repeater {
        model: HyprSettings.monitors.filter(m => !m.disabled)

        delegate: MonitorCard {
            required property var modelData
            monitor: modelData
            locked: page.trial !== null && page.trial.name === modelData.name
            onTryRule: (name, rule, previous) => page.tryRule(name, rule, previous)
        }
    }

    SettingsCard {
        icon: G.image
        title: I18n.tr("prefs.display.card.screenshots")

        ConfigField {
            skey: "prefs.display.row.screenshots"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.display.hint.screenshots")
            icon: G.folder
            key: "screenshotDir"
            isPath: true
        }
    }
}
