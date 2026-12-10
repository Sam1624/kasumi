pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property color background: "#1E1E2E"
    property color foreground: "#D2ECEB"
    property color color0: "#38383D"
    property color color1: "#F8516F"
    property color color2: "#7194F9"
    property color color3: "#ECB699"
    property color color4: "#ECB3EF"
    property color color5: "#AFEB75"
    property color color6: "#B5EAE8"
    property color color7: "#D2ECEB"
    property color color8: "#93A5A4"
    property color color9: "#F8516F"
    property color color10: "#7194F9"
    property color color11: "#ECB699"
    property color color12: "#ECB3EF"
    property color color13: "#AFEB75"
    property color color14: "#B5EAE8"
    property color color15: "#D2ECEB"

    readonly property int fadeDuration: 700

    Behavior on background {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on foreground {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color1 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color2 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color3 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color4 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color5 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color6 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color8 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }

    function apply(raw) {
        if (!raw)
            return;
        try {
            const data = JSON.parse(raw);
            for (const key in data) {
                if (root.hasOwnProperty(key))
                    root[key] = data[key];
            }
        } catch (e) {
            console.warn("WallustColors: failed to parse colors.json:", e);
        }
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/wallust/colors.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: file.reload()
    }
}
