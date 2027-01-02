import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G
import "../../desktop/widgets.js" as W

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.widgets")
    subtitle: I18n.tr("prefs.widgets.subtitle")

    // The widgets by kind, a card each; one left out of these lands in the
    // last card
    readonly property var kinds: {
        const k = [
            {
                id: "clock",
                icon: G.clockOutline,
                ids: ["bigClock", "clock", "analogClock", "greeting", "calendar", "countdown", "progress", "sky"]
            },
            {
                id: "system",
                icon: G.chip,
                ids: ["stats", "bars", "network", "battery", "fetch"]
            },
            {
                id: "music",
                icon: G.headphones,
                ids: ["music", "lyrics", "visualizer"]
            },
            {
                id: "tools",
                icon: G.formatListBulleted,
                ids: ["todo", "note", "weather", "pomodoro", "photo"]
            }
        ];
        const known = [].concat(...k.map(g => g.ids));
        k[k.length - 1].ids = k[k.length - 1].ids.concat(W.all.filter(w => known.indexOf(w.id) < 0).map(w => w.id));
        return k;
    }

    readonly property var glyphs: ({
            bigClock: G.clockOutline,
            clock: G.formatText,
            analogClock: G.timerOutline,
            greeting: G.handWave,
            stats: G.gauge,
            bars: G.speedometer,
            network: G.swapVertical,
            battery: G.battery,
            music: G.headphones,
            lyrics: G.messageBadge,
            visualizer: G.signalBars,
            todo: G.formatListBulleted,
            note: G.noteText,
            countdown: G.timerSand,
            weather: G.whiteBalanceSunny,
            sky: G.weatherSunsetUp,
            calendar: G.calendar,
            progress: G.chartAreaspline,
            pomodoro: G.coffee,
            photo: G.imageMultiple,
            fetch: G.console
        })

    // Size of a widget, kept with its spot: [x, y, scale]
    function scaleOf(w) {
        const v = Persist.get("desktopWidgets", ({}))[w.id];
        return v && v[2] ? v[2] : 1;
    }
    function setScale(w, sc) {
        const all = Object.assign({}, Persist.get("desktopWidgets", ({})));
        const v = all[w.id] ? all[w.id].slice(0, 2) : [w.spot[0], w.spot[1]];
        if (Math.abs(sc - 1) > 0.001)
            v.push(sc);
        all[w.id] = v;
        Persist.set("desktopWidgets", all);
    }

    SettingsCard {
        icon: G.viewQuilt
        title: I18n.tr("prefs.widgets.card.desktop")

        ConfigToggle {
            skey: "prefs.widgets.row.enabled"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.widgets.hint.enabled")
            icon: G.viewQuilt
            key: "desktopWidgets"
        }
        SettingRow {
            skey: "prefs.widgets.row.resetLayout"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.widgets.hint.resetLayout")
            icon: G.restore
            enabled: Config.desktopWidgets

            PillButton {
                text: I18n.tr("prefs.widgets.reset")
                onClicked: Persist.set("desktopWidgets", {})
            }
        }
    }

    Repeater {
        model: page.kinds

        SettingsCard {
            id: kindCard
            required property var modelData
            icon: modelData.icon
            title: I18n.tr("prefs.widgets.card." + modelData.id)

            Repeater {
                model: W.all.filter(w => kindCard.modelData.ids.indexOf(w.id) >= 0).sort((a, b) => kindCard.modelData.ids.indexOf(a.id) - kindCard.modelData.ids.indexOf(b.id))

                ColumnLayout {
                    id: entry

                    required property var modelData
                    readonly property var w: modelData
                    readonly property var values: W.values(w, Config.widgetOptions)
                    readonly property var stored: Config.widgetOptions[w.id] || ({})
                    property bool open: false

                    Layout.fillWidth: true
                    spacing: 2
                    enabled: Config.desktopWidgets

                    ConfigToggle {
                        Layout.fillWidth: true
                        skey: "prefs.widgets.row." + entry.w.id
                        title: I18n.tr(skey)
                        description: I18n.tr("prefs.widgets.hint." + entry.w.id)
                        icon: page.glyphs[entry.w.id]
                        key: entry.w.key
                        // A right click on the widget opens its options here
                        onLitChanged: if (lit)
                            entry.open = true
                        Component.onCompleted: if (lit)
                            entry.open = true

                        IconButton {
                            size: 30
                            iconSize: 16
                            icon: entry.open ? G.chevronUp : G.chevronDown
                            idleColor: "transparent"
                            active: entry.open
                            onClicked: entry.open = !entry.open
                        }
                    }

                    // Options, indented under the widget
                    ColumnLayout {
                        visible: entry.open
                        Layout.fillWidth: true
                        Layout.leftMargin: 46
                        Layout.bottomMargin: 6
                        spacing: 0

                        SettingRow {
                            title: I18n.tr("prefs.widgets.opt.size")
                            icon: G.resize
                            modified: page.scaleOf(entry.w) !== 1
                            onResetRequested: page.setScale(entry.w, 1)

                            ValueSlider {
                                from: W.minScale * 100
                                to: W.maxScale * 100
                                stepSize: 5
                                unit: "%"
                                value: page.scaleOf(entry.w) * 100
                                onCommitted: v => page.setScale(entry.w, v / 100)
                            }
                        }

                        Repeater {
                            model: W.optionsOf(entry.w)

                            SettingRow {
                                id: opt

                                required property var modelData
                                readonly property var o: modelData
                                readonly property var value: entry.values[o.name]

                                function apply(v) {
                                    Config.set("widgetOptions", W.withValue(entry.w, Config.widgetOptions, o.name, v));
                                }

                                title: I18n.tr("prefs.widgets.opt." + o.name)
                                modified: entry.stored[o.name] !== undefined
                                onResetRequested: apply(o.def)

                                Toggle {
                                    visible: opt.o.type === "bool"
                                    checked: opt.value === true
                                    onToggled: next => opt.apply(next)
                                }
                                Choice {
                                    visible: opt.o.type === "choice"
                                    options: (opt.o.choices || []).map(c => ({
                                                value: c,
                                                label: I18n.tr("prefs.widgets.choice." + c)
                                            }))
                                    value: opt.value
                                    onPicked: v => opt.apply(v)
                                }
                                ValueSlider {
                                    visible: opt.o.type === "range"
                                    from: opt.o.from || 0
                                    to: opt.o.to || 1
                                    stepSize: opt.o.step || 1
                                    unit: opt.o.unit ? " " + I18n.tr("prefs.widgets.unit." + opt.o.unit) : ""
                                    value: Number(opt.value) || 0
                                    onCommitted: v => opt.apply(Math.round(v))
                                }
                                InputField {
                                    visible: opt.o.type === "text"
                                    implicitWidth: 230
                                    text: opt.o.type === "text" ? String(opt.value || "") : ""
                                    placeholder: opt.o.type === "text" ? I18n.tr("prefs.widgets.placeholder." + opt.o.name) : ""
                                    onCommitted: t => opt.apply(t.trim())
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
