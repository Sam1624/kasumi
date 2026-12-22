import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.theme
import qs.state
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.power")

    property string armed: ""

    function session(id) {
        if (Session.isDangerous(id) && armed !== id) {
            armed = id;
            disarm.restart();
            return;
        }
        armed = "";
        Session.run(id);
    }

    Timer {
        id: disarm
        interval: 3000
        onTriggered: page.armed = ""
    }

    // Battery overview
    SettingsCard {
        visible: BatteryInfo.available
        icon: BatteryInfo.icon
        title: I18n.tr("prefs.power.card.battery")
        trailing: BatteryInfo.statusText

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 4
            Layout.bottomMargin: 4
            spacing: 22

            ArcRing {
                Layout.preferredWidth: 120
                Layout.preferredHeight: 120
                thickness: 9
                value: BatteryInfo.percent / 100
                color: BatteryInfo.low ? Theme.error : (BatteryInfo.charging ? Theme.success : Theme.accent)

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 0

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: BatteryInfo.percent + "%"
                        font.pixelSize: 24
                        font.weight: Theme.fontWeightBold
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: BatteryInfo.charging ? G.lightningBolt : BatteryInfo.icon
                        color: Theme.subtext
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 14
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                rowSpacing: 14
                columnSpacing: 18

                Repeater {
                    model: [
                        {
                            label: I18n.tr(BatteryInfo.charging ? "prefs.power.untilFull" : "prefs.power.timeLeft"),
                            value: BatteryInfo.timeText || "—"
                        },
                        {
                            label: I18n.tr(BatteryInfo.charging ? "prefs.power.chargeRate" : "prefs.power.drain"),
                            value: BatteryInfo.powerW > 0 ? BatteryInfo.powerW.toFixed(1) + " " + I18n.tr("prefs.unit.w") : "—"
                        },
                        {
                            label: I18n.tr("prefs.power.health"),
                            value: BatteryInfo.health >= 0 ? BatteryInfo.health + "%" : "—"
                        },
                        {
                            label: I18n.tr("prefs.power.energy"),
                            value: BatteryInfo.energyFull > 0 ? BatteryInfo.energyNow.toFixed(1) + " / " + BatteryInfo.energyFull.toFixed(1) + " " + I18n.tr("prefs.unit.wh") : "—"
                        },
                        {
                            label: I18n.tr("prefs.power.design"),
                            value: BatteryInfo.energyDesign > 0 ? BatteryInfo.energyDesign.toFixed(1) + " " + I18n.tr("prefs.unit.wh") : "—"
                        },
                        {
                            label: I18n.tr("prefs.power.cycles"),
                            value: BatteryInfo.cycles >= 0 ? String(BatteryInfo.cycles) : "—"
                        }
                    ]

                    delegate: ColumnLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 2

                        StyledText {
                            text: modelData.label
                            color: Theme.subtext
                            font.pixelSize: Theme.labelSize
                            font.weight: Theme.fontWeightBold
                            font.capitalization: Font.AllUppercase
                            font.letterSpacing: 1.0
                        }
                        StyledText {
                            text: modelData.value
                            font.pixelSize: Theme.fontSizeLarge
                            font.weight: Theme.fontWeightMedium
                        }
                    }
                }
            }
        }
    }

    SettingsCard {
        icon: G.speedometer
        title: I18n.tr("prefs.power.card.mode")

        SettingRow {
            skey: "prefs.power.row.profile"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.power.hint.profile")
            icon: G.leaf
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            Layout.bottomMargin: 4
            spacing: 8

            ProfileButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                icon: G.leaf
                label: I18n.tr("settings.power.saver")
                active: PowerProfiles.profile === PowerProfile.PowerSaver
                onClicked: PowerProfiles.profile = PowerProfile.PowerSaver
            }
            ProfileButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                icon: G.scaleBalance
                label: I18n.tr("settings.power.balanced")
                active: PowerProfiles.profile === PowerProfile.Balanced
                onClicked: PowerProfiles.profile = PowerProfile.Balanced
            }
            ProfileButton {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                visible: PowerProfiles.hasPerformanceProfile
                icon: G.rocketLaunch
                label: I18n.tr("settings.power.performance")
                active: PowerProfiles.profile === PowerProfile.Performance
                onClicked: PowerProfiles.profile = PowerProfile.Performance
            }
        }

        SettingRow {
            skey: "prefs.power.row.caffeine"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.power.hint.caffeine")
            icon: G.coffee

            Toggle {
                checked: Caffeine.enabled
                onToggled: Caffeine.toggle()
            }
        }
    }

    SettingsCard {
        icon: G.powerPlug
        title: I18n.tr("prefs.power.card.session")

        SettingRow {
            skey: "prefs.power.row.session"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.power.hint.session")
            icon: G.powerPlug
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            Layout.bottomMargin: 4
            spacing: 8

            Repeater {
                model: [
                    {
                        id: "lock",
                        icon: G.lock,
                        key: "settings.action.lockShort"
                    },
                    {
                        id: "sleep",
                        icon: G.powerSleep,
                        key: "session.sleep"
                    },
                    {
                        id: "logout",
                        icon: G.logout,
                        key: "session.logout"
                    },
                    {
                        id: "reboot",
                        icon: G.restart,
                        key: "session.reboot"
                    },
                    {
                        id: "poweroff",
                        icon: G.power,
                        key: "session.poweroff"
                    }
                ]

                delegate: ProfileButton {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    icon: modelData.icon
                    label: page.armed === modelData.id ? I18n.tr("common.confirm") : I18n.tr(modelData.key)
                    active: page.armed === modelData.id
                    onClicked: page.session(modelData.id)
                }
            }
        }
    }
}
