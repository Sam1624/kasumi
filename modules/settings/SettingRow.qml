import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.state
import qs.services
import qs.components
import "glyphs.js" as G

// A setting: glyph, title, optional description and a control on the right.
// skey ties the row to the search index: when it is the search target the
// page scrolls to it and the row flashes.
Item {
    id: row

    property string icon: ""
    property string title: ""
    property string description: ""
    property string skey: ""
    // Shows a reset button when the value differs from the built-in one
    property bool modified: false
    default property alias control: trail.data
    signal resetRequested

    readonly property bool lit: skey !== "" && PopupState.settingsHighlight === skey

    Layout.fillWidth: true
    implicitHeight: Math.max(50, textCol.implicitHeight + 18, trail.implicitHeight + 14)
    opacity: enabled ? 1 : 0.45

    function findFlick() {
        let p = row.parent;
        while (p && p.objectName !== "settingsFlick")
            p = p.parent;
        return p;
    }

    function reveal() {
        const f = findFlick();
        if (f)
            f.scrollToItem(row);
        flash.restart();
    }

    onLitChanged: if (lit)
        Qt.callLater(reveal)
    Component.onCompleted: if (lit)
        revealLater.start()

    // A freshly loaded page needs a moment to lay out before it can scroll
    Timer {
        id: revealLater
        interval: 260
        onTriggered: row.reveal()
    }

    Rectangle {
        id: wash
        anchors.fill: parent
        radius: Theme.innerRadius
        color: Theme.accent
        opacity: 0
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.innerRadius
        color: Theme.text
        opacity: hover.hovered && row.enabled ? 0.03 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animFast
            }
        }
    }

    HoverHandler {
        id: hover
    }

    SequentialAnimation {
        id: flash
        NumberAnimation {
            target: wash
            property: "opacity"
            to: 0.22
            duration: Theme.animNormal
        }
        PauseAnimation {
            duration: 700
        }
        NumberAnimation {
            target: wash
            property: "opacity"
            to: 0
            duration: 900
            easing.type: Easing.InOutQuad
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 12

        Rectangle {
            visible: row.icon !== ""
            Layout.preferredWidth: 34
            Layout.preferredHeight: 34
            radius: 11
            color: Qt.alpha(Theme.text, 0.06)

            StyledText {
                anchors.centerIn: parent
                text: row.icon
                color: Theme.accent
                font.family: Theme.iconFontFamily
                font.pixelSize: 17
            }
        }

        ColumnLayout {
            id: textCol
            Layout.fillWidth: true
            spacing: 1

            StyledText {
                Layout.fillWidth: true
                text: row.title
                font.pixelSize: Theme.fontSizeSmall - 1
                font.weight: Theme.fontWeightMedium
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                visible: row.description !== ""
                text: row.description
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 3
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }

        IconButton {
            visible: row.modified
            size: 26
            iconSize: 13
            icon: G.restore
            idleColor: "transparent"
            onClicked: row.resetRequested()
        }

        RowLayout {
            id: trail
            spacing: 8
        }
    }
}
