import QtQuick
import qs.services

// Slider for a numeric Hyprland option, applied when the handle is released.
SettingRow {
    id: row

    property string option: ""
    property real from: 0
    property real to: 10
    property real stepSize: 1
    property int decimals: 0
    property string unit: ""
    property real fallback: 0
    property var format: null

    modified: HyprSettings.isSet(option)
    onResetRequested: HyprSettings.reset(option)

    ValueSlider {
        from: row.from
        to: row.to
        stepSize: row.stepSize
        decimals: row.decimals
        unit: row.unit
        format: row.format
        value: Number(HyprSettings.value(row.option, row.fallback))
        onCommitted: v => HyprSettings.set(row.option, row.decimals > 0 ? v : Math.round(v))
    }
}
