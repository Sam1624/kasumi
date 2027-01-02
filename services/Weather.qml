pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Weather from wttr.in, refreshed every 15 minutes. Config.weatherEnabled
// off: no requests, and no data.
Singleton {
    id: root

    property var current: null     // { temp, feels, desc, code, humidity, wind }
    property var forecast: []      // [{ date, day, max, min, code, desc }], 3 days
    property string area: ""
    property var hourly: []        // next 8 points, 3 h apart: [{ label, temp, code, rain }]
    property string sunrise: ""
    property string sunset: ""
    property int uv: -1
    property bool error: false
    readonly property bool enabled: Config.weatherEnabled
    readonly property bool loading: enabled && !current && !error

    readonly property string glyph: current ? glyphFor(current.code) : ""

    function glyphFor(code) {
        const c = parseInt(code);
        if (c === 113)
            return "";
        if (c === 116)
            return "";
        if (c === 119 || c === 122)
            return "";
        if ([143, 248, 260].indexOf(c) >= 0)
            return "";
        if ([200, 386, 389, 392, 395].indexOf(c) >= 0)
            return "";
        if ([179, 182, 185, 227, 230, 281, 284, 311, 314, 317, 320, 323, 326, 329, 332, 335, 338, 350, 362, 365, 368, 371, 374, 377].indexOf(c) >= 0)
            return "";
        return "";
    }

    function refresh() {
        // Demo mode: a made-up forecast, nothing fetched
        if (Demo.active) {
            proc.running = false;
            retry.stop();
            parse(Demo.weatherJson());
            return;
        }
        if (enabled && !proc.running)
            proc.running = true;
    }

    function localDesc(o) {
        const l = o["lang_" + I18n.language];
        if (l && l[0])
            return l[0].value;
        return o.weatherDesc ? o.weatherDesc[0].value : "";
    }

    onEnabledChanged: {
        if (enabled) {
            refresh();
            return;
        }
        proc.running = false;
        retry.stop();
        current = null;
        forecast = [];
        hourly = [];
        area = "";
        sunrise = "";
        sunset = "";
        uv = -1;
        error = false;
    }

    Connections {
        target: Demo
        function onActiveChanged() {
            root.refresh();
        }
    }

    Connections {
        target: I18n
        function onLanguageChanged() {
            root.refresh();
        }
    }

    Connections {
        target: Config
        function onWeatherLocationChanged() {
            root.refresh();
        }
    }

    function parse(text) {
        try {
            const data = JSON.parse(text);
            const cur = data.current_condition[0];
            const desc = localDesc(cur);
            current = {
                temp: cur.temp_C,
                feels: cur.FeelsLikeC,
                desc: desc,
                code: cur.weatherCode,
                humidity: cur.humidity,
                wind: cur.windspeedKmph
            };
            forecast = (data.weather || []).map((w, idx) => {
                const h = w.hourly && w.hourly.length > 4 ? w.hourly[4] : (w.hourly ? w.hourly[0] : {});
                const d = new Date(w.date);
                return {
                    date: w.date,
                    day: idx === 0 ? I18n.tr("common.today") : (idx === 1 ? I18n.tr("common.tomorrow") : I18n.dayName(d.getDay(), true)),
                    max: w.maxtempC,
                    min: w.mintempC,
                    code: h.weatherCode,
                    desc: localDesc(h)
                };
            });
            const now = new Date();
            const pts = [];
            (data.weather || []).forEach((w, di) => {
                (w.hourly || []).forEach(h => {
                    const hh = Math.floor(parseInt(h.time) / 100);
                    const d = new Date(w.date + "T00:00:00");
                    d.setHours(hh);
                    if (d.getTime() + 90 * 60 * 1000 >= now.getTime())
                        pts.push({
                            label: (hh < 10 ? "0" : "") + hh + ":00",
                            temp: parseInt(h.tempC),
                            code: h.weatherCode,
                            rain: parseInt(h.chanceofrain) || 0
                        });
                });
            });
            hourly = pts.slice(0, 8);
            const astro = data.weather && data.weather[0] && data.weather[0].astronomy ? data.weather[0].astronomy[0] : null;
            const to24 = t => {
                const m = (t || "").match(/(\d+):(\d+)\s*(AM|PM)/i);
                if (!m)
                    return t || "";
                let h = parseInt(m[1]) % 12;
                if (m[3].toUpperCase() === "PM")
                    h += 12;
                return (h < 10 ? "0" : "") + h + ":" + m[2];
            };
            sunrise = astro ? to24(astro.sunrise) : "";
            sunset = astro ? to24(astro.sunset) : "";
            uv = cur.uvIndex !== undefined ? parseInt(cur.uvIndex) : -1;
            area = data.nearest_area && data.nearest_area[0] ? data.nearest_area[0].areaName[0].value : "";
            error = false;
        } catch (e) {
            error = true;
        }
    }

    Process {
        id: proc
        command: ["curl", "-s", "-m", "10", "https://wttr.in/" + encodeURIComponent(Config.weatherLocation) + "?format=j1&lang=" + I18n.language]
        stdout: StdioCollector {
            onStreamFinished: if (!Demo.active)
                root.parse(text)
        }
        onExited: code => {
            if (code !== 0)
                root.error = true;
            // Offline: retry with exponential backoff, up to 15 minutes
            if (root.error) {
                retry.interval = Math.min(15 * 60 * 1000, retry.interval * 2);
                retry.restart();
            } else {
                retry.interval = 30 * 1000;
            }
        }
    }

    Timer {
        id: retry
        interval: 30 * 1000
        onTriggered: root.refresh()
    }

    Timer {
        interval: 15 * 60 * 1000
        running: root.enabled
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
