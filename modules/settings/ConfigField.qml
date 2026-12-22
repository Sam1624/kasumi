import QtQuick
import qs.config

// Text field bound to a string of Config, saved on Enter or when focus leaves.
SettingRow {
    id: row

    property string key: ""
    property string placeholder: ""
    property real fieldWidth: 280
    property string fieldIcon: ""
    // Shown with ~/ and expanded back when saved
    property bool isPath: false

    modified: Config.isSet(key)
    onResetRequested: Config.reset(key)

    InputField {
        implicitWidth: row.fieldWidth
        icon: row.fieldIcon
        text: row.isPath ? Config.contract(Config[row.key] || "") : (Config[row.key] || "")
        placeholder: row.placeholder
        onCommitted: t => Config.set(row.key, row.isPath ? Config.expand(t.trim()) : t.trim())
    }
}
