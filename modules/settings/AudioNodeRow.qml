import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme
import qs.services
import qs.components
import "glyphs.js" as G

// A PipeWire node with its volume: an output/input device (selectable as
// the default) or an application stream.
Rectangle {
    id: row

    required property var modelData
    property bool selectable: true
    property bool isDefault: false
    property string glyph: G.speaker
    signal makeDefault

    readonly property var node: modelData
    readonly property var a: node && node.audio ? node.audio : null
    readonly property var props: node && node.properties ? node.properties : ({})
    readonly property string label: selectable ? (node.description || node.nickname || node.name) : (props["application.name"] || node.description || node.name)
    readonly property string detail: selectable ? (props["device.bus"] || props["api.alsa.card.name"] || node.name) : (props["media.name"] || "")
    readonly property string appIcon: {
        if (selectable)
            return "";
        const ic = props["application.icon-name"] || props["application.process.binary"] || "";
        return ic !== "" ? Quickshell.iconPath(ic, true) : "";
    }

    Layout.fillWidth: true
    implicitHeight: 58
    radius: Theme.innerRadius
    color: isDefault ? Theme.tonal : (hover.hovered ? Qt.alpha(Theme.text, 0.04) : "transparent")

    HoverHandler {
        id: hover
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 12

        // Radio for devices, app icon for streams
        Item {
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28

            Rectangle {
                visible: row.selectable
                anchors.centerIn: parent
                width: 20
                height: 20
                radius: 10
                color: "transparent"
                border.width: 2
                border.color: row.isDefault ? Theme.accent : Theme.subtext

                Rectangle {
                    anchors.centerIn: parent
                    width: 10
                    height: 10
                    radius: 5
                    color: Theme.accent
                    visible: row.isDefault
                }
            }

            Image {
                id: icon
                anchors.fill: parent
                visible: !row.selectable && status === Image.Ready
                source: row.appIcon
                sourceSize.width: 56
                sourceSize.height: 56
            }

            StyledText {
                anchors.centerIn: parent
                visible: !row.selectable && icon.status !== Image.Ready
                text: row.glyph
                color: Theme.accent
                font.family: Theme.iconFontFamily
                font.pixelSize: 18
            }

            MouseArea {
                anchors.fill: parent
                enabled: row.selectable
                cursorShape: Qt.PointingHandCursor
                onClicked: row.makeDefault()
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            StyledText {
                Layout.fillWidth: true
                text: row.label
                font.pixelSize: Theme.fontSizeSmall - 1
                font.weight: row.isDefault ? Theme.fontWeightBold : Theme.fontWeightMedium
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: row.detail
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 4
                elide: Text.ElideRight
            }
        }

        IconButton {
            size: 30
            iconSize: 15
            icon: row.a && row.a.muted ? G.volumeOff : row.glyph
            idleColor: "transparent"
            active: row.a ? row.a.muted : false
            activeColor: Qt.alpha(Theme.error, 0.8)
            onClicked: if (row.a)
                row.a.muted = !row.a.muted
        }

        ValueSlider {
            preferredWidth: 200
            from: 0
            to: 1.5
            stepSize: 0.01
            value: row.a ? row.a.volume : 0
            format: v => Math.round(v * 100) + "%"
            onMoved: v => {
                if (!row.a)
                    return;
                row.a.muted = false;
                row.a.volume = v;
            }
        }
    }
}
