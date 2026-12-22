import QtQuick
import qs.theme
import qs.components

// Single-line text input. Shows `text` until edited; committed(text) on
// Enter or when focus leaves, Escape restores the original.
Rectangle {
    id: field

    property string text: ""
    property string placeholder: ""
    property string icon: ""
    property bool password: false
    property bool liveUpdate: false
    property alias input: textInput
    signal committed(string text)
    signal edited(string text)
    signal accepted
    signal upPressed
    signal downPressed

    implicitWidth: 260
    implicitHeight: 34
    radius: 12
    color: Qt.alpha(Theme.text, textInput.activeFocus ? 0.08 : 0.05)
    border.width: 1
    border.color: textInput.activeFocus ? Qt.alpha(Theme.accent, 0.7) : "transparent"

    Behavior on border.color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    onTextChanged: if (!textInput.activeFocus)
        textInput.text = text

    StyledText {
        id: glyph
        visible: field.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: 11
        anchors.verticalCenter: parent.verticalCenter
        text: field.icon
        color: Theme.subtext
        font.family: Theme.iconFontFamily
        font.pixelSize: 14
    }

    TextInput {
        id: textInput
        anchors.left: field.icon !== "" ? glyph.right : parent.left
        anchors.leftMargin: field.icon !== "" ? 8 : 12
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: field.text
        color: Theme.text
        selectionColor: Qt.alpha(Theme.accent, 0.4)
        selectedTextColor: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeSmall - 1
        echoMode: field.password ? TextInput.Password : TextInput.Normal
        clip: true
        selectByMouse: true

        onTextEdited: {
            field.edited(text);
            if (field.liveUpdate)
                field.committed(text);
        }
        onAccepted: {
            if (!field.liveUpdate)
                field.committed(text);
            field.accepted();
        }
        onActiveFocusChanged: if (!activeFocus && !field.liveUpdate && text !== field.text)
            field.committed(text)
        Keys.onUpPressed: field.upPressed()
        Keys.onDownPressed: field.downPressed()
        Keys.onEscapePressed: event => {
            if (text !== field.text) {
                text = field.text;
                event.accepted = true;
            } else {
                event.accepted = false;
            }
        }

        StyledText {
            anchors.fill: parent
            visible: textInput.text === "" && !textInput.activeFocus
            text: field.placeholder
            color: Qt.alpha(Theme.subtext, 0.7)
            font.pixelSize: textInput.font.pixelSize
            elide: Text.ElideRight
        }
    }
}
