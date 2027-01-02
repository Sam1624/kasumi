import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.config
import qs.services
import qs.components
import "../bar/elements.js" as E

// The top bar as a strip with three zones (left, centre, right) and a tray
// of hidden elements below. Drag an icon to another place, or pick it and
// move it with the arrows.
Item {
    id: editor

    // Config keys of the zones in bar order; "" is the hidden tray
    readonly property var keys: ["barLeft", "barCenter", "barRight"]
    property string selected: ""
    property string hoveredId: ""
    property string dragId: ""
    property point dragPos: Qt.point(0, 0)
    // Where a drop would land: zone key ("" hidden, null nowhere) and index
    property var dropKey: null
    property int dropIndex: 0

    readonly property var hidden: E.all.map(e => e.id).filter(id => zoneOf(id) === "")

    Layout.fillWidth: true
    Layout.leftMargin: 8
    Layout.rightMargin: 8
    Layout.bottomMargin: 6
    implicitHeight: col.implicitHeight

    function zoneOf(id) {
        for (const k of keys)
            if (Config[k].indexOf(id) >= 0)
                return k;
        return "";
    }

    function listOf(key) {
        return key === "" ? hidden : Config[key];
    }

    // Take the element out of where it is and put it in zone `key` at `index`
    function move(id, key, index) {
        for (const k of keys)
            if (k !== key && Config[k].indexOf(id) >= 0)
                Config.set(k, Config[k].filter(x => x !== id));
        if (key === "")
            return;
        const list = Config[key].filter(x => x !== id);
        list.splice(Math.max(0, Math.min(index, list.length)), 0, id);
        Config.set(key, list);
    }

    // Arrows: within a zone, then on into the next zone (hidden is last)
    function step(id, by) {
        const order = keys.concat([""]);
        let k = zoneOf(id);
        const list = listOf(k);
        const i = list.indexOf(id);
        if (k !== "" && i + by >= 0 && i + by < list.length) {
            move(id, k, i + by);
            return;
        }
        const z = order.indexOf(k) + by;
        if (z < 0 || z >= order.length)
            return;
        k = order[z];
        move(id, k, by > 0 ? 0 : listOf(k).length);
    }

    function zoneItem(key) {
        return key === "barLeft" ? leftZone : key === "barCenter" ? centerZone : key === "barRight" ? rightZone : hiddenZone;
    }

    // Zone and insertion index under a point in editor coordinates
    function hitTest(p) {
        for (const k of keys.concat([""])) {
            const z = zoneItem(k);
            const q = editor.mapToItem(z, p.x, p.y);
            if (q.x < 0 || q.y < 0 || q.x > z.width || q.y > z.height)
                continue;
            let index = 0;
            if (k !== "") {
                const row = z.chips;
                const r = editor.mapToItem(row, p.x, p.y);
                for (const c of row.children)
                    if (c.chipId !== undefined && c.chipId !== dragId && c.x + c.width / 2 < r.x)
                        index++;
            }
            return {
                key: k,
                index: index
            };
        }
        return null;
    }

    component Chip: Rectangle {
        id: chip
        required property string chipId
        readonly property var info: E.find(chipId)

        width: 34
        height: 30
        radius: 10
        opacity: editor.dragId === chipId ? 0.25 : 1
        color: editor.selected === chipId ? Qt.alpha(Theme.accent, 0.3) : chipArea.containsMouse ? Qt.alpha(Theme.text, 0.14) : Qt.alpha(Theme.text, 0.07)
        border.width: editor.selected === chipId ? 1 : 0
        border.color: Theme.accent

        StyledText {
            anchors.centerIn: parent
            text: chip.info ? chip.info.glyph : "?"
            font.family: Theme.iconFontFamily
            font.pixelSize: 17
            color: editor.selected === chip.chipId ? Theme.text : Theme.accent
        }

        MouseArea {
            id: chipArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: editor.dragId !== "" ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            preventStealing: true

            property point start

            onContainsMouseChanged: editor.hoveredId = containsMouse ? chip.chipId : (editor.hoveredId === chip.chipId ? "" : editor.hoveredId)
            onPressed: mouse => {
                start = Qt.point(mouse.x, mouse.y);
                editor.selected = chip.chipId;
            }
            onPositionChanged: mouse => {
                if (!pressed)
                    return;
                const p = mapToItem(editor, mouse.x, mouse.y);
                if (editor.dragId === "" && Math.abs(mouse.x - start.x) + Math.abs(mouse.y - start.y) > 4)
                    editor.dragId = chip.chipId;
                if (editor.dragId === chip.chipId) {
                    editor.dragPos = p;
                    const hit = editor.hitTest(p);
                    editor.dropKey = hit ? hit.key : null;
                    editor.dropIndex = hit ? hit.index : 0;
                }
            }
            // The move rebuilds the chips, this one included, so the drag
            // state is cleared first and the move comes last
            onReleased: {
                const ed = editor;
                const id = chip.chipId;
                const drop = ed.dragId === id && ed.dropKey !== null ? {
                    key: ed.dropKey,
                    index: ed.dropIndex
                } : null;
                ed.dragId = "";
                ed.dropKey = null;
                if (drop)
                    ed.move(id, drop.key, drop.index);
            }
            onCanceled: {
                editor.dragId = "";
                editor.dropKey = null;
            }
        }
    }

    // A zone of the bar strip: its chips in a row, the drop marker
    component Zone: Rectangle {
        id: zone
        required property string key
        required property int align
        readonly property alias chips: row
        // Width its icons need, or its "empty" label; a zone with nothing
        // in it stays wide enough to drop into
        readonly property real need: Math.max(row.width, emptyLabel.visible ? emptyLabel.implicitWidth : 0, 96) + 12

        height: parent.height
        radius: 14
        color: editor.dragId !== "" && editor.dropKey === key ? Qt.alpha(Theme.accent, 0.12) : "transparent"

        Row {
            id: row
            anchors.verticalCenter: parent.verticalCenter
            x: zone.align === Qt.AlignLeft ? 6 : zone.align === Qt.AlignRight ? zone.width - width - 6 : (zone.width - width) / 2
            spacing: 4

            Repeater {
                model: Config[zone.key]

                delegate: Chip {
                    required property string modelData
                    chipId: modelData
                }
            }
        }

        // Where the dragged icon would go
        Rectangle {
            visible: editor.dragId !== "" && editor.dropKey === zone.key
            width: 2
            height: 26
            radius: 1
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.accent
            x: {
                const cs = [];
                for (const c of row.children)
                    if (c.chipId !== undefined && c.chipId !== editor.dragId)
                        cs.push(c);
                if (cs.length === 0)
                    return row.x + row.width / 2;
                const i = Math.min(editor.dropIndex, cs.length);
                return row.x + (i < cs.length ? cs[i].x - 3 : cs[cs.length - 1].x + cs[cs.length - 1].width + 1);
            }
        }

        StyledText {
            id: emptyLabel
            anchors.centerIn: parent
            visible: Config[zone.key].length === 0
            text: I18n.tr("prefs.bar.emptyZone")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 3
        }
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 8

        // The bar strip
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 42
            radius: 21
            color: Qt.alpha(Theme.text, 0.05)
            border.width: 1
            border.color: Qt.alpha(Theme.text, 0.08)

            // Laid out like the bar: the centre zone in the middle unless
            // the side zones need the room, the sides take what is left
            Item {
                id: zones
                anchors.fill: parent
                anchors.margins: 4

                readonly property real gap: 9
                readonly property real cw: centerZone.need
                readonly property real cx: Math.max(leftZone.need + gap, Math.min(width - rightZone.need - gap - cw, (width - cw) / 2))

                Zone {
                    id: leftZone
                    key: "barLeft"
                    align: Qt.AlignLeft
                    width: zones.cx - zones.gap
                }
                Rectangle {
                    x: zones.cx - zones.gap / 2
                    width: 1
                    y: 8
                    height: parent.height - 16
                    color: Qt.alpha(Theme.text, 0.12)
                }
                Zone {
                    id: centerZone
                    key: "barCenter"
                    align: Qt.AlignHCenter
                    x: zones.cx
                    width: zones.cw
                }
                Rectangle {
                    x: zones.cx + zones.cw + zones.gap / 2
                    width: 1
                    y: 8
                    height: parent.height - 16
                    color: Qt.alpha(Theme.text, 0.12)
                }
                Zone {
                    id: rightZone
                    key: "barRight"
                    align: Qt.AlignRight
                    x: zones.cx + zones.cw + zones.gap
                    width: zones.width - x
                }
            }
        }

        // Zone names, the centre one over the centre zone
        Item {
            Layout.fillWidth: true
            implicitHeight: leftLabel.implicitHeight

            StyledText {
                id: leftLabel
                x: 8
                text: I18n.tr("prefs.bar.left")
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 3
            }
            StyledText {
                x: 4 + zones.cx + (zones.cw - width) / 2
                text: I18n.tr("prefs.bar.center")
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 3
            }
            StyledText {
                anchors.right: parent.right
                anchors.rightMargin: 8
                text: I18n.tr("prefs.bar.right")
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 3
            }
        }

        // Hidden elements
        Rectangle {
            id: hiddenZone
            readonly property alias chips: hiddenFlow

            Layout.fillWidth: true
            implicitHeight: Math.max(46, hiddenFlow.implicitHeight + 16)
            radius: 14
            color: editor.dragId !== "" && editor.dropKey === "" ? Qt.alpha(Theme.accent, 0.12) : Qt.alpha(Theme.text, 0.03)
            border.width: 1
            border.color: Qt.alpha(Theme.text, 0.08)

            Flow {
                id: hiddenFlow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 4

                StyledText {
                    height: 30
                    verticalAlignment: Text.AlignVCenter
                    rightPadding: 6
                    text: I18n.tr("prefs.bar.hidden")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 3
                }

                Repeater {
                    model: editor.hidden

                    delegate: Chip {
                        required property string modelData
                        chipId: modelData
                    }
                }
            }
        }

        // The picked (or hovered) element: its name and the arrows
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            readonly property string shownId: editor.hoveredId !== "" ? editor.hoveredId : editor.selected

            StyledText {
                Layout.fillWidth: true
                text: parent.shownId !== "" ? I18n.tr("bar.element." + parent.shownId) + "  ·  " + I18n.tr(editor.zoneOf(parent.shownId) === "" ? "prefs.bar.off" : editor.zoneOf(parent.shownId) === "barLeft" ? "prefs.bar.left" : editor.zoneOf(parent.shownId) === "barCenter" ? "prefs.bar.center" : "prefs.bar.right") : I18n.tr("prefs.bar.editorHint")
                color: parent.shownId !== "" ? Theme.text : Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 2
                elide: Text.ElideRight
            }
            PillButton {
                text: "←"
                visible: editor.selected !== ""
                onClicked: editor.step(editor.selected, -1)
            }
            PillButton {
                text: "→"
                visible: editor.selected !== ""
                onClicked: editor.step(editor.selected, 1)
            }
            PillButton {
                text: I18n.tr(editor.zoneOf(editor.selected) === "" ? "prefs.bar.show" : "prefs.bar.hide")
                visible: editor.selected !== ""
                onClicked: editor.zoneOf(editor.selected) === "" ? editor.move(editor.selected, "barRight", 0) : editor.move(editor.selected, "", 0)
            }
        }
    }

    // The icon under the pointer while dragging
    Rectangle {
        visible: editor.dragId !== ""
        x: editor.dragPos.x - width / 2
        y: editor.dragPos.y - height / 2
        z: 10
        width: 36
        height: 32
        radius: 10
        color: Qt.alpha(Theme.accent, 0.35)
        border.width: 1
        border.color: Theme.accent

        StyledText {
            anchors.centerIn: parent
            text: editor.dragId !== "" && E.find(editor.dragId) ? E.find(editor.dragId).glyph : ""
            font.family: Theme.iconFontFamily
            font.pixelSize: 17
        }
    }
}
