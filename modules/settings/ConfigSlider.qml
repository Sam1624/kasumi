import QtQuick
import qs.config

// Slider bound to a number of Config; saved once the handle is released.
SettingRow {
    id: row

    property string key: ""
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property int decimals: 0
    property string unit: ""
    property var format: null

    modified: Config.isSet(key)
    onResetRequested: Config.reset(key)

    ValueSlider {
        from: row.from
        to: row.to
        stepSize: row.stepSize
        decimals: row.decimals
        unit: row.unit
        format: row.format
        value: Number(Config[row.key]) || 0
        onCommitted: v => Config.set(row.key, v)
    }
}
