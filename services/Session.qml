pragma Singleton
import QtQuick
import Quickshell
import qs.config
import qs.state

Singleton {
    id: root

    readonly property var actions: [
        {
            id: "lock",
            icon: "",
            label: I18n.tr("session.lock")
        },
        {
            id: "sleep",
            icon: "",
            label: I18n.tr("session.sleep")
        },
        {
            id: "logout",
            icon: "",
            label: I18n.tr("session.logout")
        },
        {
            id: "reboot",
            icon: "",
            label: I18n.tr("session.reboot")
        },
        {
            id: "poweroff",
            icon: "",
            label: I18n.tr("session.poweroff")
        }
    ]

    function isDangerous(id) {
        return id === "reboot" || id === "poweroff" || id === "logout";
    }

    function run(id) {
        switch (id) {
        case "lock":
            if (Config.useBuiltinLock)
                LockState.lock();
            else
                Quickshell.execDetached(Config.lockCommand);
            break;
        case "sleep":
            Quickshell.execDetached(["systemctl", "suspend"]);
            break;
        case "logout":
            Quickshell.execDetached(Config.logoutCommand);
            break;
        case "reboot":
            Quickshell.execDetached(["systemctl", "reboot"]);
            break;
        case "poweroff":
            Quickshell.execDetached(["systemctl", "poweroff"]);
            break;
        }
    }

    function screenshot() {
        Quickshell.execDetached(["sh", "-c", "sleep 0.5; d=\"$1\"; mkdir -p \"$d\"; f=\"$d/$(date +%F_%H-%M-%S).png\"; " + "grim -g \"$(slurp)\" \"$f\" && wl-copy < \"$f\" && notify-send -a \"$2\" -i \"$f\" \"$3\" \"$f\"", "sh", Config.screenshotDir, I18n.tr("session.screenshot"), I18n.tr("session.screenshotSaved")]);
    }

    function colorPicker() {
        ColorPicker.pick();
    }
}
