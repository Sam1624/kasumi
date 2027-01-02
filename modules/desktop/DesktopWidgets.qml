import QtQuick
import Quickshell
import qs.config

// Widgets on the wallpaper of every screen
Scope {
    Variants {
        model: Config.desktopWidgets ? Quickshell.screens : []

        DeskScreen {}
    }
}
