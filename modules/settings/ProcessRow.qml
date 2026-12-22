import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.components

// One process in the task manager table.
Rectangle {
    id: row

    required property var modelData
    property bool selected: false
    property real maxCpu: 100
    // top reports a share of one core; the table shows a share of the whole CPU
    property int cores: 1
    property string memText: ""
    signal picked

    readonly property string iconUrl: Quickshell.iconPath(modelData.name.toLowerCase(), true)

    implicitHeight: 36
    radius: 10
    color: selected ? Theme.tonal : (area.containsMouse ? Qt.alpha(Theme.text, 0.04) : "transparent")

    // CPU share as a thin bar under the row
    Rectangle {
        visible: row.modelData.cpu / row.cores >= 5
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.bottom: parent.bottom
        width: (parent.width - 20) * Math.min(1, row.modelData.cpu / row.maxCpu)
        height: 2
        radius: 1
        color: Qt.alpha(Theme.error, 0.6)
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 8

        Item {
            Layout.fillWidth: true
            Layout.preferredWidth: 100
            implicitHeight: 20

            Image {
                id: icon
                width: 18
                height: 18
                anchors.verticalCenter: parent.verticalCenter
                source: row.iconUrl
                sourceSize.width: 36
                sourceSize.height: 36
                visible: status === Image.Ready
            }
            StyledText {
                anchors.left: parent.left
                anchors.leftMargin: 26
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.name
                font.pixelSize: Theme.fontSizeSmall - 2
                font.weight: row.selected ? Theme.fontWeightBold : Theme.fontWeightNormal
                elide: Text.ElideRight
            }
        }
        StyledText {
            Layout.preferredWidth: 64
            horizontalAlignment: Text.AlignRight
            text: row.modelData.pid
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 3
        }
        StyledText {
            Layout.preferredWidth: 90
            horizontalAlignment: Text.AlignRight
            text: row.modelData.user
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 3
            elide: Text.ElideRight
        }
        StyledText {
            Layout.preferredWidth: 64
            horizontalAlignment: Text.AlignRight
            text: row.modelData.threads
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 3
        }
        StyledText {
            Layout.preferredWidth: 70
            horizontalAlignment: Text.AlignRight
            text: (row.modelData.cpu / row.cores).toFixed(1) + "%"
            color: row.modelData.cpu / row.cores >= 25 ? Theme.error : Theme.text
            font.pixelSize: Theme.fontSizeSmall - 2
            font.weight: Theme.fontWeightMedium
        }
        StyledText {
            Layout.preferredWidth: 96
            horizontalAlignment: Text.AlignRight
            text: row.memText
            font.pixelSize: Theme.fontSizeSmall - 2
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: row.picked()
    }
}
