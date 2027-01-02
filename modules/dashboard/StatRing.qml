import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

// One gauge of the System page: an open ring with the value inside,
// a quiet label and a detail line below.
DashCard {
    id: sr

    property string icon: ""
    property string title: ""
    property real value: 0
    property string centerText: ""
    property string detail: ""
    property color ringColor: Theme.accent

    implicitHeight: 152

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 4

        Item {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 84
            Layout.preferredHeight: 84

            // Brighter the fuller the ring
            Glow {
                anchors.centerIn: parent
                width: 150
                height: 130
                color: sr.ringColor
                strength: 0.06 + 0.28 * Math.max(0, Math.min(1, sr.value))
            }

            ArcRing {
                anchors.fill: parent
                thickness: 8
                value: sr.value
                color: sr.ringColor
                duration: 450
            }

            StyledText {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -2
                text: sr.centerText
                font.pixelSize: Theme.fontSizeLarge + 4
                font.weight: Font.Black
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 0
                text: sr.icon
                color: sr.ringColor
                font.family: Theme.iconFontFamily
                font.pixelSize: 15
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 4
            text: sr.title
            color: Theme.subtext
            font.pixelSize: Theme.labelSize
            font.weight: Theme.fontWeightBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1.2
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: sr.detail
            font.pixelSize: Theme.fontSizeSmall - 3
            font.weight: Theme.fontWeightMedium
        }
    }
}
