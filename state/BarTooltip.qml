pragma Singleton
import QtQuick
import Quickshell

// Shared bar tooltip: a hovered pill publishes its text and horizontal centre,
// modules/bar/BarTooltipWindow displays it.
Singleton {
    id: root

    property string text: ""
    property real centerX: 0
    property bool shown: false
    property Item owner: null

    function show(item, txt) {
        if (!item || txt === "")
            return;
        const p = item.mapToItem(null, item.width / 2, 0);
        owner = item;
        centerX = p.x;
        text = txt;
        shown = true;
    }

    function hide(item) {
        if (item === owner)
            shown = false;
    }
}
