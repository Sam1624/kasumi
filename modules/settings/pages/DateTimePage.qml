import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.datetime")

    property string timezone: ""
    property bool ntp: false
    property bool ntpSynced: false
    property var zones: []
    property string systemLocale: ""

    function refresh() {
        if (!statusProc.running)
            statusProc.running = true;
    }

    onActiveChanged: if (active)
        refresh()

    Process {
        id: statusProc
        running: true
        command: ["sh", "-c", "timedatectl show -p Timezone -p NTP -p NTPSynchronized; localectl status | sed -n 's/.*LANG=//p' | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const l of text.split("\n")) {
                    const [k, v] = [l.split("=")[0], l.substring(l.indexOf("=") + 1)];
                    if (k === "Timezone")
                        page.timezone = v;
                    else if (k === "NTP")
                        page.ntp = v === "yes";
                    else if (k === "NTPSynchronized")
                        page.ntpSynced = v === "yes";
                    else if (l.trim() !== "")
                        page.systemLocale = l.trim();
                }
            }
        }
    }

    Process {
        running: true
        command: ["timedatectl", "list-timezones"]
        stdout: StdioCollector {
            onStreamFinished: page.zones = text.trim().split("\n").map(z => ({
                        value: z,
                        label: z.replace(/_/g, " ")
                    }))
        }
    }

    // timedatectl asks polkit, so the change may wait for a password prompt
    Process {
        id: setProc
        onExited: page.refresh()
    }

    function run(args) {
        setProc.command = args;
        setProc.running = true;
    }

    SettingsCard {
        RowLayout {
            Layout.fillWidth: true
            Layout.margins: 8
            spacing: 18

            StyledText {
                text: Time.format(Config.clock24h ? "HH:mm" : "h:mm")
                font.pixelSize: 52
                font.weight: Theme.fontWeightBold
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                StyledText {
                    text: I18n.date(Time.now, "dddd, d MMMM yyyy")
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Theme.fontWeightMedium
                }
                StyledText {
                    text: page.timezone + (page.ntpSynced ? "  ·  " + I18n.tr("prefs.datetime.synced") : "")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 2
                }
            }
        }
    }

    SettingsCard {
        icon: G.earth
        title: I18n.tr("prefs.datetime.card.time")

        SettingRow {
            skey: "prefs.datetime.row.timezone"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.datetime.hint.timezone")
            icon: G.earth

            Dropdown {
                preferredWidth: 260
                options: page.zones
                value: page.timezone
                onPicked: v => page.run(["timedatectl", "set-timezone", v])
            }
        }
        SettingRow {
            skey: "prefs.datetime.row.ntp"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.datetime.hint.ntp")
            icon: G.sync

            Toggle {
                checked: page.ntp
                onToggled: next => page.run(["timedatectl", "set-ntp", next ? "true" : "false"])
            }
        }
        ConfigToggle {
            skey: "prefs.datetime.row.clock24h"
            title: I18n.tr(skey)
            icon: G.clockOutline
            key: "clock24h"
        }
        ConfigToggle {
            skey: "prefs.datetime.row.clockSeconds"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.datetime.hint.clockSeconds")
            icon: G.timerOutline
            key: "clockSeconds"
        }
    }

    SettingsCard {
        icon: G.translate
        title: I18n.tr("prefs.datetime.card.language")

        SettingRow {
            skey: "prefs.datetime.row.language"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.datetime.hint.language")
            icon: G.translate

            Choice {
                options: [
                    {
                        value: "",
                        label: I18n.tr("prefs.datetime.system")
                    }
                ].concat(I18n.languages.map(l => ({
                            value: l.code,
                            label: l.name
                        })))
                value: Persist.get("language", Config.language || "")
                onPicked: v => I18n.setLanguage(v)
            }
        }
        SettingRow {
            skey: "prefs.datetime.row.locale"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.datetime.hint.locale")
            icon: G.earth

            StyledText {
                text: page.systemLocale || "—"
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 1
            }
        }
    }
}
