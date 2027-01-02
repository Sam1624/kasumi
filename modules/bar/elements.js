.pragma library

// Elements the top bar can show: id, the file in widgets/ and a glyph for
// the settings. Their names are the i18n keys "bar.element.<id>".
var all = [
    { id: "workspaces", file: "Workspaces", glyph: "\u{F0570}" },
    { id: "temp", file: "TempStats", glyph: "\u{F050F}" },
    { id: "ram", file: "RamStats", glyph: "\u{F035B}" },
    { id: "cpu", file: "CpuStats", glyph: "\u{F0EE0}" },
    { id: "clock", file: "Clock", glyph: "\u{F0954}" },
    { id: "media", file: "MediaPill", glyph: "\u{F075A}" },
    { id: "agent", file: "AgentIndicator", glyph: "\u{F06A9}" },
    { id: "tray", file: "Tray", glyph: "\u{F1296}" },
    { id: "status", file: "StatusIndicators", glyph: "\u{F0521}" },
    { id: "notifications", file: "NotificationBell", glyph: "\u{F009A}" },
    { id: "volume", file: "Volume", glyph: "\u{F057E}" },
    { id: "layout", file: "LayoutIndicator", glyph: "\u{F030C}" },
    { id: "mouse", file: "MousePill", glyph: "\u{F037D}" },
    { id: "battery", file: "Battery", glyph: "\u{F0079}" }
];

function find(id) {
    for (var i = 0; i < all.length; i++)
        if (all[i].id === id)
            return all[i];
    return null;
}
