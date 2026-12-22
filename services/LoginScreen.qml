pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.theme

// Keeps the shell and the login screen (greeter.qml) in step:
//  - the language picked on the login screen becomes the language of the shell,
//    once per login, so it can still be changed in Settings afterwards;
//  - language, avatar and wallpaper colours go back to the login screen.
// Does nothing if the login screen is not installed.
Singleton {
    id: root

    // Called from shell.qml: a singleton is created on first use
    function start() {
        if (Persist.loaded)
            adopt();
    }

    function adopt() {
        const login = Quickshell.env("KASUMI_LOGIN_ID") || "";
        const language = Quickshell.env("KASUMI_LANGUAGE") || "";
        if (login !== "" && language !== "" && Persist.get("loginId", "") !== login) {
            Persist.set("loginId", login);
            I18n.setLanguage(language);
        }
        syncTimer.restart();
    }

    Connections {
        target: Persist
        function onReady() {
            root.adopt();
        }
    }
    Connections {
        target: I18n
        function onLanguageChanged() {
            syncTimer.restart();
        }
    }
    Connections {
        target: Config
        function onAvatarPathChanged() {
            syncTimer.restart();
        }
    }
    Connections {
        target: WallustColors
        function onColor4Changed() {
            syncTimer.restart();
        }
    }

    // Colours fade and settings are saved with a delay, so wait for things to settle
    Timer {
        id: syncTimer
        interval: 2500
        onTriggered: sync.running = true
    }

    Process {
        id: sync
        command: ["sh", Quickshell.shellDir + "/scripts/greeter.sh", "sync", "--quiet"]
    }
}
