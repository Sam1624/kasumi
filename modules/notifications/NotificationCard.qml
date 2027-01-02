import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Notifications
import qs.theme
import qs.services
import qs.components

Rectangle {
    id: card

    required property var notif
    property bool toast: false
    property real toastProgress: -1       // 0..1, remaining toast time (-1 = none)
    property bool expanded: false
    readonly property bool hovered: hover.hovered
    signal hideRequested

    readonly property bool critical: notif ? notif.urgency === NotificationUrgency.Critical : false
    readonly property bool low: notif ? notif.urgency === NotificationUrgency.Low : false
    readonly property color accentColor: critical ? Theme.error : (low ? Theme.subtext : Theme.accent)
    readonly property string appLabel: notif && notif.appName !== "" ? notif.appName : I18n.tr("notifications.system")
    // `notify-send -i name` arrives as image://icon/name: treat it as an icon
    // name, so a name missing from the icon theme falls back to the letter.
    readonly property string imageIconName: notif && notif.image.indexOf("image://icon/") === 0 ? notif.image.substring(13) : ""
    readonly property bool hasPhoto: notif ? (notif.image !== "" && imageIconName === "") : false
    readonly property var actionList: notif ? notif.actions : []

    readonly property string appIconUrl: {
        if (!notif || hasPhoto)
            return "";
        if (imageIconName !== "")
            return Quickshell.iconPath(imageIconName, true);
        var ic = notif.appIcon;
        if (!ic)
            return "";
        if (ic.indexOf("/") === 0 || ic.indexOf("file:") === 0 || ic.indexOf("image:") === 0)
            return ic;
        return Quickshell.iconPath(ic, true);
    }

    color: toast ? Theme.panel : Theme.surface
    radius: Theme.radius / 2
    border.width: (toast || critical) ? 1 : 0
    border.color: critical ? Theme.error : Theme.overlay
    implicitHeight: content.implicitHeight + 24

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                Notifications.dismiss(card.notif);
            } else if (card.toast) {
                card.hideRequested();
            } else if (bodyText.truncated || card.expanded) {
                card.expanded = !card.expanded;
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 12
        anchors.bottomMargin: 12
        width: 3
        radius: 1.5
        color: card.accentColor
        opacity: card.critical ? 1.0 : 0.7
    }

    RowLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 18
        anchors.rightMargin: 12
        anchors.topMargin: 12
        spacing: 10

        Item {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            Layout.alignment: Qt.AlignTop

            Rectangle {
                anchors.fill: parent
                radius: 12
                color: Qt.alpha(card.accentColor, 0.18)
                visible: !photoEffect.visible && !appIcon.visible

                Text {
                    anchors.centerIn: parent
                    text: card.appLabel.charAt(0).toUpperCase()
                    color: card.accentColor
                    font.family: Theme.fontFamily
                    font.pixelSize: 40
                    font.weight: Theme.fontWeightBold
                }
            }

            Image {
                id: appIcon
                anchors.fill: parent
                anchors.margins: 6
                source: card.appIconUrl
                sourceSize.width: 96
                sourceSize.height: 96
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                visible: status === Image.Ready && !card.hasPhoto
            }

            Rectangle {
                id: photoMask
                anchors.fill: parent
                radius: 12
                visible: false
                layer.enabled: true
            }

            Image {
                id: photo
                anchors.fill: parent
                source: card.hasPhoto ? card.notif.image : ""
                sourceSize.width: 128
                sourceSize.height: 128
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: false
            }

            MultiEffect {
                id: photoEffect
                anchors.fill: parent
                source: photo
                maskEnabled: true
                maskSource: photoMask
                visible: card.hasPhoto && photo.status === Image.Ready
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: 3

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    Layout.fillWidth: true
                    text: card.appLabel
                    color: card.accentColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeNormal
                    font.weight: Theme.fontWeightBold
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 0.5
                    elide: Text.ElideRight
                }

                Text {
                    text: card.notif ? Notifications.timeAgo(card.notif.id, Notifications.nowMs) : ""
                    color: Theme.subtext
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeNormal
                }

                Rectangle {
                    implicitWidth: 20
                    implicitHeight: 20
                    radius: 10
                    color: closeArea.containsMouse ? Theme.overlay : "transparent"
                    opacity: (card.hovered || card.toast) ? 1.0 : 0.0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "\uf00d"
                        color: Theme.subtext
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeNormal
                    }

                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Notifications.dismiss(card.notif)
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.notif ? card.notif.summary : ""
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeNormal
                font.weight: Theme.fontWeightBold
                wrapMode: Text.Wrap
                maximumLineCount: card.expanded ? 4 : 2
                elide: Text.ElideRight
            }

            Text {
                id: bodyText
                Layout.fillWidth: true
                visible: text !== ""
                text: card.notif ? card.notif.body : ""
                color: Theme.subtext
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeNormal
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: card.expanded ? 15 : 3
                elide: Text.ElideRight
            }

            Text {
                visible: !card.toast && (bodyText.truncated || (card.expanded && bodyText.lineCount > 3))
                text: I18n.tr(card.expanded ? "notifications.collapse" : "notifications.expand")
                color: card.accentColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall - 4
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 6
                visible: actionRep.count > 0

                Repeater {
                    id: actionRep
                    model: card.actionList

                    delegate: Rectangle {
                        id: actionBtn
                        required property var modelData

                        implicitWidth: actionLabel.implicitWidth + 22
                        implicitHeight: 26
                        radius: 13
                        color: actionArea.containsMouse ? card.accentColor : Theme.overlay
                        scale: actionArea.pressed ? 0.94 : 1.0

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }
                        Behavior on scale {
                            NumberAnimation {
                                duration: 80
                            }
                        }

                        Text {
                            id: actionLabel
                            anchors.centerIn: parent
                            text: {
                                var t = actionBtn.modelData.text;
                                if (t && t !== "")
                                    return t;
                                return actionBtn.modelData.identifier === "default" ? I18n.tr("notifications.open") : actionBtn.modelData.identifier;
                            }
                            color: actionArea.containsMouse ? Theme.base : Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall - 3
                            font.weight: Theme.fontWeightMedium
                        }

                        MouseArea {
                            id: actionArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                // invoke() closes a non-resident notification,
                                // which destroys this card mid-handler: take
                                // what is needed first
                                const n = card.notif;
                                const svc = Notifications;
                                actionBtn.modelData.invoke();
                                svc.dismiss(n);
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        visible: card.toast && card.toastProgress >= 0
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 18
        anchors.bottomMargin: 4
        height: 2
        radius: 1
        width: Math.max(0, (parent.width - 36) * card.toastProgress)
        color: card.accentColor
        opacity: 0.7
    }
}
