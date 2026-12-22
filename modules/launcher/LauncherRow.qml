import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

// One launcher result: icon, title with the matched letters lit, subtitle, hint.
Item {
    id: row

    required property var modelData
    required property int index
    property bool selected: false
    property bool animateIn: false

    signal activated
    signal hovered

    readonly property var item: modelData
    readonly property string iconUrl: item.icon ? Quickshell.iconPath(item.icon, true) : ""

    implicitHeight: 52

    function esc(s) {
        return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    // Title as rich text with the matched characters in the accent colour
    readonly property string richTitle: {
        const t = item.title || "";
        const hl = item.hl || [];
        if (hl.length === 0)
            return esc(t);
        let out = "", open = false;
        for (let i = 0; i < t.length; i++) {
            const on = hl.indexOf(i) >= 0;
            if (on !== open) {
                out += on ? "<font color=\"" + Theme.accent + "\">" : "</font>";
                open = on;
            }
            out += esc(t[i]);
        }
        return out + (open ? "</font>" : "");
    }

    readonly property string hint: {
        switch (item.kind) {
        case "window":
            return item.workspace !== "" ? I18n.tr("launcher.hint.window", {
                n: item.workspace
            }) : I18n.tr("launcher.kind.window");
        case "link":
            return I18n.tr("launcher.kind.link");
        case "calc":
            return I18n.tr("launcher.hint.copy");
        case "cmd":
            return I18n.tr("launcher.hint.cmd");
        case "web":
            return I18n.tr("launcher.kind.web");
        default:
            return "";
        }
    }

    // Plays once, for the rows that are there when the launcher opens
    opacity: animateIn ? 0 : 1
    transform: Translate {
        id: shift
        y: row.animateIn ? 14 : 0
    }
    Component.onCompleted: if (animateIn)
        enter.start()

    SequentialAnimation {
        id: enter
        PauseAnimation {
            duration: 40 + Math.min(row.index, 8) * 28
        }
        ParallelAnimation {
            NumberAnimation {
                target: row
                property: "opacity"
                to: 1
                duration: Theme.animNormal
            }
            NumberAnimation {
                target: shift
                property: "y"
                to: 0
                duration: Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: row.hovered()
        onClicked: row.activated()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 14
        spacing: 12

        Item {
            Layout.preferredWidth: 34
            Layout.preferredHeight: 34

            IconImage {
                id: appIcon
                anchors.fill: parent
                visible: row.iconUrl !== "" && status !== Image.Error
                source: row.iconUrl
                asynchronous: true
                scale: row.selected ? 1.08 : 1

                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutBack
                    }
                }
            }

            // Glyph for links, calculator and commands; first letter when an app has no icon
            Rectangle {
                anchors.fill: parent
                visible: !appIcon.visible
                radius: 10
                color: row.selected ? Theme.accent : Theme.surface

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animNormal
                    }
                }

                StyledText {
                    anchors.centerIn: parent
                    text: row.item.glyph || (row.item.title || "?").charAt(0).toUpperCase()
                    color: row.selected ? Theme.base : Theme.accent
                    font.family: row.item.glyph ? Theme.iconFontFamily : Theme.fontFamily
                    font.pixelSize: row.item.glyph ? 18 : 16
                    font.weight: Theme.fontWeightBold
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            StyledText {
                Layout.fillWidth: true
                text: row.richTitle
                textFormat: Text.StyledText
                elide: Text.ElideRight
                font.pixelSize: row.item.kind === "calc" ? Theme.fontSizeLarge + 2 : Theme.fontSizeNormal
                font.weight: row.selected || row.item.kind === "calc" ? Theme.fontWeightBold : Theme.fontWeightMedium
            }

            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: row.item.kind === "web" ? I18n.tr("launcher.web", {
                    site: row.item.subtitle
                }) : (row.item.kind === "cmd" ? I18n.tr("launcher.cmd") : row.item.subtitle)
                color: Theme.subtext
                elide: Text.ElideRight
                font.pixelSize: Theme.fontSizeSmall - 3
            }
        }

        StyledText {
            visible: text !== ""
            text: row.hint
            color: row.selected ? Theme.accent : Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 3
        }

        StyledText {
            text: "󰌑"
            color: Theme.accent
            font.family: Theme.iconFontFamily
            font.pixelSize: 16
            opacity: row.selected ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animFast
                }
            }
        }
    }
}
