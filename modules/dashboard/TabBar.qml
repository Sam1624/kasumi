import QtQuick
import qs.theme
import qs.components

// Tabs as glyphs; the current one opens up to show its label on a glass pill
// that glides after it, casting a soft accent light. The wheel steps through the tabs.
Item {
    id: bar

    property var tabs: []          // [{ icon, label }]
    property int current: 0
    signal selected(int index)

    readonly property Item currentItem: rep.count > current ? rep.itemAt(current) : null

    implicitWidth: row.implicitWidth
    implicitHeight: 36

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const next = bar.current + (event.angleDelta.y < 0 ? 1 : -1);
            if (next >= 0 && next < bar.tabs.length)
                bar.selected(next);
        }
    }

    // The accent light the pill casts, following it
    Glow {
        x: pill.x - 14
        y: -10
        width: pill.width + 28
        height: bar.height + 20
        color: Theme.accent
        strength: 0.22
    }

    // Glass pill under the current tab: accent tint, rim and a lit top edge
    Rectangle {
        id: pill
        x: bar.currentItem ? bar.currentItem.x : 0
        width: bar.currentItem ? bar.currentItem.width : 0
        height: bar.height
        radius: height / 2
        color: Qt.alpha(Theme.accent, 0.17)
        border.width: 1
        border.color: Qt.alpha(Theme.accent, 0.38)

        Rectangle {
            x: parent.radius * 0.7
            width: parent.width - parent.radius * 1.4
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: Qt.alpha(Theme.text, 0.45)
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }

        Behavior on x {
            NumberAnimation {
                duration: Theme.animPanel
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Theme.animPanel
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }
    }

    Row {
        id: row
        height: parent.height
        spacing: 2

        Repeater {
            id: rep
            model: bar.tabs

            delegate: Item {
                id: tab
                required property var modelData
                required property int index
                readonly property bool active: bar.current === index
                property real labelW: active ? label.implicitWidth + 8 : 0

                height: row.height
                width: 40 + labelW

                Behavior on labelW {
                    NumberAnimation {
                        duration: Theme.animPanel
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curveEmphasized
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: Theme.text
                    opacity: tabArea.containsMouse && !tab.active ? 0.06 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }
                }

                StyledText {
                    id: glyph
                    x: tab.active ? 13 : (40 - width) / 2
                    anchors.verticalCenter: parent.verticalCenter
                    text: tab.modelData.icon
                    color: tab.active ? Theme.accent : (tabArea.containsMouse ? Theme.text : Theme.subtext)
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 17
                    scale: tabArea.pressed ? 0.85 : 1

                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.animPanel
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.curveEmphasized
                        }
                    }
                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.animNormal
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animFast
                            easing.type: Easing.OutBack
                        }
                    }
                }

                Item {
                    anchors.left: glyph.right
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: tab.labelW
                    height: label.implicitHeight
                    clip: true

                    StyledText {
                        id: label
                        text: tab.modelData.label
                        color: Theme.accent
                        font.pixelSize: Theme.fontSizeSmall - 1
                        font.weight: Theme.fontWeightBold
                        opacity: tab.active ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.animNormal
                            }
                        }
                    }
                }

                MouseArea {
                    id: tabArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: bar.selected(tab.index)
                }
            }
        }
    }
}
