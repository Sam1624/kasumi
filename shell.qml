//@ pragma UseQApplication

import Quickshell
import qs.modules.bar
import qs.modules.frame
import qs.modules.dashboard
import qs.modules.notifications
import qs.modules.session
import qs.modules.osd
import qs.modules.lock
import qs.modules.cheatsheet
import qs.modules.dev

ShellRoot {
    TopBar {}
    BottomEdge {}
    LeftEdge {}
    RightEdge {}
    ScreenCorners {}

    Dashboard {}
    NotificationCenter {}
    PowerPanel {}

    NotificationToasts {}
    Osd {}

    Lock {}
    Cheatsheet {}

    DevTools {}
}
