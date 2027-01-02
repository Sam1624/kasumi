import QtQuick
import qs.theme
import qs.services
import qs.components

// Synced lyrics: the line being sung is lit and kept in the middle
Item {
    id: root

    property var opts: ({})
    readonly property int textSize: opts.textSize === "small" ? 13 : (opts.textSize === "large" ? 18 : 15)
    readonly property bool alignLeft: opts.align === "left"
    readonly property string statusText: {
        if (!Media.hasPlayer)
            return I18n.tr("lyrics.idle");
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
    readonly property bool hasLines: Media.hasPlayer && (Lyrics.status === "synced" || Lyrics.status === "plain")

    implicitWidth: 400
    implicitHeight: 260

    Watch {
        target: Media
    }
    Watch {
        target: Lyrics
    }

    Row {
        id: head
        visible: root.opts.header !== false
        height: visible ? implicitHeight : 0
        width: parent.width
        spacing: 8

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: "\uDB81\uDF5A"
            color: Theme.accent
            font.family: Theme.iconFontFamily
            font.pixelSize: 16
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 24
            text: Media.hasPlayer ? Media.displayTitle + "  ·  " + Media.displayArtist : I18n.tr("lyrics.title")
            color: Theme.subtext
            font.pixelSize: 12
            font.weight: Theme.fontWeightMedium
            elide: Text.ElideRight
        }
    }

    ListView {
        id: list
        anchors.top: head.bottom
        anchors.topMargin: head.visible ? 10 : 0
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        interactive: false
        visible: root.hasLines
        model: root.hasLines ? Lyrics.lines : []
        spacing: 8
        currentIndex: Lyrics.currentIndex
        highlightRangeMode: Lyrics.synced ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
        preferredHighlightBegin: height / 2 - 18
        preferredHighlightEnd: height / 2 + 18
        highlightMoveDuration: 500
        highlightMoveVelocity: -1

        delegate: StyledText {
            required property var modelData
            required property int index
            readonly property int dist: Lyrics.synced && list.currentIndex >= 0 ? Math.abs(index - list.currentIndex) : 0
            readonly property bool current: Lyrics.synced && index === list.currentIndex

            width: list.width
            horizontalAlignment: root.alignLeft ? Text.AlignLeft : Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: modelData.text !== "" ? modelData.text : "\u266A"
            // The line being sung takes the wallpaper's accent, as in the
            // dashboard card; the rest fade out by distance
            color: current ? Theme.accent : Theme.text
            font.pixelSize: current ? root.textSize + 5 : root.textSize
            font.weight: current ? Font.Bold : Font.Normal
            opacity: Lyrics.synced ? Math.max(0.15, 1 - dist * 0.28) : 0.85

            Behavior on opacity {
                NumberAnimation {
                    duration: 400
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: 400
                }
            }
        }
    }

    // Unsynced lyrics scroll along with the track instead
    Binding {
        target: list
        property: "contentY"
        when: root.hasLines && !Lyrics.synced
        value: list.originY + Media.progress * Math.max(0, list.contentHeight - list.height)
    }

    StyledText {
        anchors.centerIn: list
        width: parent.width - 40
        visible: !root.hasLines
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.statusText
        color: Theme.subtext
    }
}
