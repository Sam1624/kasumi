import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "glyphs.js" as G

// Pick one of many options: [{ value, label, detail? }]. Long lists get a
// filter field. The list opens in a popup inside the window.
Rectangle {
    id: dd

    property var options: []
    property var value
    property string placeholder: "—"
    property real preferredWidth: 220
    property int searchThreshold: 10
    signal picked(var value)

    readonly property var current: options.find(o => o.value === value)
    property string filter: ""
    readonly property var shownOptions: {
        const q = filter.trim().toLowerCase();
        if (q === "")
            return options;
        return options.filter(o => String(o.label).toLowerCase().indexOf(q) >= 0 || String(o.value).toLowerCase().indexOf(q) >= 0 || (o.detail && String(o.detail).toLowerCase().indexOf(q) >= 0));
    }

    implicitWidth: preferredWidth
    implicitHeight: 34
    radius: 12
    color: Qt.alpha(Theme.text, area.containsMouse || popup.opened ? 0.09 : 0.05)

    Behavior on color {
        ColorAnimation {
            duration: Theme.animFast
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 8
        spacing: 6

        StyledText {
            Layout.fillWidth: true
            text: dd.current ? dd.current.label : (dd.value !== undefined && dd.value !== "" ? String(dd.value) : dd.placeholder)
            font.pixelSize: Theme.fontSizeSmall - 1
            elide: Text.ElideRight
        }

        StyledText {
            text: G.menuDown
            color: Theme.subtext
            font.family: Theme.iconFontFamily
            font.pixelSize: 16
            rotation: popup.opened ? 180 : 0

            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.animNormal
                }
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: popup.opened ? popup.close() : popup.open()
    }

    Popup {
        id: popup

        readonly property bool searchable: dd.options.length > dd.searchThreshold

        y: dd.height + 6
        width: Math.max(dd.width, 220)
        height: Math.min(360, list.contentHeight + (searchable ? 46 : 0) + 12)
        padding: 6
        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        onOpened: {
            dd.filter = "";
            if (searchable)
                search.input.forceActiveFocus();
            const i = dd.shownOptions.findIndex(o => o.value === dd.value);
            if (i >= 0)
                list.positionViewAtIndex(i, ListView.Center);
        }

        enter: Transition {
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: Theme.animFast
            }
            NumberAnimation {
                property: "scale"
                from: 0.96
                to: 1
                duration: Theme.animNormal
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }
        exit: Transition {
            NumberAnimation {
                property: "opacity"
                to: 0
                duration: Theme.animFast
            }
        }

        background: Rectangle {
            color: Theme.overlay
            radius: Theme.innerRadius + 2
            border.width: 1
            border.color: Theme.outline
        }

        contentItem: ColumnLayout {
            spacing: 6

            InputField {
                id: search
                Layout.fillWidth: true
                visible: popup.searchable
                icon: G.magnify
                placeholder: I18n.tr("prefs.filter")
                liveUpdate: true
                onCommitted: t => dd.filter = t
                onAccepted: if (dd.shownOptions.length > 0) {
                    dd.picked(dd.shownOptions[0].value);
                    popup.close();
                }
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: dd.shownOptions
                boundsBehavior: Flickable.StopAtBounds
                spacing: 1

                delegate: Rectangle {
                    id: opt
                    required property var modelData
                    readonly property bool on: modelData.value === dd.value

                    width: list.width
                    height: 34
                    radius: 10
                    color: on ? Theme.tonal : (optArea.containsMouse ? Qt.alpha(Theme.text, 0.07) : "transparent")

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        StyledText {
                            Layout.fillWidth: true
                            text: opt.modelData.label
                            color: opt.on ? Theme.accent : Theme.text
                            font.pixelSize: Theme.fontSizeSmall - 1
                            font.weight: opt.on ? Theme.fontWeightBold : Theme.fontWeightNormal
                            elide: Text.ElideRight
                        }

                        StyledText {
                            visible: !!opt.modelData.detail
                            text: opt.modelData.detail || ""
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 3
                        }
                    }

                    MouseArea {
                        id: optArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            dd.picked(opt.modelData.value);
                            popup.close();
                        }
                    }
                }
            }
        }
    }
}
