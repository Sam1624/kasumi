pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.theme
import qs.config

// Glass: Hyprland blurs what is behind the shell's bars and panels, which
// are drawn see-through (Theme.panel). The layer rule is set at run time and
// again after every Hyprland config reload, so no config file is touched.
Singleton {
    id: root

    readonly property bool enabled: Config.glass
    // Panels frost the wallpaper like the frame (true), or let Hyprland blur
    // the windows behind them (Config.glassLiveBlur)
    readonly property bool frosted: Config.glass && !Config.glassLiveBlur
    // Layers Hyprland blurs: what floats over windows without touching the
    // frame (toasts, the cheat sheet), plus the panels when live blur is on.
    // The bar, the frame and the desktop widgets frost the wallpaper
    // themselves (WallFrost): blurring an always visible layer makes
    // Hyprland redo the whole screen on every frame anything below changes.
    // The bar keeps the blur for its tooltips.
    readonly property string namespaces: frosted ? "^qs-(toasts|cheatsheet)$" : "^qs-(dashboard|launcher|notifications|toasts|osd|leftmenu|cheatsheet)$"

    function rule(on) {
        return "hl.layer_rule({ name = \"kasumi-glass\", match = { namespace = \"" + namespaces + "\" }, blur = " + on + ", blur_popups = " + on + ", ignore_alpha = " + Theme.glassCutoff + " }) " + "hl.layer_rule({ name = \"kasumi-glass-bar\", match = { namespace = \"^quickshell$\" }, blur = false, blur_popups = " + on + ", ignore_alpha = " + Theme.glassCutoff + " })";
    }

    function apply() {
        if (proc.running)
            again = true;
        else {
            proc.command = ["hyprctl", "eval", rule(enabled)];
            proc.running = true;
        }
    }

    property bool again: false

    readonly property real cutoff: Theme.glassCutoff

    onEnabledChanged: apply()
    onNamespacesChanged: apply()
    onCutoffChanged: apply()

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded")
                root.apply();
        }
    }

    Process {
        id: proc
        onExited: code => {
            if (code !== 0)
                console.warn("Glass: hyprctl eval failed");
            if (root.again) {
                root.again = false;
                root.apply();
            }
        }
    }
}
