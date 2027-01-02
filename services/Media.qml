pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.config

// Shared MPRIS state for the bar, dashboard and lock screen: player
// selection, track position and cover art with a default fallback.
Singleton {
    id: root

    property int watchers: 0

    // Demo mode: one made-up player in place of the real ones
    readonly property var players: Demo.active ? [Demo.player] : Mpris.players.values
    property string pinnedIdentity: ""

    readonly property var player: {
        const ps = players;
        if (!ps || ps.length === 0)
            return null;
        if (pinnedIdentity !== "")
            for (let i = 0; i < ps.length; i++)
                if (ps[i].identity === pinnedIdentity)
                    return ps[i];
        for (let i = 0; i < ps.length; i++)
            if (ps[i].isPlaying)
                return ps[i];
        return ps[0];
    }

    readonly property bool hasPlayer: player !== null
    readonly property bool playing: hasPlayer && player.isPlaying
    readonly property real length: hasPlayer ? player.length : 0
    readonly property bool canSeek: hasPlayer && length > 0 && player.canSeek
    property real position: 0
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    readonly property string title: hasPlayer && player.trackTitle ? player.trackTitle : ""
    readonly property string artist: hasPlayer ? (player.trackArtist || "") : ""
    readonly property string album: hasPlayer ? (player.trackAlbum || "") : ""
    readonly property string identity: hasPlayer ? (player.identity || "") : ""
    // Browsers report the raw video title ("Artist - Title (Official Video)")
    // and the channel as the artist, so split and clean it for display and lyrics.
    readonly property bool isBrowser: {
        const id = identity.toLowerCase();
        return ["firefox", "chrom", "brave", "vivaldi", "opera", "zen"].some(b => id.indexOf(b) >= 0);
    }
    function stripTags(s) {
        return s.replace(/\s*[\(\[][^\)\]]*(official|video|lyric|audio|visuali[sz]er|mv|hd|4k|remaster|clip|клип)[^\)\]]*[\)\]]/gi, "").replace(/\s+/g, " ").trim();
    }
    readonly property var parsed: {
        let t = stripTags(title);
        let a = artist.replace(/\s*-\s*Topic$/i, "").trim();
        const dash = t.indexOf(" - ");
        if (dash > 0 && (a === "" || isBrowser)) {
            a = t.substring(0, dash).trim();
            t = t.substring(dash + 3).trim();
        }
        return {
            title: t,
            artist: a
        };
    }
    readonly property string cleanTitle: parsed.title
    readonly property string cleanArtist: parsed.artist

    readonly property string displayTitle: cleanTitle !== "" ? cleanTitle : I18n.tr("media.nothingPlaying")
    readonly property string displayArtist: !hasPlayer ? I18n.tr("media.startPlayer") : (cleanArtist !== "" ? cleanArtist : I18n.tr("media.unknownArtist"))

    readonly property string trackKey: title + "|" + artist
    readonly property string artUrl: hasPlayer && player.trackArtUrl ? player.trackArtUrl : ""
    readonly property string defaultArtUrl: {
        const a = Config.musicDefaultArts;
        if (!a || a.length === 0)
            return "";
        return toUrl(a[hash(trackKey) % a.length]);
    }

    function hash(s) {
        let h = 0;
        for (let i = 0; i < s.length; i++)
            h = (h * 31 + s.charCodeAt(i)) | 0;
        return Math.abs(h);
    }

    function toUrl(p) {
        if (!p)
            return "";
        if (p.startsWith("file:") || p.startsWith("qrc:") || p.startsWith("http") || p.startsWith("data:"))
            return p;
        if (p.startsWith("~/"))
            p = Quickshell.env("HOME") + p.substring(1);
        return "file://" + p.split("/").map(encodeURIComponent).join("/");
    }

    function fmt(sec) {
        if (!sec || isNaN(sec) || sec <= 0)
            return "0:00";
        const s = Math.floor(sec);
        const h = Math.floor(s / 3600);
        const m = Math.floor((s % 3600) / 60);
        const r = s % 60;
        const rs = (r < 10 ? "0" : "") + r;
        return h > 0 ? h + ":" + (m < 10 ? "0" : "") + m + ":" + rs : m + ":" + rs;
    }

    function togglePlaying() {
        if (hasPlayer && player.canTogglePlaying)
            player.togglePlaying();
    }
    function next() {
        if (hasPlayer && player.canGoNext)
            player.next();
    }
    function previous() {
        if (hasPlayer && player.canGoPrevious)
            player.previous();
    }
    function seekTo(ratio) {
        if (!canSeek)
            return;
        const t = Math.max(0, Math.min(1, ratio)) * length;
        player.position = t;
        position = t;
    }
    function changeVolume(delta) {
        if (hasPlayer && player.volumeSupported)
            player.volume = Math.max(0, Math.min(1, player.volume + delta));
    }
    function selectPlayer(p) {
        pinnedIdentity = p ? p.identity : "";
    }
    function sync() {
        position = hasPlayer ? player.position : 0;
    }

    onPlayerChanged: sync()
    onWatchersChanged: if (watchers > 0)
        sync()

    onPlayersChanged: {
        if (pinnedIdentity !== "" && !players.some(p => p.identity === pinnedIdentity))
            pinnedIdentity = "";
    }

    Timer {
        interval: 250
        running: root.watchers > 0 && root.playing
        repeat: true
        onTriggered: {
            if (!root.player)
                return;
            root.player.positionChanged();
            root.position = root.player.position;
        }
    }

    Connections {
        target: root.player
        ignoreUnknownSignals: true
        // The player can vanish while its signals are delivered
        function onPositionChanged() {
            root.position = root.player ? root.player.position : 0;
        }
        function onPlaybackStateChanged() {
            root.position = root.player ? root.player.position : 0;
        }
        function onTrackTitleChanged() {
            root.position = 0;
        }
    }

    IpcHandler {
        target: "media"

        function toggle(): void {
            root.togglePlaying();
        }
        function next(): void {
            root.next();
        }
        function previous(): void {
            root.previous();
        }
    }
}
