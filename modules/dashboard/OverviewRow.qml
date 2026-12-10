import QtQuick
import qs.theme
import qs.components

Item {
    id: row

    required property string key
    required property Item page
    property string title: ""
    default property alias content: holder.data

    readonly property bool isHidden: page.hidden.indexOf(key) >= 0
    readonly property int index: page.order.indexOf(key)

    width: page.width
    height: implicitHeight
    y: page.yOf(key)
    visible: page.isShown(key)

    Behavior on y {
        enabled: page.visible
        NumberAnimation {
            duration: Theme.animPanel
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curveEmphasized
        }
    }

    Item {
        id: holder
        anchors.fill: parent
        opacity: row.page.editMode && row.isHidden ? 0.3 : 1
        enabled: !row.page.editMode

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animNormal
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: Theme.tileRadius + 3
        color: "transparent"
        border.width: 2
        border.color: Qt.alpha(Theme.accent, row.isHidden ? 0.25 : 0.6)
        visible: opacity > 0
        opacity: row.page.editMode ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animNormal
            }
        }

        Rectangle {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 8
            implicitWidth: tools.implicitWidth + 12
            implicitHeight: 34
            radius: 17
            color: Theme.base
            border.width: 1
            border.color: Theme.outline

            Row {
                id: tools
                anchors.centerIn: parent
                spacing: 4

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.title
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 3
                    rightPadding: 4
                    leftPadding: 6
                }
                IconButton {
                    size: 26
                    iconSize: 13
                    icon: "󰁝"
                    enabledBtn: row.index > 0
                    onClicked: row.page.moveRow(row.key, -1)
                }
                IconButton {
                    size: 26
                    iconSize: 13
                    icon: "󰁅"
                    enabledBtn: row.index < row.page.order.length - 1
                    onClicked: row.page.moveRow(row.key, 1)
                }
                IconButton {
                    size: 26
                    iconSize: 13
                    icon: row.isHidden ? "󰈉" : "󰈈"
                    active: !row.isHidden
                    onClicked: row.page.toggleHidden(row.key)
                }
            }
        }
    }
}
