import QtQuick
import qs.services

// What the OSD shows for a kind: "volume" | "brightness" | "caps" | "num" | "layout".
// Shared by the OSD and the launcher, which shows it while it is open.
QtObject {
    property string kind: "volume"

    readonly property bool isLevel: kind === "volume" || kind === "brightness"
    readonly property bool toggleOn: kind === "caps" ? LockKeys.capsLock : (kind === "num" ? LockKeys.numLock : true)
    readonly property string label: kind === "caps" ? "Caps Lock" : (kind === "num" ? "Num Lock" : (KeyboardLayout.fullName || KeyboardLayout.layout))
    readonly property real value: kind === "volume" ? (Audio.muted ? 0 : Audio.volume) : Backlight.brightness
    readonly property string icon: {
        if (kind === "volume")
            return Audio.icon;
        if (kind === "caps")
            return LockKeys.capsLock ? "󰪛" : "󰬶";
        if (kind === "num")
            return LockKeys.numLock ? "󰎠" : "󰎡";
        if (kind === "layout")
            return "󰌌";
        if (Backlight.brightness < 0.34)
            return "󰃞";
        if (Backlight.brightness < 0.67)
            return "󰃟";
        return "󰃠";
    }
}
