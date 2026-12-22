import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

// CPU, memory and disk as three small rings.
DashCard {
    id: card

    signal openSystem

    implicitHeight: 104

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: card.openSystem()
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.cardPad
        spacing: 6

        Repeater {
            model: [
                {
                    icon: "\uDB83\uDEE0",
                    value: SystemStats.cpuUsage,
                    color: Theme.error
                },
                {
                    icon: "\uDB80\uDF5B",
                    value: SystemStats.ramFrac,
                    color: Theme.warning
                },
                {
                    icon: "\uDB80\uDECA",
                    value: SystemStats.diskFrac,
                    color: Theme.accentAlt
                }
            ]

            delegate: ColumnLayout {
                required property var modelData
                Layout.fillWidth: true
                spacing: 4

                Item {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 52
                    Layout.preferredHeight: 52

                    ArcRing {
                        anchors.fill: parent
                        thickness: 5
                        value: modelData.value
                        color: modelData.color
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: modelData.icon
                        color: modelData.color
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 17
                    }
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Math.round(modelData.value * 100) + "%"
                    font.pixelSize: Theme.labelSize
                    font.weight: Theme.fontWeightBold
                }
            }
        }
    }
}
