pragma ComponentBehavior: Bound
import QtQuick
import qs.theme
import qs.components

// Panel with tiles for themes and backgrounds. An entry is
// { id, name, colors } for a theme or { id, name, image, video } for a file.
Rectangle {
    id: root

    property string title: ""
    property string hint: ""
    property var entries: []
    property string current: ""
    property bool open: false
    readonly property int tileWidth: 164
    readonly property int tileHeight: 124
    signal picked(string id)

    width: tileWidth * 3 + 28
    height: Math.min(parent ? parent.height * 0.72 : 600, header.height + grid.contentHeight + (hint !== "" ? footer.height + 10 : 0) + 34)
    radius: 22
    color: Qt.alpha(Theme.base, 0.92)
    border.width: 1
    border.color: Qt.alpha(Theme.text, 0.08)
    opacity: open ? 1 : 0
    visible: opacity > 0
    scale: open ? 1 : 0.96
    transformOrigin: Item.TopRight

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.animNormal
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }
    }

    // Clicks on the panel must not close it
    MouseArea {
        anchors.fill: parent
    }

    StyledText {
        id: header
        x: 20
        y: 14
        text: root.title
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Theme.fontWeightBold
    }

    GridView {
        id: grid
        anchors.top: header.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.bottom: root.hint !== "" ? footer.top : parent.bottom
        anchors.bottomMargin: 10
        clip: true
        cellWidth: root.tileWidth
        cellHeight: root.tileHeight
        boundsBehavior: Flickable.StopAtBounds
        model: root.entries

        delegate: Item {
            id: tile
            required property var modelData
            readonly property bool active: modelData.id === root.current
            readonly property var colors: modelData.colors ?? null

            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                id: frame
                anchors.horizontalCenter: parent.horizontalCenter
                y: 4
                width: parent.width - 12
                height: 86
                radius: 12
                color: tile.colors ? tile.colors.background : Theme.overlay
                border.width: 2
                border.color: tile.active ? Theme.accent : Qt.alpha(Theme.text, area.containsMouse ? 0.35 : 0.08)

                // Theme: its colours in miniature
                Row {
                    visible: tile.colors !== null
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 12

                    StyledText {
                        text: "12:"
                        color: tile.colors ? tile.colors.text : "white"
                        font.pixelSize: 26
                        font.weight: Font.Black
                    }
                    StyledText {
                        text: "45"
                        color: tile.colors ? tile.colors.accent : "white"
                        font.pixelSize: 26
                        font.weight: Font.Black
                    }
                }
                Row {
                    visible: tile.colors !== null
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 14
                    spacing: 6

                    Repeater {
                        model: tile.colors ? [tile.colors.accent, tile.colors.accent2, tile.colors.red, tile.colors.yellow, tile.colors.green] : []

                        Rectangle {
                            required property var modelData
                            width: 11
                            height: 11
                            radius: 6
                            color: modelData
                        }
                    }
                }

                // Background: thumbnail, or an icon until there is one
                StyledText {
                    anchors.centerIn: parent
                    visible: tile.colors === null && thumb.status !== Image.Ready
                    text: tile.modelData.id === "" ? "󰖔" : (tile.modelData.video ? "󰕧" : "󰋩")
                    color: Theme.accent
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 30
                }
                Image {
                    id: thumb
                    property int attempt: 0
                    anchors.fill: parent
                    anchors.margins: 3
                    source: tile.modelData.image ? tile.modelData.image + (attempt > 0 ? "?" + attempt : "") : ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 320
                    asynchronous: true
                    cache: false
                }
                // Thumbnails of new videos are made while the login screen is open
                Timer {
                    interval: 1500
                    repeat: true
                    running: root.open && thumb.status === Image.Error && thumb.attempt < 20
                    onTriggered: thumb.attempt += 1
                }
            }

            StyledText {
                anchors.top: frame.bottom
                anchors.topMargin: 5
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 16
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideMiddle
                text: tile.modelData.name
                color: tile.active ? Theme.accent : Theme.text
                font.pixelSize: Theme.fontSizeSmall - 2
                font.weight: Theme.fontWeightMedium
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(tile.modelData.id)
            }
        }
    }

    StyledText {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 20
        anchors.bottomMargin: 14
        visible: root.hint !== ""
        text: root.hint
        wrapMode: Text.Wrap
        color: Qt.alpha(Theme.text, 0.6)
        font.pixelSize: Theme.fontSizeSmall - 3
    }
}
