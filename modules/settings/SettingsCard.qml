import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.state
import qs.components

// Card holding a group of settings, with an optional section label.
DashCard {
    id: card

    property string icon: ""
    property string title: ""
    property string trailing: ""
    property int spacing: 2
    default property alias content: body.data
    // Extra controls next to the label
    property alias labelActions: labelRow.data

    Layout.fillWidth: true
    implicitHeight: col.implicitHeight + Theme.cardPad * 2
    pulse: PopupState.settingsPulse

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.cardPad
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 2
            visible: card.title !== ""
            spacing: 6

            DashLabel {
                Layout.fillWidth: true
                icon: card.icon
                title: card.title
                trailing: card.trailing
            }

            RowLayout {
                id: labelRow
                spacing: 4
            }
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: card.spacing
        }
    }
}
