import QtQuick
import Quickshell
import Quickshell.Services.Pam
import qs.config
import qs.state
import qs.services

// PAM authentication shared by all monitors: whatever is typed on one
// screen shows on all of them.
Scope {
    id: root

    property string buffer: ""
    // idle | auth | fail | error
    property string state: "idle"
    property string message: ""
    property int failCount: 0
    property bool unlocking: false
    readonly property bool busy: state === "auth" || unlocking

    signal failed

    function tryUnlock() {
        if (busy || buffer === "")
            return;
        state = "auth";
        message = "";
        if (!pam.start()) {
            state = "error";
            message = I18n.tr("lock.pamFailed");
        }
    }

    function reset() {
        buffer = "";
        state = "idle";
        message = "";
        unlocking = false;
    }

    onBufferChanged: if (state === "fail" || state === "error")
        state = "idle"

    PamContext {
        id: pam
        config: Config.lockPamConfig

        onPamMessage: {
            if (responseRequired) {
                respond(root.buffer);
            } else if (messageIsError) {
                root.message = message;
            }
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.unlocking = true;
                unlockTimer.start();
            } else {
                root.buffer = "";
                root.failCount += 1;
                root.state = "fail";
                root.message = I18n.tr(result === PamResult.MaxTries ? "lock.tooMany" : "lock.wrong");
                root.failed();
            }
        }

        onError: err => {
            root.buffer = "";
            root.state = "error";
            root.message = I18n.tr("lock.pamError", {
                error: PamError.toString(err)
            });
            root.failed();
        }
    }

    // Let the exit animation play, then unlock
    Timer {
        id: unlockTimer
        interval: 520
        onTriggered: {
            LockState.locked = false;
            root.failCount = 0;
            root.reset();
        }
    }
}
