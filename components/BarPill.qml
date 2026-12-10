import QtQuick
import qs.theme
import qs.state

// Bar pill: background, hover highlight and animated width.
// Content goes into a Row; clicks and the wheel are exposed as signals.
Rectangle {
    id: pill

    default property alias content: row.data
    property alias spacing: row.spacing
    property bool interactive: false
    property real hPadding: Theme.padding
    // Level 0..1 (volume, charge…) partially fills the background
    property real level: -1
    property color levelColor: Theme.accent
    property string tooltip: ""
    readonly property bool hovered: area.containsMouse
    readonly property bool pressed: area.pressed

    signal clicked(int button)
    signal wheel(int delta)

    implicitWidth: row.implicitWidth + hPadding * 2
    implicitHeight: Theme.barHeight
    radius: height / 2
    scale: interactive && pressed ? 0.96 : 1.0

    Behavior on scale {
        NumberAnimation {
            duration: Theme.animFast
            easing.type: Easing.OutCubic
        }
    }
    color: interactive && hovered ? Theme.surfaceHover : Theme.surface

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }
    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    Rectangle {
        id: levelFill
        visible: pill.level >= 0
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        radius: pill.radius
        width: Math.max(height, pill.width * Math.max(0, Math.min(1, pill.level)))
        color: Qt.alpha(pill.levelColor, 0.18)

        Behavior on width {
            NumberAnimation {
                duration: Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: Theme.animNormal
            }
        }
    }

    Timer {
        id: tipDelay
        interval: 550
        onTriggered: BarTooltip.show(pill, pill.tooltip)
    }
    onTooltipChanged: if (BarTooltip.shown && BarTooltip.owner === pill)
        BarTooltip.show(pill, tooltip)
    onHoveredChanged: {
        if (hovered && tooltip !== "") {
            tipDelay.restart();
        } else {
            tipDelay.stop();
            BarTooltip.hide(pill);
        }
    }
    onPressedChanged: if (pressed) {
        tipDelay.stop();
        BarTooltip.hide(pill);
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: pill.interactive ? (Qt.LeftButton | Qt.RightButton | Qt.MiddleButton) : Qt.NoButton
        cursorShape: pill.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: mouse => pill.clicked(mouse.button)
        onWheel: event => pill.wheel(event.angleDelta.y)
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.spacing
    }
}
