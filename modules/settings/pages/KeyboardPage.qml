import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.keyboard")
    subtitle: I18n.tr("prefs.keyboard.subtitle")

    // [{ value: "us", label: "English (US)" }] from the XKB rules
    property var allLayouts: []
    readonly property var names: allLayouts.reduce((m, l) => {
        m[l.value] = l.label;
        return m;
    }, {})

    readonly property var layouts: String(HyprSettings.value("input:kb_layout", "us")).split(",").map(s => s.trim()).filter(s => s !== "")
    readonly property var variants: {
        const v = String(HyprSettings.value("input:kb_variant", "")).split(",").map(s => s.trim());
        return layouts.map((l, i) => v[i] || "");
    }
    readonly property var xkbOptions: String(HyprSettings.value("input:kb_options", "")).split(",").map(s => s.trim()).filter(s => s !== "")

    function saveLayouts(list, vars) {
        HyprSettings.set("input:kb_layout", list.join(","));
        // Variants are positional: keep the list aligned with the layouts
        const v = vars.some(x => x !== "") ? vars.join(",") : "";
        if (v !== String(HyprSettings.value("input:kb_variant", "")))
            HyprSettings.set("input:kb_variant", v);
    }

    function moveLayout(i, d) {
        const j = i + d;
        if (j < 0 || j >= layouts.length)
            return;
        const l = layouts.slice(), v = variants.slice();
        [l[i], l[j]] = [l[j], l[i]];
        [v[i], v[j]] = [v[j], v[i]];
        saveLayouts(l, v);
    }

    function removeLayout(i) {
        const l = layouts.slice(), v = variants.slice();
        l.splice(i, 1);
        v.splice(i, 1);
        saveLayouts(l, v);
    }

    function addLayout(code) {
        if (layouts.indexOf(code) >= 0)
            return;
        saveLayouts(layouts.concat([code]), variants.concat([""]));
    }

    // Replace the options that start with `prefix` by `value` ("" = none)
    function setOption(prefix, value) {
        const rest = xkbOptions.filter(o => !o.startsWith(prefix));
        if (value !== "")
            rest.push(value);
        HyprSettings.set("input:kb_options", rest.join(","));
    }

    function optionOf(prefixes) {
        return xkbOptions.find(o => prefixes.some(p => o.startsWith(p))) || "";
    }

    Watch {
        target: HyprSettings
        when: page.active
    }

    Process {
        running: true
        command: ["sh", "-c", "sed -n '/^! layout/,/^$/p' /usr/share/X11/xkb/rules/evdev.lst | tail -n +2"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = [];
                for (const l of text.split("\n")) {
                    const m = l.match(/^\s+(\S+)\s+(.+)$/);
                    if (m)
                        out.push({
                            value: m[1],
                            label: m[2].trim(),
                            detail: m[1]
                        });
                }
                out.sort((a, b) => a.label.localeCompare(b.label));
                page.allLayouts = out;
            }
        }
    }

    HyprError {}

    SettingsCard {
        icon: G.translate
        title: I18n.tr("prefs.keyboard.card.layouts")
        trailing: I18n.tr("prefs.keyboard.current", {
            name: KeyboardLayout.fullName || KeyboardLayout.layout
        })
        spacing: 3
        labelActions: [
            PillButton {
                visible: HyprSettings.isSet("input:kb_layout")
                icon: G.restore
                onClicked: {
                    HyprSettings.reset("input:kb_layout");
                    HyprSettings.reset("input:kb_variant");
                }
            }
        ]

        Repeater {
            model: page.layouts

            delegate: Rectangle {
                id: lay
                required property string modelData
                required property int index

                Layout.fillWidth: true
                implicitHeight: 50
                radius: Theme.innerRadius
                color: lay.index === 0 ? Theme.tonal : Qt.alpha(Theme.text, 0.03)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 28
                        radius: 8
                        color: Qt.alpha(Theme.text, 0.07)

                        StyledText {
                            anchors.centerIn: parent
                            text: lay.modelData.toUpperCase()
                            color: Theme.accent
                            font.pixelSize: Theme.fontSizeSmall - 2
                            font.weight: Theme.fontWeightBold
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: page.names[lay.modelData] || lay.modelData
                            font.pixelSize: Theme.fontSizeSmall - 1
                            font.weight: Theme.fontWeightMedium
                            elide: Text.ElideRight
                        }
                        StyledText {
                            visible: lay.index === 0 || page.variants[lay.index] !== ""
                            text: (lay.index === 0 ? I18n.tr("prefs.keyboard.default") : "") + (page.variants[lay.index] !== "" ? (lay.index === 0 ? " · " : "") + page.variants[lay.index] : "")
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 4
                        }
                    }
                    IconButton {
                        size: 28
                        iconSize: 14
                        icon: G.arrowUp
                        idleColor: "transparent"
                        enabledBtn: lay.index > 0
                        onClicked: page.moveLayout(lay.index, -1)
                    }
                    IconButton {
                        size: 28
                        iconSize: 14
                        icon: G.arrowDown
                        idleColor: "transparent"
                        enabledBtn: lay.index < page.layouts.length - 1
                        onClicked: page.moveLayout(lay.index, 1)
                    }
                    IconButton {
                        size: 28
                        iconSize: 14
                        icon: G.trash
                        idleColor: "transparent"
                        hoverColor: Qt.alpha(Theme.error, 0.25)
                        enabledBtn: page.layouts.length > 1
                        onClicked: page.removeLayout(lay.index)
                    }
                }
            }
        }

        SettingRow {
            skey: "prefs.keyboard.row.add"
            title: I18n.tr(skey)
            icon: G.plus

            Dropdown {
                preferredWidth: 260
                options: page.allLayouts.filter(l => page.layouts.indexOf(l.value) < 0)
                placeholder: I18n.tr("prefs.keyboard.choose")
                onPicked: v => page.addLayout(v)
            }
        }
    }

    SettingsCard {
        icon: G.keyboardVariant
        title: I18n.tr("prefs.keyboard.card.keys")

        SettingRow {
            skey: "prefs.keyboard.row.switch"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.keyboard.hint.switch")
            icon: G.swapHorizontal

            Dropdown {
                preferredWidth: 220
                value: page.optionOf(["grp:"])
                options: [
                    {
                        value: "",
                        label: I18n.tr("prefs.keyboard.none")
                    },
                    {
                        value: "grp:win_space_toggle",
                        label: "Super + Space"
                    },
                    {
                        value: "grp:alt_shift_toggle",
                        label: "Alt + Shift"
                    },
                    {
                        value: "grp:ctrl_shift_toggle",
                        label: "Ctrl + Shift"
                    },
                    {
                        value: "grp:alt_space_toggle",
                        label: "Alt + Space"
                    },
                    {
                        value: "grp:caps_toggle",
                        label: "Caps Lock"
                    }
                ]
                onPicked: v => page.setOption("grp:", v)
            }
        }
        SettingRow {
            skey: "prefs.keyboard.row.caps"
            title: I18n.tr(skey)
            icon: G.keyboard

            Dropdown {
                preferredWidth: 220
                value: page.optionOf(["caps:", "ctrl:nocaps", "ctrl:swapcaps"])
                options: [
                    {
                        value: "",
                        label: I18n.tr("prefs.keyboard.capsNormal")
                    },
                    {
                        value: "caps:escape",
                        label: I18n.tr("prefs.keyboard.capsEscape")
                    },
                    {
                        value: "caps:swapescape",
                        label: I18n.tr("prefs.keyboard.capsSwap")
                    },
                    {
                        value: "ctrl:nocaps",
                        label: I18n.tr("prefs.keyboard.capsCtrl")
                    },
                    {
                        value: "caps:backspace",
                        label: I18n.tr("prefs.keyboard.capsBackspace")
                    }
                ]
                onPicked: v => {
                    const rest = page.xkbOptions.filter(o => !o.startsWith("caps:") && o !== "ctrl:nocaps" && o !== "ctrl:swapcaps");
                    if (v !== "")
                        rest.push(v);
                    HyprSettings.set("input:kb_options", rest.join(","));
                }
            }
        }
        SettingRow {
            skey: "prefs.keyboard.row.compose"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.keyboard.hint.compose")
            icon: G.formatText

            Toggle {
                checked: page.xkbOptions.indexOf("compose:ralt") >= 0
                onToggled: next => page.setOption("compose:", next ? "compose:ralt" : "")
            }
        }
        HyprToggle {
            skey: "prefs.keyboard.row.numlock"
            title: I18n.tr(skey)
            icon: G.numeric
            option: "input:numlock_by_default"
        }
        // The keybind cheat sheet reads the binds from this file
        ConfigField {
            skey: "prefs.keyboard.row.binds"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.keyboard.hint.binds")
            icon: G.keyboard
            key: "bindsFile"
            isPath: true
            placeholder: I18n.tr("prefs.keyboard.bindsAuto")
        }
    }

    SettingsCard {
        icon: G.timerOutline
        title: I18n.tr("prefs.keyboard.card.repeat")

        HyprSlider {
            skey: "prefs.keyboard.row.repeatRate"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.keyboard.hint.repeatRate")
            icon: G.speedometer
            option: "input:repeat_rate"
            from: 5
            to: 80
            fallback: 25
            unit: " /" + I18n.tr("prefs.unit.sec")
        }
        HyprSlider {
            skey: "prefs.keyboard.row.repeatDelay"
            title: I18n.tr(skey)
            icon: G.timerOutline
            option: "input:repeat_delay"
            from: 150
            to: 1000
            stepSize: 10
            fallback: 600
            unit: " " + I18n.tr("prefs.unit.ms")
        }
        SettingRow {
            skey: "prefs.keyboard.row.test"
            title: I18n.tr(skey)
            icon: G.pencil

            InputField {
                implicitWidth: 260
                placeholder: I18n.tr("prefs.keyboard.testHere")
                liveUpdate: true
            }
        }
    }
}
