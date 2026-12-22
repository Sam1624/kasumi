import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.state
import qs.services
import qs.components

// Performance card: label, big value, detail and one or two history lines.
DashCard {
    id: card

    property string icon: ""
    property string title: ""
    property string value: ""
    property string detail: ""
    property var values: []
    property var values2: []
    property color lineColor: Theme.accent
    property color lineColor2: Theme.accentAlt
    property real maxValue: 1
    property string legend: ""
    property string legend2: ""
    default property alias extra: extraCol.data

    Layout.fillWidth: true
    // cards in one grid row share its height
    Layout.fillHeight: true
    implicitHeight: col.implicitHeight + Theme.cardPad * 2
    pulse: PopupState.settingsPulse

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.cardPad
        spacing: 8

        DashLabel {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            icon: card.icon
            title: card.title
            trailing: card.detail
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            spacing: 14

            StyledText {
                text: card.value
                font.pixelSize: 26
                font.weight: Theme.fontWeightBold
                font.features: {
                    "tnum": 1
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Repeater {
                model: [
                    {
                        text: card.legend,
                        color: card.lineColor
                    },
                    {
                        text: card.legend2,
                        color: card.lineColor2
                    }
                ]

                delegate: Row {
                    required property var modelData
                    visible: modelData.text !== ""
                    spacing: 6

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 10
                        height: 3
                        radius: 1.5
                        color: modelData.color
                    }
                    StyledText {
                        text: modelData.text
                        color: Theme.subtext
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 110

            Repeater {
                model: 3
                delegate: Rectangle {
                    required property int index
                    y: parent.height * (index + 1) / 4
                    width: parent.width
                    height: 1
                    color: Theme.outline
                }
            }

            Sparkline {
                anchors.fill: parent
                visible: card.values2.length > 1
                values: card.values2
                capacity: SystemStats.historySize
                maxValue: card.maxValue > 0 ? card.maxValue : Math.max(1, ...card.values, ...card.values2) * 1.15
                lineColor: card.lineColor2
                fillOpacity: 0.12
            }

            Sparkline {
                anchors.fill: parent
                values: card.values
                capacity: SystemStats.historySize
                maxValue: card.maxValue > 0 ? card.maxValue : Math.max(1, ...card.values, ...card.values2) * 1.15
                lineColor: card.lineColor
            }
        }

        ColumnLayout {
            id: extraCol
            Layout.fillWidth: true
            spacing: 6
        }
    }
}
