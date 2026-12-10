import QtQuick
import Quickshell
import Quickshell.Io
import qs.state

// Development IPC:
//   qs ipc call shell reload   reload the config (like saving a file)
//   qs ipc call shell restart  full restart (needed after adding singletons)
//   qs ipc call shell bounds   toggle window and input-region outlines
Scope {
    IpcHandler {
        target: "shell"

        function reload(): void {
            Quickshell.reload(false);
        }
        function restart(): void {
            Quickshell.reload(true);
        }
        function bounds(): void {
            DevState.showBounds = !DevState.showBounds;
        }
    }
}
