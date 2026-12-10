import QtQuick
import qs.theme
import qs.components

Rectangle {
    id: bar

    property var tabs: []          // [{ icon, label }]
    property int current: 0
    signal selected(int index)

    readonly property real segW: tabs.length > 0 ? (width - 8) / tabs.length : 0

    implicitHeight: 42
    radius: height / 2
    color: Theme.surface
    border.width: 1
    border.color: Theme.outline

    Rectangle {
        x: 4 + bar.current * bar.segW
        y: 4
        width: bar.segW
        height: bar.height - 8
        radius: height / 2
        color: Theme.accent

        Behavior on x {
            NumberAnimation {
                duration: Theme.animSlow
                easing.type: Easing.OutBack
                easing.overshoot: 0.8
            }
        }
    }

    Row {
        x: 4
        y: 4

        Repeater {
            model: bar.tabs

            delegate: Item {
                id: seg
                required property var modelData
                required property int index
                readonly property bool active: bar.current === index

                width: bar.segW
                height: bar.height - 8

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: Theme.text
                    opacity: segArea.containsMouse && !seg.active ? 0.06 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 7

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: seg.modelData.icon
                        color: seg.active ? Theme.base : (segArea.containsMouse ? Theme.text : Theme.subtext)
                        font.pixelSize: Theme.fontSizeNormal + 1

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animNormal
                            }
                        }
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: seg.modelData.label
                        color: seg.active ? Theme.base : (segArea.containsMouse ? Theme.text : Theme.subtext)
                        font.pixelSize: Theme.fontSizeSmall - 1
                        font.weight: seg.active ? Theme.fontWeightBold : Theme.fontWeightMedium

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animNormal
                            }
                        }
                    }
                }

                MouseArea {
                    id: segArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: bar.selected(seg.index)
                }
            }
        }
    }
}
