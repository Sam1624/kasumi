import QtQuick
import QtQuick.Layouts
import qs.theme

Rectangle {
    id: tg
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool expandable: false
    property bool expanded: false
    signal clicked
    signal expandClicked

    implicitHeight: 56
    radius: height / 2
    color: active ? Theme.accent : (tgArea.containsMouse ? Qt.lighter(Theme.surface, 1.2) : Theme.surface)
    scale: tgArea.pressed ? 0.97 : 1.0

    Behavior on color {
        ColorAnimation {
            duration: 100
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: 60
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: tg.expandable ? 42 : 16
        spacing: 10

        Rectangle {
            Layout.preferredWidth: 38
            Layout.preferredHeight: 38
            radius: 19
            color: tg.active ? Qt.alpha(Theme.base, 0.22) : Theme.overlay

            Text {
                anchors.centerIn: parent
                text: tg.icon
                color: tg.active ? Theme.base : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeNormal + 6
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Text {
                Layout.fillWidth: true
                text: tg.title
                color: tg.active ? Theme.base : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Theme.fontWeightBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: tg.subtitle
                color: tg.active ? Qt.alpha(Theme.base, 0.75) : Theme.subtext
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall - 3
                elide: Text.ElideRight
            }
        }
    }

    MouseArea {
        id: tgArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton && tg.expandable)
                tg.expandClicked();
            else
                tg.clicked();
        }
    }

    Rectangle {
        visible: tg.expandable
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 30
        height: 30
        radius: 15
        color: chevArea.containsMouse ? (tg.active ? Qt.alpha(Theme.base, 0.22) : Theme.overlay) : (tg.expanded ? (tg.active ? Qt.alpha(Theme.base, 0.16) : Qt.alpha(Theme.overlay, 0.7)) : "transparent")

        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }

        Text {
            anchors.centerIn: parent
            text: "󰅂"
            color: tg.active ? Theme.base : Theme.subtext
            font.family: Theme.fontFamily
            font.pixelSize: 18
            rotation: tg.expanded ? 90 : 0

            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.animNormal
                    easing.type: Easing.OutBack
                }
            }
        }

        MouseArea {
            id: chevArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tg.expandClicked()
        }
    }
}
