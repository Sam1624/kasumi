pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Lyrics from lrclib.net for the current track. Synced lines follow the
// playback position. Responses are cached in ~/.cache/quickshell/lyrics,
// so each track is fetched once. Active while watchers > 0.
// Config.lyricsEnabled off: nothing is fetched, status is "off".
Singleton {
    id: root

    property int watchers: 0

    // idle | loading | synced | plain | none | error | off
    property string status: "idle"
    property var lines: []          // [{ time: seconds | -1, text }]
    readonly property bool synced: status === "synced"
    readonly property int currentIndex: synced ? indexAt(Media.position + 0.25) : -1

    property string _loadedKey: ""
    readonly property string _cacheDir: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/quickshell/lyrics"

    function indexAt(t) {
        let lo = 0, hi = lines.length - 1, res = -1;
        while (lo <= hi) {
            const mid = (lo + hi) >> 1;
            if (lines[mid].time <= t) {
                res = mid;
                lo = mid + 1;
            } else {
                hi = mid - 1;
            }
        }
        return res;
    }

    function query() {
        return {
            title: Media.cleanTitle,
            artist: Media.cleanArtist,
            album: Media.album,
            duration: Math.round(Media.length)
        };
    }

    function parseLrc(text) {
        const out = [];
        const re = /\[(\d+):(\d+(?:\.\d+)?)\]/g;
        for (const raw of text.split("\n")) {
            const stamps = [];
            let m;
            re.lastIndex = 0;
            while ((m = re.exec(raw)) !== null)
                stamps.push(parseInt(m[1]) * 60 + parseFloat(m[2]));
            const body = raw.replace(re, "").trim();
            for (const t of stamps)
                out.push({
                    time: t,
                    text: body
                });
        }
        out.sort((a, b) => a.time - b.time);
        return out;
    }

    function apply(json) {
        if (Demo.active)
            return;
        let obj = null;
        try {
            obj = JSON.parse(json);
        } catch (e) {
            obj = null;
        }
        if (Array.isArray(obj))
            obj = obj.find(o => o && o.syncedLyrics) || obj.find(o => o && o.plainLyrics) || null;
        if (obj && obj.syncedLyrics) {
            lines = parseLrc(obj.syncedLyrics);
            status = lines.length > 0 ? "synced" : "none";
        } else if (obj && obj.plainLyrics) {
            lines = obj.plainLyrics.split("\n").map(l => ({
                        time: -1,
                        text: l.trim()
                    }));
            status = "plain";
        } else if (obj && obj.instrumental) {
            lines = [];
            status = "none";
        } else {
            lines = [];
            status = "none";
        }
    }

    property bool _force: false
    function reload(force) {
        _force = !!force;
        _loadedKey = "";
        fetchTimer.restart();
    }

    function fetchNow() {
        if (!Config.lyricsEnabled) {
            proc.running = false;
            lines = [];
            status = "off";
            _loadedKey = "";
            return;
        }
        if (status === "off")
            status = "idle";
        if (watchers <= 0 || !Media.hasPlayer || Media.title === "") {
            if (!Media.hasPlayer || Media.title === "") {
                lines = [];
                status = "idle";
                _loadedKey = "";
            }
            return;
        }
        const key = Media.trackKey;
        if (key === _loadedKey)
            return;
        _loadedKey = key;
        // Demo mode: the made-up track's lyrics, nothing fetched
        if (Demo.active) {
            proc.running = false;
            lines = Demo.lyrics;
            status = lines.length > 0 ? "synced" : "none";
            return;
        }
        const q = query();
        lines = [];
        status = "loading";
        proc.running = false;
        proc.command = ["sh", "-c", root._script, "sh", q.artist, q.title, q.album, String(q.duration), root._cacheDir + "/" + Media.hash(key) + ".json", _force ? "1" : "0"];
        _force = false;
        proc.running = true;
    }

    readonly property string _script: `
c="$5"
mkdir -p "$(dirname "$c")"
if [ "$6" != "1" ] && [ -s "$c" ]; then cat "$c"; exit 0; fi
api=https://lrclib.net/api
ua="quickshell-lyrics (https://github.com/quickshell-mirror/quickshell)"
r=""
if [ "$4" -gt 0 ] 2>/dev/null; then
  r=$(curl -sfG --max-time 8 -A "$ua" "$api/get" --data-urlencode "artist_name=$1" --data-urlencode "track_name=$2" --data-urlencode "album_name=$3" --data-urlencode "duration=$4")
fi
if [ -z "$r" ]; then
  r=$(curl -sfG --max-time 8 -A "$ua" "$api/search" --data-urlencode "artist_name=$1" --data-urlencode "track_name=$2")
fi
if [ -z "$r" ] || [ "$r" = "[]" ]; then
  r=$(curl -sfG --max-time 8 -A "$ua" "$api/search" --data-urlencode "q=$1 $2")
fi
if [ -z "$r" ]; then
  curl -sf --max-time 4 -o /dev/null -A "$ua" "$api/search?q=test" || exit 2
  r="[]"
fi
printf '%s' "$r" > "$c"
printf '%s' "$r"
`

    Process {
        id: proc
        stdout: StdioCollector {
            id: out
        }
        onExited: code => {
            if (code !== 0) {
                root.status = "error";
                root._loadedKey = "";
                return;
            }
            root.apply(out.text);
        }
    }

    Timer {
        id: fetchTimer
        interval: 700
        onTriggered: root.fetchNow()
    }

    Connections {
        target: Media
        function onTrackKeyChanged() {
            fetchTimer.restart();
        }
        function onHasPlayerChanged() {
            fetchTimer.restart();
        }
    }

    Connections {
        target: Config
        function onLyricsEnabledChanged() {
            root._loadedKey = "";
            root.fetchNow();
        }
    }

    Component.onCompleted: if (!Config.lyricsEnabled)
        status = "off"

    onWatchersChanged: if (watchers > 0)
        fetchTimer.restart()

    Timer {
        interval: 60000
        repeat: true
        running: root.status === "error" && root.watchers > 0
        onTriggered: root.fetchNow()
    }
}
