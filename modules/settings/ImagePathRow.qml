import QtQuick
import QtQuick.Dialogs
import qs.config
import qs.services
import "glyphs.js" as G

// Path to an image in Config: a field plus a file picker.
SettingRow {
    id: row

    property string key: ""
    property string folder: Config.home + "/Pictures"

    modified: Config.isSet(key)
    onResetRequested: Config.reset(key)

    InputField {
        implicitWidth: 240
        text: Config.contract(Config[row.key] || "")
        placeholder: I18n.tr("prefs.none")
        onCommitted: t => Config.set(row.key, Config.expand(t.trim()))
    }

    PillButton {
        icon: G.folderImage
        onClicked: dialog.open()
    }

    FileDialog {
        id: dialog
        title: row.title
        currentFolder: "file://" + row.folder.split("/").map(encodeURIComponent).join("/")
        nameFilters: [I18n.tr("prefs.images") + " (*.png *.jpg *.jpeg *.webp *.gif *.bmp)"]
        onAccepted: Config.set(row.key, decodeURIComponent(String(selectedFile).replace(/^file:\/\//, "")))
    }
}
