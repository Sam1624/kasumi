//@ pragma UseQApplication

import QtQuick
import Quickshell
import qs.services
import qs.state
import qs.components
import qs.modules.bar
import qs.modules.frame
import qs.modules.dashboard
import qs.modules.notifications
import qs.modules.session
import qs.modules.osd
import qs.modules.lock
import qs.modules.cheatsheet
import qs.modules.launcher
import qs.modules.settings
import qs.modules.dev

ShellRoot {
    Component.onCompleted: LoginScreen.start()

    TopBar {}
    BottomEdge {}
    LeftEdge {}
    RightEdge {}
    ScreenCorners {}

    Dashboard {}
    NotificationCenter {}
    PowerPanel {}
    Dismiss {
        active: PopupState.powerKeyboard
        onDismissed: PopupState.powerKeyboard = false
    }

    NotificationToasts {}
    Osd {}

    Lock {}
    Cheatsheet {}
    Launcher {}
    SettingsWindow {}

    DevTools {}
}
