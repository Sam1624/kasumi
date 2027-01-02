.pragma library

// Desktop widgets: id, the Config switch, its file, the default spot as a
// fraction of the free area (0 = left/top edge, 1 = right/bottom edge), and
// its options. An option is { name, type, def } with type "bool", "choice"
// (with choices), "range" (with from, to, step, unit) or "text"; its label
// is prefs.widgets.opt.<name> and a choice's label prefs.widgets.choice.<value>.
var all = [
    { id: "bigClock", key: "widgetBigClock", file: "BigClockWidget.qml", spot: [0.5, 0.04], bare: true, opts: [
        { name: "seconds", type: "bool", def: false },
        { name: "date", type: "bool", def: true }
    ] },
    { id: "clock", key: "widgetClock", file: "ClockWidget.qml", spot: [0, 0], opts: [
        { name: "blink", type: "bool", def: true },
        { name: "date", type: "bool", def: true },
        { name: "weather", type: "bool", def: true }
    ] },
    { id: "analogClock", key: "widgetAnalogClock", file: "AnalogClockWidget.qml", spot: [0.02, 0.02], opts: [
        { name: "seconds", type: "bool", def: true },
        { name: "date", type: "bool", def: true }
    ] },
    { id: "greeting", key: "widgetGreeting", file: "GreetingWidget.qml", spot: [0.5, 0.3], bare: true, opts: [
        { name: "name", type: "bool", def: true },
        { name: "date", type: "bool", def: true }
    ] },
    { id: "stats", key: "widgetStats", file: "StatsWidget.qml", spot: [1, 0], opts: [
        { name: "history", type: "bool", def: true }
    ] },
    { id: "bars", key: "widgetBars", file: "BarsWidget.qml", spot: [0, 0.45], opts: [
        { name: "header", type: "bool", def: true },
        { name: "disk", type: "bool", def: true }
    ] },
    { id: "network", key: "widgetNetwork", file: "NetworkWidget.qml", spot: [1, 0.3], opts: [
        { name: "graph", type: "bool", def: true }
    ] },
    { id: "battery", key: "widgetBattery", file: "BatteryWidget.qml", spot: [0.15, 0.3], opts: [] },
    { id: "music", key: "widgetMusic", file: "MusicWidget.qml", spot: [0, 1], opts: [
        { name: "wave", type: "bool", def: true },
        { name: "art", type: "bool", def: true },
        { name: "controls", type: "bool", def: true }
    ] },
    { id: "lyrics", key: "widgetLyrics", file: "LyricsWidget.qml", spot: [0.5, 0.62], opts: [
        { name: "header", type: "bool", def: true },
        { name: "textSize", type: "choice", def: "normal", choices: ["small", "normal", "large"] },
        { name: "align", type: "choice", def: "center", choices: ["left", "center"] }
    ] },
    { id: "visualizer", key: "widgetVisualizer", file: "VisualizerWidget.qml", spot: [0.5, 1], bare: true, opts: [
        { name: "gradient", type: "bool", def: true },
        { name: "mirror", type: "bool", def: false }
    ] },
    { id: "todo", key: "widgetTodo", file: "TodoWidget.qml", spot: [0, 0.5], opts: [
        { name: "count", type: "range", def: 6, from: 3, to: 10, step: 1 }
    ] },
    { id: "note", key: "widgetNote", file: "NoteWidget.qml", spot: [0.25, 0.5], opts: [
        { name: "textSize", type: "choice", def: "normal", choices: ["small", "normal", "large"] }
    ] },
    { id: "countdown", key: "widgetCountdown", file: "CountdownWidget.qml", spot: [0.75, 0.5], opts: [
        { name: "title", type: "text", def: "" },
        { name: "target", type: "text", def: "" },
        { name: "seconds", type: "bool", def: true }
    ] },
    { id: "weather", key: "widgetWeather", file: "WeatherWidget.qml", spot: [1, 0.4], opts: [] },
    { id: "sky", key: "widgetSky", file: "SkyWidget.qml", spot: [0.75, 0.2], opts: [
        { name: "moon", type: "bool", def: true }
    ] },
    { id: "calendar", key: "widgetCalendar", file: "CalendarWidget.qml", spot: [1, 1], opts: [] },
    { id: "progress", key: "widgetProgress", file: "ProgressWidget.qml", spot: [1, 0.55], opts: [
        { name: "hours", type: "bool", def: true }
    ] },
    { id: "pomodoro", key: "widgetPomodoro", file: "PomodoroWidget.qml", spot: [0.3, 1], opts: [
        { name: "controls", type: "bool", def: true }
    ] },
    { id: "photo", key: "widgetPhoto", file: "PhotoWidget.qml", spot: [0.3, 0.1], opts: [
        { name: "folder", type: "text", def: "~/Pictures" },
        { name: "interval", type: "range", def: 5, from: 1, to: 60, step: 1, unit: "min" }
    ] },
    { id: "fetch", key: "widgetFetch", file: "FetchWidget.qml", spot: [0.72, 0.08], opts: [
        { name: "icon", type: "bool", def: true },
        { name: "palette", type: "bool", def: true }
    ] }
];

// Every widget can sit on a card or straight on the wallpaper
function optionsOf(w) {
    return [{ name: "background", type: "choice", def: w.bare ? "none" : "card", choices: ["card", "none"] }].concat(w.opts || []);
}

// Option values of a widget: the stored ones over the defaults
function values(w, stored) {
    const s = (stored && stored[w.id]) || {};
    const out = {};
    for (const o of optionsOf(w))
        out[o.name] = s[o.name] !== undefined ? s[o.name] : o.def;
    return out;
}

// Stored options with one value changed; a default value is dropped
function withValue(w, stored, name, value) {
    const all = Object.assign({}, stored || {});
    const mine = Object.assign({}, all[w.id] || {});
    const o = optionsOf(w).find(x => x.name === name);
    if (o && o.def === value)
        delete mine[name];
    else
        mine[name] = value;
    if (Object.keys(mine).length > 0)
        all[w.id] = mine;
    else
        delete all[w.id];
    return all;
}

var minScale = 0.5;
var maxScale = 2.5;
