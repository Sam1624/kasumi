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

    title: I18n.tr("prefs.page.lock")
    subtitle: I18n.tr("prefs.lock.subtitle")

    SettingsCard {
        icon: G.lock
        title: I18n.tr("prefs.lock.card.lock")

        ConfigToggle {
            skey: "prefs.lock.row.builtin"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.builtin")
            icon: G.lock
            key: "useBuiltinLock"
        }
        SettingRow {
            skey: "prefs.lock.row.command"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.command")
            icon: G.console
            enabled: !Config.useBuiltinLock
            modified: Config.isSet("lockCommand")
            onResetRequested: Config.reset("lockCommand")

            InputField {
                implicitWidth: 240
                text: (Config.lockCommand || []).join(" ")
                onCommitted: t => Config.set("lockCommand", t.trim().split(/\s+/).filter(s => s !== ""))
            }
        }
        ConfigField {
            skey: "prefs.lock.row.pam"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.pam")
            icon: G.shieldCheck
            enabled: Config.useBuiltinLock
            key: "lockPamConfig"
            fieldWidth: 160
        }
        ImagePathRow {
            skey: "prefs.lock.row.wallpaper"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.wallpaper")
            icon: G.image
            key: "lockWallpaper"
            folder: Config.wallpaperDir
        }
        SettingRow {
            skey: "prefs.lock.row.lockNow"
            title: I18n.tr(skey)
            icon: G.lock

            PillButton {
                icon: G.lock
                text: I18n.tr("prefs.lock.lockNow")
                onClicked: Session.run("lock")
            }
        }
    }

    SettingsCard {
        icon: G.folder
        title: I18n.tr("prefs.lock.card.files")

        ConfigField {
            skey: "prefs.lock.row.screenshots"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.screenshots")
            icon: G.image
            key: "screenshotDir"
            isPath: true
        }
        ConfigField {
            skey: "prefs.lock.row.todoTxt"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.todoTxt")
            icon: G.formatListBulleted
            key: "todoTxtPath"
            isPath: true
            placeholder: I18n.tr("common.off")
        }
        ConfigField {
            skey: "prefs.lock.row.binds"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.binds")
            icon: G.keyboard
            key: "bindsFile"
            isPath: true
        }
    }
}
