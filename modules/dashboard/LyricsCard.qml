import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

DashCard {
    id: card

    property bool active: false

    readonly property string statusText: {
        switch (Lyrics.status) {
        case "loading":
            return I18n.tr("lyrics.searching");
        case "none":
            return I18n.tr("lyrics.notFound");
        case "error":
            return I18n.tr("lyrics.offline");
        case "idle":
            return I18n.tr("lyrics.idle");
        case "off":
            return I18n.tr("lyrics.off");
        default:
            return "";
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.cardPad
        spacing: 6

        DashLabel {
            Layout.fillWidth: true
            icon: "󰍡"
            title: I18n.tr("lyrics.title")
            trailing: Lyrics.status === "synced" ? I18n.tr("lyrics.synced") : (Lyrics.status === "plain" ? I18n.tr("lyrics.plain") : "")
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: list
                anchors.fill: parent
                clip: true
                visible: Lyrics.status === "synced" || Lyrics.status === "plain"
                model: Lyrics.lines
                spacing: 6
                boundsBehavior: Flickable.StopAtBounds
                currentIndex: Lyrics.currentIndex
                highlightRangeMode: Lyrics.synced ? ListView.ApplyRange : ListView.NoHighlightRange
                preferredHighlightBegin: height / 2 - 16
                preferredHighlightEnd: height / 2 + 16
                highlightMoveDuration: 450
                highlightMoveVelocity: -1
                highlightFollowsCurrentItem: true
                header: Item {
                    height: Lyrics.synced ? list.height / 2 - 16 : 0
                }
                footer: Item {
                    height: Lyrics.synced ? list.height / 2 - 16 : 0
                }

                delegate: Item {
                    id: line
                    required property var modelData
                    required property int index
                    readonly property bool current: index === Lyrics.currentIndex
                    readonly property int distance: Lyrics.synced && Lyrics.currentIndex >= 0 ? Math.abs(index - Lyrics.currentIndex) : 0

                    width: list.width
                    height: lineText.implicitHeight + 2

                    StyledText {
                        id: lineText
                        width: parent.width
                        text: line.modelData.text === "" ? "♪" : line.modelData.text
                        wrapMode: Text.Wrap
                        horizontalAlignment: Text.AlignHCenter
                        color: line.current ? Theme.accent : Theme.text
                        font.pixelSize: line.current ? Theme.fontSizeNormal + 2 : Theme.fontSizeSmall - 1
                        font.weight: line.current ? Theme.fontWeightBold : Theme.fontWeightMedium
                        opacity: !Lyrics.synced ? 0.85 : (line.current ? 1 : Math.max(0.18, 0.6 - line.distance * 0.12))

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animNormal
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.animNormal
                            }
                        }
                        Behavior on font.pixelSize {
                            NumberAnimation {
                                duration: Theme.animNormal
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: Lyrics.synced && Media.canSeek
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: Media.seekTo(line.modelData.time / Media.length)
                    }
                }
            }

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 28
                visible: list.visible
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: Theme.surface
                    }
                    GradientStop {
                        position: 1
                        color: Qt.alpha(Theme.surface, 0)
                    }
                }
            }
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 28
                visible: list.visible
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: Qt.alpha(Theme.surface, 0)
                    }
                    GradientStop {
                        position: 1
                        color: Theme.surface
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                width: parent.width - 20
                spacing: 8
                visible: !list.visible

                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Lyrics.status === "error" ? "󰖪" : (Lyrics.status === "loading" ? "󰑓" : "󰎈")
                    color: Theme.accent
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 28
                    opacity: 0.8

                    RotationAnimation on rotation {
                        running: Lyrics.status === "loading" && card.active
                        from: 0
                        to: 360
                        duration: 1100
                        loops: Animation.Infinite
                        onRunningChanged: if (!running)
                            parent.rotation = 0
                    }
                }

                StyledText {
                    width: parent.width
                    text: card.statusText
                    color: Theme.subtext
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSizeSmall - 3
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: Lyrics.status === "error" || Lyrics.status === "none"
                    implicitWidth: retryText.implicitWidth + 20
                    implicitHeight: 24
                    radius: 12
                    color: retryArea.containsMouse ? Theme.overlay : Qt.alpha(Theme.overlay, 0.5)

                    StyledText {
                        id: retryText
                        anchors.centerIn: parent
                        text: I18n.tr("common.retry")
                        font.pixelSize: Theme.fontSizeSmall - 3
                    }

                    MouseArea {
                        id: retryArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Lyrics.reload(true)
                    }
                }
            }
        }
    }
}
