pragma Singleton
import QtQuick
import Quickshell

// Pomodoro timer: work, short break, and a long break every 4th time.
// Lives in a service, so it keeps running with the dashboard closed.
Singleton {
    id: root

    property int workMin: Persist.get("pomodoroWork", 25)
    property int shortMin: Persist.get("pomodoroShort", 5)
    property int longMin: Persist.get("pomodoroLong", 15)

    // { "YYYY-MM-DD": completed work sessions }
    readonly property var stats: Persist.get("pomodoroStats", ({}))
    readonly property int today: stats[dayKey(new Date())] || 0
    readonly property var week: {
        const out = [];
        for (let i = 6; i >= 0; i--) {
            const d = new Date();
            d.setDate(d.getDate() - i);
            out.push({
                label: I18n.dayName(d.getDay(), true),
                count: stats[dayKey(d)] || 0,
                today: i === 0
            });
        }
        return out;
    }

    function dayKey(d) {
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }

    function setDuration(which, minutes) {
        const m = Math.max(1, Math.min(120, minutes));
        Persist.set(which === "work" ? "pomodoroWork" : (which === "short" ? "pomodoroShort" : "pomodoroLong"), m);
        if (!running && mode === which)
            remaining = m * 60;
    }

    function recordSession() {
        const s = Object.assign({}, stats);
        const k = dayKey(new Date());
        s[k] = (s[k] || 0) + 1;
        const keys = Object.keys(s).sort();
        while (keys.length > 60)
            delete s[keys.shift()];
        Persist.set("pomodoroStats", s);
    }

    // The task being worked on, shown by the timer (empty: none)
    property var focusId: null
    property string focusText: ""

    function focusOn(id, text) {
        focusId = id;
        focusText = text;
        if (mode !== "work")
            setMode("work");
        running = true;
    }

    function clearFocus() {
        focusId = null;
        focusText = "";
    }

    property string mode: "work"          // work | short | long
    property bool running: false
    property int completed: 0
    property int remaining: workMin * 60
    onWorkMinChanged: if (!running && mode === "work")
        remaining = workMin * 60

    readonly property int duration: (mode === "work" ? workMin : (mode === "short" ? shortMin : longMin)) * 60
    readonly property real progress: duration > 0 ? 1 - remaining / duration : 0
    readonly property string label: I18n.tr("pomodoro." + (mode === "work" ? "focus" : mode))
    readonly property string timeText: Math.floor(remaining / 60) + ":" + (remaining % 60 < 10 ? "0" : "") + (remaining % 60)

    function setMode(m) {
        mode = m;
        running = false;
        remaining = duration;
    }

    function toggle() {
        running = !running;
    }

    function reset() {
        running = false;
        remaining = duration;
    }

    function skip() {
        finish(false);
    }

    function finish(notify) {
        running = false;
        if (mode === "work") {
            completed++;
            if (notify)
                recordSession();
            mode = completed % 4 === 0 ? "long" : "short";
        } else {
            mode = "work";
        }
        remaining = duration;
        if (notify)
            Quickshell.execDetached(["notify-send", "-a", I18n.tr("pomodoro.app"), "-i", "alarm-symbolic", mode === "work" ? I18n.tr("pomodoro.breakOver") : I18n.tr("pomodoro.restTime"), mode === "work" ? I18n.tr("pomodoro.backToWork") : label + " — " + I18n.tr("units.minutes", {
                    n: Math.round(duration / 60)
                })]);
    }

    Timer {
        interval: 1000
        running: root.running
        repeat: true
        onTriggered: {
            if (root.remaining > 1)
                root.remaining--;
            else
                root.finish(true);
        }
    }
}
