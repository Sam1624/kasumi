import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

// Compact button: glyph and/or text on a pill. primary = accent fill,
// danger = error tint.
Rectangle {
    id: btn

    property string icon: ""
    property string text: ""
    property bool primary: false
    property bool danger: false
    property bool active: false
    property bool enabledBtn: true
    signal clicked

    readonly property color fg: primary || active ? Theme.base : (danger ? Theme.error : Theme.text)

    implicitHeight: 32
    implicitWidth: row.implicitWidth + (text !== "" ? 28 : 16)
    radius: height / 2
    opacity: enabledBtn ? 1 : 0.4
    color: {
        if (primary || active)
            return area.containsMouse && enabledBtn ? Qt.lighter(Theme.accent, 1.08) : Theme.accent;
        const tint = danger ? Theme.error : Theme.text;
        return Qt.alpha(tint, area.containsMouse && enabledBtn ? (danger ? 0.2 : 0.11) : (danger ? 0.1 : 0.06));
    }
    scale: area.pressed && enabledBtn ? 0.95 : 1

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Theme.animFast
            easing.type: Easing.OutBack
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 7

        StyledText {
            visible: btn.icon !== ""
            text: btn.icon
            color: btn.fg
            font.family: Theme.iconFontFamily
            font.pixelSize: 15
        }

        StyledText {
            visible: btn.text !== ""
            text: btn.text
            color: btn.fg
            font.pixelSize: Theme.fontSizeSmall - 2
            font.weight: Theme.fontWeightMedium
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: btn.enabledBtn ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (btn.enabledBtn)
            btn.clicked()
    }
}
