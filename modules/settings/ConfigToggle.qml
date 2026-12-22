import QtQuick
import qs.config

// Switch bound to a boolean of Config, saved to config/user.json.
SettingRow {
    id: row

    property string key: ""

    modified: Config.isSet(key)
    onResetRequested: Config.reset(key)

    Toggle {
        checked: !!Config[row.key]
        onToggled: next => Config.set(row.key, next)
    }
}
