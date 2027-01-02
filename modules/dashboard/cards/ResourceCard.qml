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

        // A fixed model, values read in the delegate: a new reading moves
        // the rings instead of rebuilding them
        Repeater {
            model: ["cpu", "ram", "disk"]

            delegate: ColumnLayout {
                required property string modelData
                readonly property var info: modelData === "cpu" ? {
                    icon: "\uDB83\uDEE0",
                    value: SystemStats.cpuUsage,
                    color: Theme.error
                } : modelData === "ram" ? {
                    icon: "\uDB80\uDF5B",
                    value: SystemStats.ramFrac,
                    color: Theme.warning
                } : {
                    icon: "\uDB80\uDECA",
                    value: SystemStats.diskFrac,
                    color: Theme.accentAlt
                }
                Layout.fillWidth: true
                spacing: 4

                Item {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 52
                    Layout.preferredHeight: 52

                    // Brighter the fuller the ring
                    Glow {
                        anchors.centerIn: parent
                        width: 96
                        height: 96
                        color: info.color
                        strength: 0.08 + 0.3 * Math.max(0, Math.min(1, info.value))
                    }

                    ArcRing {
                        anchors.fill: parent
                        thickness: 5
                        value: info.value
                        color: info.color
                    }

                    StyledText {
                        anchors.centerIn: parent
                        text: info.icon
                        color: info.color
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 17
                    }
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Math.round(info.value * 100) + "%"
                    font.pixelSize: Theme.labelSize
                    font.weight: Theme.fontWeightBold
                }
            }
        }
    }
}
