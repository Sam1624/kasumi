import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.notifications")

    readonly property var apps: {
        const counts = {};
        for (const n of Notifications.list) {
            const a = n.appName || "?";
            counts[a] = (counts[a] || 0) + 1;
        }
        return Object.keys(counts).sort((a, b) => counts[b] - counts[a]).map(a => ({
                    name: a,
                    count: counts[a]
                }));
    }

    SettingsCard {
        icon: G.bell
        title: I18n.tr("prefs.notifications.card.behaviour")

        SettingRow {
            skey: "prefs.notifications.row.dnd"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.notifications.hint.dnd")
            icon: G.bellOff

            Toggle {
                checked: Notifications.dnd
                onToggled: Notifications.toggleDnd()
            }
        }
        ConfigSlider {
            skey: "prefs.notifications.row.timeout"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.notifications.hint.timeout")
            icon: G.timerOutline
            key: "toastTimeout"
            from: 2000
            to: 15000
            stepSize: 500
            format: v => (v / 1000).toFixed(1) + " " + I18n.tr("prefs.unit.sec")
        }
        SettingRow {
            skey: "prefs.notifications.row.test"
            title: I18n.tr(skey)
            icon: G.messageBadge

            PillButton {
                icon: G.bell
                text: I18n.tr("prefs.notifications.send")
                onClicked: Quickshell.execDetached(["notify-send", "-a", "kasumi", "-i", "preferences-system", I18n.tr("prefs.notifications.testTitle"), I18n.tr("prefs.notifications.testBody")])
            }
        }
    }

    SettingsCard {
        icon: G.trayFull
        title: I18n.tr("prefs.notifications.card.history")
        trailing: I18n.tr("notifications.count", {
            n: Notifications.count
        })
        labelActions: [
            PillButton {
                visible: Notifications.count > 0
                icon: G.trash
                text: I18n.tr("prefs.notifications.clear")
                danger: true
                onClicked: Notifications.clearAll()
            }
        ]

        Repeater {
            model: page.apps

            delegate: SettingRow {
                required property var modelData
                title: modelData.name
                icon: G.application

                StyledText {
                    text: String(parent ? modelData.count : "")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 1
                }
            }
        }

        StyledText {
            Layout.leftMargin: 8
            visible: Notifications.count === 0
            text: I18n.tr("prefs.notifications.empty")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
        }
    }
}
