import QtQuick
import qs.services

// Segmented choice for a Hyprland option: options [{ value, label }].
SettingRow {
    id: row

    property string option: ""
    property var options: []
    property var fallback

    modified: HyprSettings.isSet(option)
    onResetRequested: HyprSettings.reset(option)

    Choice {
        options: row.options
        value: HyprSettings.value(row.option, row.fallback)
        onPicked: v => HyprSettings.set(row.option, v)
    }
}
