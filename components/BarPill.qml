import QtQuick
import qs.theme
import qs.config
import qs.state

// Bar pill: background, hover highlight and animated width, drawn in the
// bar style from the settings (Theme.barStyle, Theme.barCompact).
// Content goes into a Row; clicks and the wheel are exposed as signals.
Rectangle {
    id: pill

    default property alias content: row.data
    property alias spacing: row.spacing
    property bool interactive: false
    property real hPadding: Theme.barPad
    // Compact bar: elements drop their secondary text
    readonly property bool compact: Theme.barCompact
    // Level 0..1 (volume, charge…) partially fills the background
    property real level: -1
    property color levelColor: Theme.barAccent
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
    color: interactive && hovered ? Theme.pillHover : Theme.pillFill
    border.width: 1
    border.color: Theme.pillBorder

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

    // Without a background (flat) the level is a line under the content
    readonly property bool levelLine: Theme.barStyle === "flat"

    Rectangle {
        id: levelFill
        visible: pill.level >= 0
        anchors.left: parent.left
        anchors.leftMargin: pill.levelLine ? pill.hPadding : 0
        anchors.bottom: parent.bottom
        anchors.bottomMargin: pill.levelLine ? 1 : 0
        height: pill.levelLine ? 2 : parent.height
        radius: pill.levelLine ? 1 : pill.radius
        width: pill.levelLine ? (pill.width - pill.hPadding * 2) * Math.max(0, Math.min(1, pill.level)) : Math.max(height, pill.width * Math.max(0, Math.min(1, pill.level)))
        color: Qt.alpha(pill.levelColor, pill.levelLine ? 0.7 : 0.18)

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
        if (hovered && tooltip !== "" && Config.barTooltips) {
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
        spacing: Theme.barGap
    }
}
