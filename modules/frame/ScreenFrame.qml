import QtQuick
import Quickshell
import qs.modules.bar

// The bar and the frame around one monitor (see PopupState.frameScreens)
Scope {
    id: frame

    required property var modelData

    TopBar {
        screen: frame.modelData
    }
    BottomEdge {
        screen: frame.modelData
    }
    LeftEdge {
        screen: frame.modelData
    }
    RightEdge {
        screen: frame.modelData
    }
    ScreenCorners {
        screen: frame.modelData
    }
}
