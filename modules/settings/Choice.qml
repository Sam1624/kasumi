import QtQuick
import qs.theme
import qs.components

// Segmented choice for a handful of options: [{ value, label }].
Rectangle {
    id: seg

    property var options: []
    property var value
    signal picked(var value)

    implicitWidth: row.implicitWidth + 6
    implicitHeight: 32
    radius: height / 2
    color: Qt.alpha(Theme.text, 0.05)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: seg.options

            delegate: Rectangle {
                id: chip
                required property var modelData
                readonly property bool on: seg.value === modelData.value

                implicitWidth: label.implicitWidth + 24
                implicitHeight: 26
                radius: 13
                color: on ? Theme.accent : (chipArea.containsMouse ? Qt.alpha(Theme.text, 0.08) : "transparent")

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animFast
                    }
                }

                StyledText {
                    id: label
                    anchors.centerIn: parent
                    text: chip.modelData.label
                    color: chip.on ? Theme.base : Theme.text
                    font.pixelSize: Theme.fontSizeSmall - 2
                    font.weight: Theme.fontWeightMedium
                }

                MouseArea {
                    id: chipArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: seg.picked(chip.modelData.value)
                }
            }
        }
    }
}
