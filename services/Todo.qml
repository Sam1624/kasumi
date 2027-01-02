pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Task list stored in $XDG_STATE_HOME/quickshell/todo.json.
// Quick syntax: "!", "!!", "!!!" set the priority; "@today", "@tomorrow",
// "@fri", "@25.12" set a due date. With Config.todoTxtPath the list is
// mirrored to a todo.txt file and picks up external edits.
Singleton {
    id: root

    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/quickshell"
    property var items: []     // [{ id, text, done, created, priority 0..3, due "YYYY-MM-DD" | "" }]
    property bool loaded: false

    readonly property int total: items.length
    readonly property int doneCount: items.filter(i => i.done).length
    readonly property var pending: items.filter(i => !i.done)

    function save() {
        // Demo mode: the made-up list is never written over the real one
        if (Demo.active)
            return;
        file.setText(JSON.stringify(items, null, 2));
        exportTxt();
    }

    function isoDate(d) {
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }

    function parseDue(word) {
        const w = word.toLowerCase();
        const today = new Date();
        today.setHours(0, 0, 0, 0);
        const plus = n => {
            const d = new Date(today);
            d.setDate(d.getDate() + n);
            return isoDate(d);
        };
        const isWord = key => w === I18n.tr(key).toLowerCase() || w === I18n.fallback[key];
        if (isWord("todo.keyword.today"))
            return plus(0);
        if (isWord("todo.keyword.tomorrow"))
            return plus(1);
        if (isWord("todo.keyword.dayAfter"))
            return plus(2);
        const dayPrefix = (loc, i) => loc.standaloneDayName(i, Locale.ShortFormat).toLowerCase().substring(0, 2);
        let di = -1;
        for (let i = 0; i < 7 && di < 0; i++) {
            if (w.substring(0, 2) === dayPrefix(I18n.locale, i) || w.substring(0, 2) === dayPrefix(Qt.locale("en_US"), i))
                di = i;
        }
        if (di >= 0) {
            let n = (di - today.getDay() + 7) % 7;
            return plus(n === 0 ? 7 : n);
        }
        let m = w.match(/^(\d{4})-(\d{2})-(\d{2})$/);
        if (m)
            return w;
        m = w.match(/^(\d{1,2})\.(\d{1,2})(?:\.(\d{2,4}))?$/);
        if (m) {
            let y = m[3] ? parseInt(m[3]) : today.getFullYear();
            if (y < 100)
                y += 2000;
            const d = new Date(y, parseInt(m[2]) - 1, parseInt(m[1]));
            if (!m[3] && d < today)
                d.setFullYear(y + 1);
            return isoDate(d);
        }
        return "";
    }

    function parseInput(text) {
        let priority = 0, due = "";
        const words = [];
        for (const w of text.trim().split(/\s+/)) {
            if (/^!{1,3}$/.test(w)) {
                priority = w.length;
            } else if (w.startsWith("@") && parseDue(w.substring(1)) !== "") {
                due = parseDue(w.substring(1));
            } else {
                words.push(w);
            }
        }
        return {
            text: words.join(" "),
            priority: priority,
            due: due
        };
    }

    function add(text) {
        const p = parseInput(text);
        if (p.text === "")
            return;
        items = [
            {
                id: Date.now(),
                text: p.text,
                done: false,
                created: Date.now(),
                priority: p.priority,
                due: p.due
            }
        ].concat(items);
        save();
    }

    function update(id, fields) {
        items = items.map(i => i.id === id ? Object.assign({}, i, fields) : i);
        save();
    }

    function cyclePriority(id) {
        const it = items.find(i => i.id === id);
        if (it)
            update(id, {
                priority: ((it.priority || 0) + 1) % 4
            });
    }

    function move(from, to) {
        if (from === to || from < 0 || to < 0 || from >= items.length || to >= items.length)
            return;
        const list = items.slice();
        const it = list.splice(from, 1)[0];
        list.splice(to, 0, it);
        items = list;
        save();
    }

    function sortSmart() {
        const list = items.slice();
        list.sort((a, b) => (a.done - b.done) || ((b.priority || 0) - (a.priority || 0)) || ((a.due || "9999") < (b.due || "9999") ? -1 : ((a.due || "9999") > (b.due || "9999") ? 1 : 0)));
        items = list;
        save();
    }

    function dueLabel(due) {
        if (!due)
            return "";
        const today = new Date();
        today.setHours(0, 0, 0, 0);
        const d = new Date(due + "T00:00:00");
        const diff = Math.round((d - today) / 86400000);
        if (diff < 0)
            return I18n.tr("todo.overdue");
        if (diff === 0)
            return I18n.tr("todo.keyword.today");
        if (diff === 1)
            return I18n.tr("todo.keyword.tomorrow");
        return I18n.locale.toString(d, "ddd d MMM").replace(/\.$/, "");
    }

    property string _lastTxt: ""

    function exportTxt() {
        if (Config.todoTxtPath === "")
            return;
        const letters = ["", "(C) ", "(B) ", "(A) "];
        const lines = items.map(i => (i.done ? "x " : "") + (i.done ? "" : letters[i.priority || 0]) + i.text + (i.due ? " due:" + i.due : ""));
        _lastTxt = lines.join("\n") + "\n";
        txtFile.setText(_lastTxt);
    }

    function importTxt(text) {
        if (text === _lastTxt || Demo.active)
            return;
        const prio = {
            A: 3,
            B: 2,
            C: 1
        };
        const list = [];
        let n = 0;
        for (let line of text.split("\n")) {
            line = line.trim();
            if (line === "")
                continue;
            let done = false, priority = 0, due = "";
            if (line.startsWith("x ")) {
                done = true;
                line = line.substring(2).replace(/^\d{4}-\d{2}-\d{2}\s+/, "");
            }
            const pm = line.match(/^\(([A-Z])\)\s+/);
            if (pm) {
                priority = prio[pm[1]] || 1;
                line = line.substring(pm[0].length);
            }
            const dm = line.match(/\s*due:(\d{4}-\d{2}-\d{2})/);
            if (dm) {
                due = dm[1];
                line = line.replace(dm[0], "");
            }
            const old = items.find(i => i.text === line.trim());
            list.push({
                id: old ? old.id : Date.now() + n++,
                text: line.trim(),
                done: done,
                created: old ? old.created : Date.now(),
                priority: priority,
                due: due
            });
        }
        _lastTxt = text;
        items = list;
        file.setText(JSON.stringify(items, null, 2));
    }

    FileView {
        id: txtFile
        path: Config.todoTxtPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: if (root.loaded)
            root.importTxt(text())
    }

    // doneAt (ms) marks when a task was ticked off, for "done today"
    function toggle(id) {
        items = items.map(i => i.id === id ? Object.assign({}, i, {
                done: !i.done,
                doneAt: i.done ? 0 : Date.now()
            }) : i);
        save();
        if (Pomodoro.focusId === id)
            Pomodoro.clearFocus();
    }

    function setDue(id, due) {
        update(id, {
            due: due
        });
    }

    // Days from today to a due date (negative: overdue), or null without one
    function dueDays(due) {
        if (!due)
            return null;
        const today = new Date();
        today.setHours(0, 0, 0, 0);
        return Math.round((new Date(due + "T00:00:00") - today) / 86400000);
    }

    // A due date n days from today
    function dueIn(n) {
        const d = new Date();
        d.setHours(0, 0, 0, 0);
        d.setDate(d.getDate() + n);
        return isoDate(d);
    }

    readonly property int doneToday: {
        const start = new Date();
        start.setHours(0, 0, 0, 0);
        return items.filter(i => i.done && (i.doneAt || 0) >= start.getTime()).length;
    }

    function remove(id) {
        items = items.filter(i => i.id !== id);
        save();
        if (Pomodoro.focusId === id)
            Pomodoro.clearFocus();
    }

    function clearDone() {
        items = items.filter(i => !i.done);
        save();
    }

    IpcHandler {
        target: "todo"

        function add(text: string): void {
            root.add(text);
        }
        function list(): string {
            return root.pending.map(i => "• " + i.text).join("\n");
        }
    }

    Connections {
        target: Demo
        function onActiveChanged() {
            if (Demo.active)
                root.items = Demo.todos();
            else
                file.reload();
        }
    }
    Component.onCompleted: if (Demo.active)
        items = Demo.todos()

    Process {
        running: true
        command: ["mkdir", "-p", root.dir]
        onExited: file.reload()
    }

    FileView {
        id: file
        path: root.dir + "/todo.json"
        printErrors: false
        atomicWrites: true
        onLoaded: {
            if (Demo.active)
                return;
            try {
                const data = JSON.parse(text());
                root.items = Array.isArray(data) ? data : [];
            } catch (e) {
                root.items = [];
            }
            root.loaded = true;
        }
        onLoadFailed: root.loaded = true
    }
}
