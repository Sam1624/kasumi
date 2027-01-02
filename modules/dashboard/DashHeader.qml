import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.state
import qs.services
import qs.components

// One row: the tabs on the left, the panel actions in a pill on the right.
RowLayout {
    id: header

    property var tabs: []
    property int current: 0
    signal selected(int index)
    signal powerRequested
    signal editRequested
    property bool showEdit: false
    property bool editActive: false

    spacing: 10

    TabBar {
        Layout.alignment: Qt.AlignVCenter
        tabs: header.tabs
        current: header.current
        onSelected: index => header.selected(index)
    }

    Item {
        Layout.fillWidth: true
    }

    Rectangle {
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: actions.implicitWidth + 8
        implicitHeight: 36
        radius: height / 2
        color: Theme.glassFill
        border.width: 1
        border.color: Theme.glassRim

        Behavior on implicitWidth {
            NumberAnimation {
                duration: Theme.animSlow
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }

        Row {
            id: actions
            anchors.centerIn: parent
            spacing: 2

            HeaderButton {
                visible: header.showEdit
                icon: "\uDB80\uDFEB"
                active: header.editActive
                onClicked: header.editRequested()
            }

            HeaderButton {
                icon: PopupState.dashboardPinned ? "\uDB81\uDC03" : "\uDB82\uDD31"
                active: PopupState.dashboardPinned
                onClicked: PopupState.dashboardPinned = !PopupState.dashboardPinned
            }

            HeaderButton {
                icon: "\uDB81\uDC93"
                onClicked: {
                    PopupState.closeAll();
                    PopupState.openSettings("");
                }
            }

            HeaderButton {
                icon: "\uDB80\uDF3E"
                onClicked: {
                    PopupState.closeAll();
                    Session.run("lock");
                }
            }

            HeaderButton {
                icon: "\uDB81\uDC25"
                hoverTint: Theme.error
                onClicked: header.powerRequested()
            }
        }
    }
}
