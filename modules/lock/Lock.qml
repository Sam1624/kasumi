import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.state

// Lock screen on ext-session-lock with one PAM context for all monitors.
//   qs ipc call lock lock      lock now
//   qs ipc call lock isLocked  true/false
//   qs ipc call lock preview   show it without locking (Esc closes)
Scope {
    id: root

    LockContext {
        id: lockCtx
    }

    Connections {
        target: LockState
        function onLockedChanged() {
            if (LockState.locked)
                lockCtx.reset();
        }
    }

    WlSessionLock {
        id: sessionLock
        locked: LockState.locked

        WlSessionLockSurface {
            color: "black"

            LockSurface {
                anchors.fill: parent
                ctx: lockCtx
            }
        }
    }

    LazyLoader {
        active: LockState.preview && !LockState.locked

        PanelWindow {
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "black"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "qs-lock-preview"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            LockSurface {
                anchors.fill: parent
                ctx: lockCtx
                preview: true
                onCloseRequested: LockState.preview = false
            }
        }
    }

    Connections {
        target: lockCtx
        function onUnlockingChanged() {
            if (lockCtx.unlocking && LockState.preview)
                previewClose.start();
        }
    }
    Timer {
        id: previewClose
        interval: 520
        onTriggered: {
            LockState.preview = false;
            lockCtx.reset();
        }
    }

    // Development only: QS_LOCK_TEST_UNLOCK=<sec> unlocks automatically
    Timer {
        readonly property int sec: parseInt(Quickshell.env("QS_LOCK_TEST_UNLOCK") || "0")
        interval: Math.max(1, sec) * 1000
        running: sec > 0 && LockState.locked
        onTriggered: LockState.locked = false
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            LockState.lock();
        }
        function isLocked(): bool {
            return LockState.locked && sessionLock.secure;
        }
        function preview(): void {
            lockCtx.reset();
            LockState.preview = !LockState.preview;
        }
    }
}
