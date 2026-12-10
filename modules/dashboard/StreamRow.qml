import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

RowLayout {
    id: row

    required property var modelData
    property string name: ""
    property string iconSource: ""
    readonly property var a: modelData ? modelData.audio : null

    spacing: 8

    Item {
        Layout.preferredWidth: 26
        Layout.preferredHeight: 26

        Image {
            id: appImg
            anchors.fill: parent
            source: row.iconSource
            sourceSize.width: 52
            sourceSize.height: 52
            visible: status === Image.Ready
        }

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: Theme.overlay
            visible: appImg.status !== Image.Ready

            StyledText {
                anchors.centerIn: parent
                text: row.name.charAt(0).toUpperCase()
                color: Theme.accent
                font.weight: Theme.fontWeightBold
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 3

        RowLayout {
            Layout.fillWidth: true

            StyledText {
                Layout.fillWidth: true
                text: row.name
                font.pixelSize: Theme.fontSizeSmall - 3
                elide: Text.ElideRight
            }

            StyledText {
                text: row.a ? (row.a.muted ? "󰝟" : Math.round(row.a.volume * 100) + "%") : ""
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 4
            }
        }

        Item {
            Layout.fillWidth: true
            implicitHeight: 12

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: 5
                radius: 2.5
                color: Theme.overlay

                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: Math.max(height, parent.width * (row.a && !row.a.muted ? Math.min(1, row.a.volume) : 0))
                    color: row.a && row.a.muted ? Theme.subtext : Theme.accentAlt

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                preventStealing: true
                function setAt(x) {
                    if (!row.a)
                        return;
                    row.a.muted = false;
                    row.a.volume = Math.max(0, Math.min(1, x / width));
                }
                onPressed: mouse => setAt(mouse.x)
                onPositionChanged: mouse => {
                    if (pressed)
                        setAt(mouse.x);
                }
                onClicked: {}
            }
        }
    }

    TapHandler {
        target: null
        acceptedButtons: Qt.RightButton
        onTapped: if (row.a)
            row.a.muted = !row.a.muted
    }
}
