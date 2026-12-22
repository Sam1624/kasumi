import QtQuick
import qs.theme
import qs.components

// Tabs as glyphs; the current one opens up to show its label on a tonal pill
// that glides after it. The wheel steps through the tabs.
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

    Rectangle {
        id: pill
        x: bar.currentItem ? bar.currentItem.x : 0
        width: bar.currentItem ? bar.currentItem.width : 0
        height: bar.height
        radius: height / 2
        color: Theme.tonal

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
