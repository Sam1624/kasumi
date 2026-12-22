import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

// Pill showing the current choice; a click opens the list above it.
Item {
    id: root

    property string icon: ""
    property var options: []
    property int current: 0
    property bool open: false
    signal picked(int index)

    implicitWidth: pill.implicitWidth
    implicitHeight: 34
    visible: options.length > 0

    Rectangle {
        id: pill
        implicitWidth: row.implicitWidth + 28
        implicitHeight: 34
        radius: 17
        color: Qt.alpha(Theme.surface, area.containsMouse && root.options.length > 1 ? 0.85 : 0.55)
        border.width: 1
        border.color: root.open ? Qt.alpha(Theme.accent, 0.7) : Qt.alpha(Theme.text, 0.08)

        Behavior on color {
            ColorAnimation {
                duration: Theme.animFast
            }
        }

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 7

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon
                color: Theme.accent
                font.family: Theme.iconFontFamily
                font.pixelSize: 17
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.options[root.current] ?? ""
                font.pixelSize: Theme.fontSizeSmall - 1
                font.weight: Theme.fontWeightMedium
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.options.length > 1
                text: "󰅃"
                color: Theme.subtext
                font.family: Theme.iconFontFamily
                font.pixelSize: 15
                rotation: root.open ? 180 : 0

                Behavior on rotation {
                    NumberAnimation {
                        duration: Theme.animNormal
                    }
                }
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: root.options.length > 1
            cursorShape: Qt.PointingHandCursor
            onClicked: root.open = !root.open
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.top
        anchors.bottomMargin: root.open ? 8 : 0
        width: Math.max(pill.width, list.implicitWidth + 12)
        height: list.implicitHeight + 12
        radius: Theme.tileRadius
        color: Qt.alpha(Theme.base, 0.92)
        border.width: 1
        border.color: Qt.alpha(Theme.text, 0.08)
        opacity: root.open ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animNormal
            }
        }
        Behavior on anchors.bottomMargin {
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutCubic
            }
        }

        ColumnLayout {
            id: list
            x: 6
            y: 6
            width: parent.width - 12
            spacing: 0

            Repeater {
                model: root.options

                Rectangle {
                    id: option
                    required property string modelData
                    required property int index

                    Layout.fillWidth: true
                    implicitWidth: label.implicitWidth + 24
                    implicitHeight: 32
                    radius: 10
                    color: optionArea.containsMouse ? Qt.alpha(Theme.text, 0.08) : "transparent"

                    StyledText {
                        id: label
                        anchors.verticalCenter: parent.verticalCenter
                        x: 12
                        text: option.modelData
                        color: option.index === root.current ? Theme.accent : Theme.text
                        font.pixelSize: Theme.fontSizeSmall - 1
                        font.weight: Theme.fontWeightMedium
                    }

                    MouseArea {
                        id: optionArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.open = false;
                            root.picked(option.index);
                        }
                    }
                }
            }
        }
    }
}
