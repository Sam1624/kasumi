// Login screen for greetd, a separate entry point from shell.qml.
//   scripts/greeter.sh preview   try it in a window
//   scripts/greeter.sh install   see "Login screen" in README.md
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.greeter

ShellRoot {
    id: root

    readonly property bool preview: (Quickshell.env("KASUMI_GREETER_PREVIEW") || "") !== ""

    GreeterContext {
        id: greeterCtx
        preview: root.preview
    }

    // One window per monitor; the form is only on the first one.
    Variants {
        model: root.preview ? [] : Quickshell.screens

        PanelWindow {
            id: panel
            required property ShellScreen modelData
            readonly property bool primary: modelData === Quickshell.screens[0]

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "black"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "kasumi-greeter"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: primary ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            GreeterSurface {
                anchors.fill: parent
                ctx: greeterCtx
                showForm: panel.primary
            }
        }
    }

    LazyLoader {
        active: root.preview

        FloatingWindow {
            title: "kasumi greeter preview"
            implicitWidth: 1280
            implicitHeight: 720
            color: "black"
            onVisibleChanged: if (!visible)
                Qt.quit()

            GreeterSurface {
                anchors.fill: parent
                ctx: greeterCtx
            }
        }
    }
}
