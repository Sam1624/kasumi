import QtQuick
import qs.services

// Switch for a boolean Hyprland option (applied live, kept in kasumi-settings.lua).
SettingRow {
    id: row

    property string option: ""
    property bool fallback: false

    modified: HyprSettings.isSet(option)
    onResetRequested: HyprSettings.reset(option)

    Toggle {
        checked: !!HyprSettings.value(row.option, row.fallback)
        // Some switches are ints in Hyprland (drag_lock: 0/1/2)
        onToggled: next => HyprSettings.set(row.option, typeof HyprSettings.value(row.option, row.fallback) === "number" ? (next ? 1 : 0) : next)
    }
}
