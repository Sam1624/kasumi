import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components

RowLayout {
    id: header

    signal powerRequested
    signal editRequested
    property bool showEdit: false
    property bool editActive: false

    readonly property int hour: Time.hours
    readonly property string greeting: I18n.tr("dashboard.greeting." + (hour < 5 ? "night" : (hour < 12 ? "morning" : (hour < 18 ? "afternoon" : "evening"))))
    readonly property string userName: {
        const u = HostInfo.userName;
        return u ? u.charAt(0).toUpperCase() + u.slice(1) : "";
    }

    spacing: 12

    Item {
        Layout.preferredWidth: 46
        Layout.preferredHeight: 46

        Rectangle {
            id: avMask
            anchors.fill: parent
            radius: width / 2
            visible: false
            layer.enabled: true
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Theme.overlay
            visible: avImg.status !== Image.Ready

            StyledText {
                anchors.centerIn: parent
                text: ""
                color: Theme.accent
                font.pixelSize: 20
            }
        }

        Image {
            id: avImg
            anchors.fill: parent
            visible: false
            source: Config.avatarPath !== "" ? "file://" + Config.avatarPath : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 120
            sourceSize.height: 120
            asynchronous: true
        }

        MultiEffect {
            anchors.fill: parent
            source: avImg
            visible: avImg.status === Image.Ready
            maskEnabled: true
            maskSource: avMask
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: Theme.accent
            opacity: 0.6
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 1

        StyledText {
            Layout.fillWidth: true
            text: header.greeting + (header.userName !== "" ? ", " + header.userName : "")
            font.pixelSize: Theme.fontSizeLarge + 4
            font.weight: Theme.fontWeightBold
            elide: Text.ElideRight
        }

        StyledText {
            Layout.fillWidth: true
            text: I18n.date(Time.now, "dddd, d MMMM") + "  ·   " + HostInfo.uptimeText
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
            elide: Text.ElideRight
        }
    }

    IconButton {
        visible: header.showEdit
        size: 34
        iconSize: 15
        icon: "󰏫"
        active: header.editActive
        onClicked: header.editRequested()
    }

    IconButton {
        size: 34
        iconSize: 16
        icon: ""
        active: PopupState.dashboardPinned
        onClicked: PopupState.dashboardPinned = !PopupState.dashboardPinned
    }

    IconButton {
        size: 34
        iconSize: 16
        icon: ""
        onClicked: {
            PopupState.closeAll();
            Session.run("lock");
        }
    }

    IconButton {
        size: 34
        iconSize: 16
        icon: ""
        activeColor: Theme.error
        onClicked: header.powerRequested()
    }
}
