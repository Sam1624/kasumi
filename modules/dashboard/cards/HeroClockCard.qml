import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Card {
    id: card

    readonly property real dayProgress: (Time.hours * 3600 + Time.minutes * 60 + Time.seconds) / 86400

    implicitHeight: col.implicitHeight + 28

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 16
        spacing: 2

        Row {
            spacing: 0

            StyledText {
                text: Time.format("HH")
                color: Theme.accent
                font.pixelSize: 58
                font.weight: Theme.fontWeightBold
            }

            StyledText {
                text: ":"
                color: Theme.subtext
                font.pixelSize: 58
                font.weight: Theme.fontWeightBold
                opacity: Time.seconds % 2 === 0 ? 1 : 0.25

                Behavior on opacity {
                    NumberAnimation {
                        duration: 400
                    }
                }
            }

            StyledText {
                text: Time.format("mm")
                font.pixelSize: 58
                font.weight: Theme.fontWeightBold
            }
        }

        StyledText {
            text: I18n.date(Time.now, "dddd")
            color: Theme.accentAlt
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Theme.fontWeightBold
        }

        StyledText {
            text: I18n.date(Time.now, "d MMMM yyyy")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 1
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 10
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 6
                radius: 3
                color: Theme.overlay

                Rectangle {
                    height: parent.height
                    radius: 3
                    width: Math.max(height, parent.width * card.dayProgress)
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop {
                            position: 0
                            color: Theme.accentAlt
                        }
                        GradientStop {
                            position: 1
                            color: Theme.accent
                        }
                    }
                }
            }

            StyledText {
                text: I18n.tr("overview.dayProgress", {
                    n: Math.round(card.dayProgress * 100)
                })
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 3
            }
        }
    }
}
