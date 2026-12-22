import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "glyphs.js" as G

// One monitor: resolution, refresh rate, scale and rotation. Changes are
// tried first; the page asks to keep them and reverts on its own otherwise.
SettingsCard {
    id: card

    required property var monitor
    property bool locked: false
    signal tryRule(string name, var rule, var previous)

    readonly property var current: HyprSettings.ruleOf(monitor)
    // "1920x1080" → ["144.00", "60.03"]
    readonly property var modes: {
        const out = {};
        for (const m of monitor.availableModes || []) {
            const r = m.match(/^(\d+x\d+)@([\d.]+)Hz$/);
            if (!r)
                continue;
            (out[r[1]] = out[r[1]] || []).push(r[2]);
        }
        return out;
    }
    readonly property string curRes: monitor.width + "x" + monitor.height
    readonly property string curRate: Number(monitor.refreshRate).toFixed(2)

    property string res: curRes
    property string rate: curRate
    property real mScale: monitor.scale
    property int mTransform: monitor.transform
    // The user changed something not applied yet: polling must not undo it
    property bool edited: false

    readonly property bool dirty: res !== curRes || rate !== nearestRate(curRate) || Math.abs(mScale - monitor.scale) > 0.001 || mTransform !== monitor.transform

    function nearestRate(r) {
        const list = modes[res] || [];
        if (list.indexOf(r) >= 0)
            return r;
        let best = list[0] || r;
        for (const x of list)
            if (Math.abs(x - r) < Math.abs(best - r))
                best = x;
        return best;
    }

    function syncFromMonitor() {
        res = curRes;
        rate = nearestRate(curRate);
        mScale = monitor.scale;
        mTransform = monitor.transform;
        edited = false;
    }

    onMonitorChanged: if (!locked && !edited)
        syncFromMonitor()
    Component.onCompleted: syncFromMonitor()

    icon: monitor.name.indexOf("eDP") === 0 ? G.laptop : G.monitor
    title: monitor.name
    trailing: (monitor.make || "") + " " + (monitor.model || "")
    labelActions: [
        PillButton {
            visible: HyprSettings.monitorRules[card.monitor.name] !== undefined
            icon: G.restore
            onClicked: HyprSettings.resetMonitor(card.monitor.name)
        }
    ]

    SettingRow {
        skey: "prefs.display.row.resolution"
        title: I18n.tr(skey)
        icon: G.arrowExpandAll

        Dropdown {
            options: Object.keys(card.modes).sort((a, b) => parseInt(b) - parseInt(a) || parseInt(b.split("x")[1]) - parseInt(a.split("x")[1])).map(r => ({
                        value: r,
                        label: r.replace("x", " × ")
                    }))
            value: card.res
            onPicked: v => {
                card.edited = true;
                card.res = v;
                const list = card.modes[v] || [];
                card.rate = list.length > 0 ? list.reduce((a, b) => Number(b) > Number(a) ? b : a) : card.rate;
            }
        }
    }
    SettingRow {
        skey: "prefs.display.row.refresh"
        title: I18n.tr(skey)
        icon: G.speedometer

        Dropdown {
            options: (card.modes[card.res] || []).slice().sort((a, b) => b - a).map(r => ({
                        value: r,
                        label: Number(r).toFixed(Number(r) % 1 === 0 ? 0 : 2) + " " + I18n.tr("prefs.unit.hz")
                    }))
            value: card.rate
            onPicked: v => {
                card.edited = true;
                card.rate = v;
            }
        }
    }
    SettingRow {
        skey: "prefs.display.row.scale"
        title: I18n.tr(skey)
        description: I18n.tr("prefs.display.hint.scale")
        icon: G.magnify

        Dropdown {
            options: [1, 1.066667, 1.2, 1.25, 1.333333, 1.5, 1.6, 1.666667, 2, 2.5, 3].map(s => ({
                        value: s,
                        label: Math.round(s * 100) + "%"
                    }))
            value: [1, 1.066667, 1.2, 1.25, 1.333333, 1.5, 1.6, 1.666667, 2, 2.5, 3].reduce((a, b) => Math.abs(b - card.mScale) < Math.abs(a - card.mScale) ? b : a)
            onPicked: v => {
                card.edited = true;
                card.mScale = v;
            }
        }
    }
    SettingRow {
        skey: "prefs.display.row.rotation"
        title: I18n.tr(skey)
        icon: G.rotateRight

        Choice {
            options: [0, 1, 2, 3].map(t => ({
                        value: t,
                        label: (t * 90) + "°"
                    }))
            value: card.mTransform
            onPicked: v => {
                card.edited = true;
                card.mTransform = v;
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        visible: card.dirty
        spacing: 6

        Item {
            Layout.fillWidth: true
        }
        PillButton {
            text: I18n.tr("prefs.display.cancel")
            onClicked: card.syncFromMonitor()
        }
        PillButton {
            primary: true
            icon: G.check
            text: I18n.tr("prefs.display.apply")
            onClicked: {
                card.edited = false;
                card.tryRule(card.monitor.name, {
                    mode: card.res + "@" + card.rate,
                    position: card.monitor.x + "x" + card.monitor.y,
                    scale: String(card.mScale),
                    transform: card.mTransform
                }, HyprSettings.monitorRules[card.monitor.name] || card.current);
            }
        }
    }
}
