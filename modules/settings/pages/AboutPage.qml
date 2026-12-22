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

    title: I18n.tr("prefs.page.about")

    property var info: ({})

    Process {
        running: true
        command: ["sh", "-c", "echo \"kernel=$(uname -r)\"; " + "echo \"host=$(cat /etc/hostname 2>/dev/null || uname -n)\"; " + "echo \"cpu=$(sed -n 's/^model name\\s*: //p' /proc/cpuinfo | head -n1)\"; " + "echo \"cores=$(nproc)\"; " + "lspci -mm 2>/dev/null | grep -iE 'VGA|3D' | awk -F'\"' '{print \"gpu=\" $4 \"|\" $6}'; " + "echo \"hyprland=$(hyprctl version -j 2>/dev/null | sed -n 's/.*\"tag\": *\"\\([^\"]*\\)\".*/\\1/p' | head -n1)\"; " + "echo \"quickshell=$(qs --version 2>/dev/null | awk '{print $2}' | head -n1)\"; " + "echo \"kasumi=$(git -C \"$1\" describe --tags --always 2>/dev/null)\"; " + "echo \"branch=$(git -C \"$1\" rev-parse --abbrev-ref HEAD 2>/dev/null)\"", "sh", Quickshell.shellDir]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = {
                    gpu: []
                };
                for (const l of text.split("\n")) {
                    const i = l.indexOf("=");
                    if (i < 0)
                        continue;
                    const k = l.substring(0, i), v = l.substring(i + 1).trim();
                    if (k === "gpu") {
                        // "Advanced Micro Devices, Inc. [AMD/ATI]|Rembrandt [Radeon 660M / 680M]" → "AMD Radeon 660M / 680M"
                        const [vendor, dev] = v.split("|");
                        const name = (dev.match(/\[(.+)\]/) || [])[1] || dev;
                        const brand = /nvidia/i.test(vendor) ? "NVIDIA" : (/amd|advanced micro/i.test(vendor) ? "AMD" : (/intel/i.test(vendor) ? "Intel" : vendor.split(" ")[0]));
                        out.gpu.push(name.startsWith(brand) ? name : brand + " " + name);
                    } else
                        out[k] = v;
                }
                page.info = out;
            }
        }
    }

    SettingsCard {
        RowLayout {
            Layout.fillWidth: true
            Layout.margins: 8
            spacing: 18

            Rectangle {
                Layout.preferredWidth: 72
                Layout.preferredHeight: 72
                radius: 22
                color: Theme.tonal

                StyledText {
                    anchors.centerIn: parent
                    text: HostInfo.osIcon
                    color: Theme.accent
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 38
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                StyledText {
                    text: page.info.host || HostInfo.userName
                    font.pixelSize: 24
                    font.weight: Theme.fontWeightBold
                }
                StyledText {
                    text: HostInfo.osName + " · " + HostInfo.wmName
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 1
                }
                StyledText {
                    text: I18n.tr("prefs.about.uptime", {
                        time: HostInfo.uptimeText
                    })
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 2
                }
            }
        }
    }

    SettingsCard {
        icon: G.laptop
        title: I18n.tr("prefs.about.card.hardware")
        spacing: 0

        Repeater {
            model: [
                {
                    icon: G.chip,
                    key: "prefs.about.cpu",
                    value: (page.info.cpu || "—") + (page.info.cores ? "  ·  " + I18n.tr("prefs.about.threads", {
                            n: page.info.cores
                        }) : "")
                },
                {
                    icon: G.monitor,
                    key: "prefs.about.gpu",
                    value: (page.info.gpu || []).join("\n") || "—"
                },
                {
                    icon: G.memory,
                    key: "prefs.about.memory",
                    value: SystemStats.ramTotal.toFixed(1) + " " + I18n.tr("units.gb")
                },
                {
                    icon: G.harddisk,
                    key: "prefs.about.disk",
                    value: SystemStats.diskUsed.toFixed(0) + " / " + SystemStats.diskTotal.toFixed(0) + " " + I18n.tr("units.gb")
                },
                {
                    icon: G.cog,
                    key: "prefs.about.kernel",
                    value: page.info.kernel || "—"
                }
            ]

            delegate: SettingRow {
                required property var modelData
                title: I18n.tr(modelData.key)
                icon: modelData.icon

                StyledText {
                    Layout.maximumWidth: 460
                    text: modelData.value
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 2
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                }
            }
        }
    }

    SettingsCard {
        icon: G.creation
        title: I18n.tr("prefs.about.card.software")
        spacing: 0

        Repeater {
            model: [
                {
                    icon: G.creation,
                    title: "kasumi",
                    value: (page.info.kasumi || "—") + (page.info.branch ? "  ·  " + page.info.branch : "")
                },
                {
                    icon: G.windowMaximize,
                    title: "Hyprland",
                    value: page.info.hyprland || "—"
                },
                {
                    icon: G.layers,
                    title: "Quickshell",
                    value: page.info.quickshell || "—"
                }
            ]

            delegate: SettingRow {
                required property var modelData
                title: modelData.title
                icon: modelData.icon

                StyledText {
                    text: modelData.value
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 2
                }
            }
        }
    }

    SettingsCard {
        icon: G.folder
        title: I18n.tr("prefs.about.card.files")

        SettingRow {
            skey: "prefs.about.row.config"
            title: I18n.tr(skey)
            description: Config.contract(Config.userFile)
            icon: G.pencil

            PillButton {
                text: I18n.tr("prefs.about.open")
                onClicked: Qt.openUrlExternally("file://" + Config.userFile)
            }
        }
        SettingRow {
            skey: "prefs.about.row.folder"
            title: I18n.tr(skey)
            description: Config.contract(Quickshell.shellDir)
            icon: G.folder

            PillButton {
                text: I18n.tr("prefs.about.open")
                onClicked: Qt.openUrlExternally("file://" + Quickshell.shellDir)
            }
        }
        SettingRow {
            skey: "prefs.about.row.restart"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.about.hint.restart")
            icon: G.restart

            PillButton {
                icon: G.restart
                text: I18n.tr("prefs.about.restart")
                onClicked: Quickshell.reload(true)
            }
        }
        SettingRow {
            skey: "prefs.about.row.github"
            title: I18n.tr(skey)
            description: "github.com/Sam1624/kasumi"
            icon: G.github

            PillButton {
                text: I18n.tr("prefs.about.open")
                onClicked: Qt.openUrlExternally("https://github.com/Sam1624/kasumi")
            }
        }
    }
}
