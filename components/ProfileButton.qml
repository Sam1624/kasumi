import QtQuick
import QtQuick.Layouts
import qs.theme

Rectangle {
    id: pb
    property string icon: ""
    property string label: ""
    property bool active: false
    signal clicked

    implicitHeight: 54
    radius: active ? Theme.innerRadius : height / 2.6
    color: active ? Theme.accent : (pbArea.containsMouse ? Qt.alpha(Theme.text, 0.09) : Qt.alpha(Theme.text, 0.04))
    scale: pbArea.pressed ? 0.96 : 1.0

    Behavior on color {
        ColorAnimation {
            duration: Theme.animNormal
        }
    }
    Behavior on radius {
        NumberAnimation {
            duration: Theme.animSlow
            easing.type: Easing.OutBack
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: 60
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 2

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: pb.icon
            color: pb.active ? Theme.base : Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeNormal + 2
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: pb.label
            color: pb.active ? Theme.base : Theme.subtext
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall - 3
            font.weight: Theme.fontWeightMedium
        }
    }

    MouseArea {
        id: pbArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: pb.clicked()
    }
}
