import QtQuick
import qs.theme
import qs.state
import qs.services
import qs.components

BarPill {
    id: root

    readonly property int unread: Math.min(Notifications.unread, Notifications.count)

    interactive: true
    spacing: Theme.spacing - 4
    onClicked: button => {
        if (button === Qt.RightButton)
            Notifications.toggleDnd();
        else
            PopupState.notificationsPinned = !PopupState.notificationsPinned;
    }

    StyledText {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        text: Notifications.dnd ? "" : ""
        color: Notifications.dnd ? Theme.subtext : (root.unread > 0 ? Theme.warning : Theme.barAccent)
        font.pixelSize: Theme.fontSizeNormal + 1
        font.weight: Theme.fontWeightBold

        Behavior on color {
            ColorAnimation {
                duration: Theme.animNormal
            }
        }
    }

    StyledText {
        visible: Notifications.count > 0
        anchors.verticalCenter: parent.verticalCenter
        text: Notifications.count
        font.weight: Theme.fontWeightBold
    }

    SequentialAnimation {
        id: shake
        NumberAnimation {
            target: icon
            property: "rotation"
            to: 18
            duration: 80
        }
        NumberAnimation {
            target: icon
            property: "rotation"
            to: -18
            duration: 120
        }
        NumberAnimation {
            target: icon
            property: "rotation"
            to: 10
            duration: 100
        }
        NumberAnimation {
            target: icon
            property: "rotation"
            to: 0
            duration: 80
        }
    }

    Connections {
        target: Notifications
        function onUnreadChanged() {
            if (Notifications.unread > 0 && !Notifications.dnd)
                shake.restart();
        }
    }
}
