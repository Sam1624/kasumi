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
import qs.modules.desktop

ShellRoot {
    Component.onCompleted: {
        LoginScreen.start();
        Glass.apply();
    }

    DesktopWidgets {}

    // Bar and frame on every monitor; panels open on the one in use
    Variants {
        model: PopupState.frameScreens
        ScreenFrame {}
    }

    Dashboard {}
    NotificationCenter {}
    PowerPanel {}
    Dismiss {
        id: dismiss
        active: PopupState.powerKeyboard
        onDismissed: PopupState.powerKeyboard = false

        ScreenLatch {
            window: dismiss
        }
    }

    NotificationToasts {}
    Osd {}

    Lock {}
    Cheatsheet {}
    Launcher {}
    SettingsWindow {}

    DevTools {}
}
