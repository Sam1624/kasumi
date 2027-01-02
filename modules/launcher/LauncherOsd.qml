import QtQuick
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components

// The OSD in the launcher's search field: volume, brightness, lock keys, layout.
Item {
    id: pill

    property bool shown: false

    implicitWidth: shown ? content.implicitWidth + 20 : 0
    implicitHeight: 30
    clip: true
    opacity: shown ? 1 : 0

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Theme.animSlow
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curveEmphasized
        }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: Theme.animNormal
        }
    }

    OsdInfo {
        id: info
        kind: LauncherState.osdKind || "volume"
    }

    Connections {
        target: LauncherState
        function onOsdStampChanged() {
            pill.shown = true;
            hide.restart();
        }
        function onOpenChanged() {
            pill.shown = false;
        }
    }

    Timer {
        id: hide
        interval: Config.osdTimeout
        onTriggered: pill.shown = false
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.panel
    }

    Row {
        id: content
        anchors.verticalCenter: parent.verticalCenter
        x: 10
        spacing: 8

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: info.icon
            color: info.toggleOn ? Theme.accent : Theme.subtext
            font.family: Theme.iconFontFamily
            font.pixelSize: 16
        }

        Rectangle {
            visible: info.isLevel
            anchors.verticalCenter: parent.verticalCenter
            width: 80
            height: 6
            radius: 3
            color: Theme.surface

            Rectangle {
                height: parent.height
                radius: parent.radius
                width: Math.max(height, parent.width * Math.max(0, Math.min(1, info.value)))
                color: Theme.accent

                Behavior on width {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: info.isLevel ? Math.round(info.value * 100) + "%" : (info.kind === "layout" ? KeyboardLayout.layout : info.label + " " + (info.toggleOn ? I18n.tr("common.on") : I18n.tr("common.off")))
            font.pixelSize: Theme.fontSizeSmall - 2
            font.weight: Theme.fontWeightBold
        }
    }
}
