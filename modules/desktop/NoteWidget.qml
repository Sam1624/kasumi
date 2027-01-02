import QtQuick
import qs.theme
import qs.services
import qs.components

// A sticky note: click the text to write, Escape to finish. Drag it by the
// title to move it.
Item {
    id: root

    property var opts: ({})
    readonly property bool wantsKeyboard: true
    readonly property int textSize: opts.textSize === "small" ? 13 : (opts.textSize === "large" ? 18 : 15)

    implicitWidth: 260
    implicitHeight: 200

    Row {
        id: head
        width: parent.width
        spacing: 8

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: "\uDB84\uDDD7"
            color: Theme.accent
            font.family: Theme.iconFontFamily
            font.pixelSize: 16
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.tr("desktop.note.title")
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Theme.fontWeightBold
        }
    }

    Flickable {
        id: flick
        anchors.top: head.bottom
        anchors.topMargin: 10
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        contentHeight: edit.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        TextEdit {
            id: edit
            width: flick.width
            text: Demo.active ? Demo.noteText : Persist.get("desktopNote", "")
            color: Theme.text
            selectionColor: Qt.alpha(Theme.accent, 0.4)
            selectedTextColor: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: root.textSize
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            onTextChanged: saveTimer.restart()
            onCursorRectangleChanged: {
                if (cursorRectangle.y < flick.contentY)
                    flick.contentY = cursorRectangle.y;
                else if (cursorRectangle.y + cursorRectangle.height > flick.contentY + flick.height)
                    flick.contentY = cursorRectangle.y + cursorRectangle.height - flick.height;
            }
            Keys.onEscapePressed: focus = false
        }

        StyledText {
            width: flick.width
            visible: edit.text === "" && !edit.activeFocus
            text: I18n.tr("desktop.note.placeholder")
            color: Theme.subtext
            font.pixelSize: root.textSize
            wrapMode: Text.WordWrap
        }
    }

    Timer {
        id: saveTimer
        interval: 600
        onTriggered: if (!Demo.active)
            Persist.set("desktopNote", edit.text)
    }

    // Typing breaks the binding of the text, so switching modes sets it again
    Connections {
        target: Demo
        function onActiveChanged() {
            saveTimer.stop();
            edit.text = Demo.active ? Demo.noteText : Persist.get("desktopNote", "");
        }
    }
}
