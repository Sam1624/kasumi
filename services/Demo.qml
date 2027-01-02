pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Demo mode: made-up data in place of everything personal (networks, music,
// notifications, tasks, weather, processes), for screenshots and videos.
// On with KASUMI_DEMO=1 at start or `qs ipc call demo on`; nothing real is
// changed or saved while it is on, and `qs ipc call demo off` brings the real
// data back.
Singleton {
    id: root

    property bool active: Quickshell.env("KASUMI_DEMO") === "1"

    // ── Bar ──
    // The tray keeps the icons of ordinary apps; agents stay out of the picture
    function hidesTrayItem(item) {
        return hiddenAppPattern.test((item.id || "") + " " + (item.title || "") + " " + (item.tooltipTitle || ""));
    }

    // Assistants stay out of the launcher too
    readonly property var hiddenAppPattern: /claude|anthropic|chatgpt|openai|gemini|copilot|ollama|perplexity|lm ?studio/i
    function hidesApp(entry) {
        return hiddenAppPattern.test((entry.id || "") + " " + (entry.name || ""));
    }

    // ── Network and devices ──
    readonly property string wifiName: "Home 5G"
    readonly property int wifiStrength: 82
    readonly property var wifiNetworks: [
        {
            ssid: "Home 5G",
            signal: 82,
            secure: true,
            active: true,
            known: true
        },
        {
            ssid: "Home",
            signal: 74,
            secure: true,
            active: false,
            known: true
        },
        {
            ssid: "Coffee Corner",
            signal: 51,
            secure: false,
            active: false,
            known: false
        },
        {
            ssid: "Studio 4",
            signal: 38,
            secure: true,
            active: false,
            known: false
        },
        {
            ssid: "Library Guest",
            signal: 22,
            secure: false,
            active: false,
            known: false
        }
    ]
    readonly property string bluetoothDevice: "Headphones"
    readonly property var bluetoothDevices: [
        {
            mac: "00:00:00:00:00:01",
            name: "Headphones",
            icon: "audio-headset",
            paired: true,
            connected: true,
            battery: 72
        },
        {
            mac: "00:00:00:00:00:02",
            name: "Keyboard",
            icon: "input-keyboard",
            paired: true,
            connected: false,
            battery: -1
        },
        {
            mac: "00:00:00:00:00:03",
            name: "Speaker",
            icon: "audio-speakers",
            paired: true,
            connected: false,
            battery: -1
        }
    ]
    readonly property string mouseName: "Wireless Mouse"
    readonly property int mousePercent: 76

    // ── Music ──
    readonly property string coverUrl: Qt.resolvedUrl("../assets/demo/cover.svg")
    readonly property string avatarUrl: Qt.resolvedUrl("../assets/demo/avatar.svg")
    readonly property var tracks: [
        {
            title: "Neon Rain",
            artist: "Kasumi Lights",
            album: "Night Drive",
            length: 214
        },
        {
            title: "Glass Harbor",
            artist: "Kasumi Lights",
            album: "Night Drive",
            length: 187
        },
        {
            title: "Slow Signal",
            artist: "Paper Moons",
            album: "Quiet Hours",
            length: 241
        }
    ]
    property int trackIndex: 0
    onActiveChanged: if (active) {
        trackIndex = 0;
        demoPlayer.position = 52;
        demoPlayer.isPlaying = true;
    }
    readonly property var track: tracks[trackIndex]

    // Shaped like an MprisPlayer for what the shell reads of one
    readonly property QtObject player: demoPlayer
    QtObject {
        id: demoPlayer
        property bool isPlaying: true
        property real position: 52
        readonly property real length: root.track.length
        readonly property string trackTitle: root.track.title
        readonly property string trackArtist: root.track.artist
        readonly property string trackAlbum: root.track.album
        readonly property string trackArtUrl: root.coverUrl
        readonly property string identity: "Music"
        readonly property string desktopEntry: ""
        readonly property bool canSeek: true
        readonly property bool canTogglePlaying: true
        readonly property bool canGoNext: true
        readonly property bool canGoPrevious: true
        property bool shuffle: false
        readonly property bool shuffleSupported: true
        property int loopState: 0
        readonly property bool loopSupported: true
        property real volume: 0.7
        readonly property bool volumeSupported: true

        function togglePlaying() {
            isPlaying = !isPlaying;
        }
        function next() {
            root.trackIndex = (root.trackIndex + 1) % root.tracks.length;
            position = 0;
        }
        function previous() {
            if (position > 5)
                position = 0;
            else {
                root.trackIndex = (root.trackIndex + root.tracks.length - 1) % root.tracks.length;
                position = 0;
            }
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.active && demoPlayer.isPlaying
        onTriggered: {
            // The track repeats, so a recording never lands on one without lyrics
            if (demoPlayer.position + 1 >= demoPlayer.length)
                demoPlayer.position = 0;
            else
                demoPlayer.position += 1;
        }
    }

    // Lyrics of the first track; the others have none
    readonly property var lyrics: trackIndex !== 0 ? [] : [
        {
            time: 0,
            text: "♪"
        },
        {
            time: 14,
            text: "Streetlights hum a colour I can't name"
        },
        {
            time: 21,
            text: "Every window holds a little flame"
        },
        {
            time: 28,
            text: "I keep the city running in my head"
        },
        {
            time: 35,
            text: "Walking home on everything you said"
        },
        {
            time: 43,
            text: "Neon rain, neon rain"
        },
        {
            time: 48,
            text: "Washing all the grey out of the lane"
        },
        {
            time: 55,
            text: "Neon rain, say my name"
        },
        {
            time: 61,
            text: "Nothing in this light looks quite the same"
        },
        {
            time: 70,
            text: "♪"
        },
        {
            time: 84,
            text: "Taxis paint the puddles gold and blue"
        },
        {
            time: 91,
            text: "Half the stars are rooftops, half are true"
        },
        {
            time: 98,
            text: "I could count the reasons, but I won't"
        },
        {
            time: 105,
            text: "Some things shine the brightest when they don't"
        },
        {
            time: 113,
            text: "Neon rain, neon rain"
        },
        {
            time: 118,
            text: "Washing all the grey out of the lane"
        }
    ]

    // ── Tasks ──
    function isoDay(offset) {
        const d = new Date();
        d.setDate(d.getDate() + offset);
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }
    function todos() {
        const t = Date.now();
        const h = 3600 * 1000;
        return [
            {
                id: 1,
                text: "Finish the landing page mockups",
                done: false,
                created: t - 30 * h,
                priority: 3,
                due: isoDay(0)
            },
            {
                id: 2,
                text: "Reply to the design feedback",
                done: false,
                created: t - 20 * h,
                priority: 2,
                due: isoDay(0)
            },
            {
                id: 3,
                text: "Book the train tickets",
                done: false,
                created: t - 50 * h,
                priority: 1,
                due: isoDay(1)
            },
            {
                id: 4,
                text: "Water the plants",
                done: false,
                created: t - 8 * h,
                priority: 0,
                due: isoDay(2)
            },
            {
                id: 5,
                text: "Read two chapters of the Go book",
                done: false,
                created: t - 70 * h,
                priority: 0,
                due: ""
            },
            {
                id: 6,
                text: "Morning run",
                done: true,
                created: t - 10 * h,
                priority: 1,
                due: isoDay(0)
            },
            {
                id: 7,
                text: "Back up the photos",
                done: true,
                created: t - 40 * h,
                priority: 0,
                due: ""
            }
        ];
    }

    readonly property string noteText: "Ideas for the weekend:\n• try the new ramen place\n• finish the sketchbook\n• call grandma"

    // ── Launcher ──
    readonly property var links: [
        {
            name: "GitHub",
            url: "https://github.com",
            icon: "󰊤"
        },
        {
            name: "Hyprland wiki",
            url: "https://wiki.hypr.land",
            icon: "󰖟"
        },
        {
            name: "Quickshell docs",
            url: "https://quickshell.org/docs",
            icon: "󰈙"
        },
        {
            name: "Arch wiki",
            url: "https://wiki.archlinux.org",
            icon: "󰣇"
        }
    ]

    // ── System ──
    readonly property var processes: [
        {
            pid: 1312,
            ppid: 1,
            name: "firefox",
            cpu: 7.4,
            mem: 6.1,
            state: "S",
            rss: 1020000,
            threads: 96,
            user: "sam",
            cmd: "/usr/lib/firefox/firefox"
        },
        {
            pid: 1420,
            ppid: 1312,
            name: "Isolated Web Co",
            cpu: 3.2,
            mem: 2.8,
            state: "S",
            rss: 470000,
            threads: 31,
            user: "sam",
            cmd: "/usr/lib/firefox/firefox -contentproc"
        },
        {
            pid: 988,
            ppid: 1,
            name: "Hyprland",
            cpu: 4.1,
            mem: 1.9,
            state: "S",
            rss: 320000,
            threads: 18,
            user: "sam",
            cmd: "Hyprland"
        },
        {
            pid: 1104,
            ppid: 988,
            name: "quickshell",
            cpu: 2.6,
            mem: 2.2,
            state: "S",
            rss: 360000,
            threads: 24,
            user: "sam",
            cmd: "qs"
        },
        {
            pid: 2210,
            ppid: 988,
            name: "code",
            cpu: 1.8,
            mem: 4.3,
            state: "S",
            rss: 720000,
            threads: 40,
            user: "sam",
            cmd: "/usr/lib/code/code"
        },
        {
            pid: 2390,
            ppid: 988,
            name: "kitty",
            cpu: 0.9,
            mem: 0.6,
            state: "S",
            rss: 98000,
            threads: 12,
            user: "sam",
            cmd: "kitty"
        },
        {
            pid: 2402,
            ppid: 2390,
            name: "zsh",
            cpu: 0.1,
            mem: 0.1,
            state: "S",
            rss: 12000,
            threads: 1,
            user: "sam",
            cmd: "zsh"
        },
        {
            pid: 1610,
            ppid: 988,
            name: "pipewire",
            cpu: 0.7,
            mem: 0.3,
            state: "S",
            rss: 41000,
            threads: 3,
            user: "sam",
            cmd: "/usr/bin/pipewire"
        }
    ]

    // ── Weather: a wttr.in answer, so Weather parses and translates it as usual ──
    function weatherJson() {
        const desc = {
            "113": ["Sunny", "Солнечно"],
            "116": ["Partly cloudy", "Переменная облачность"],
            "119": ["Cloudy", "Облачно"],
            "176": ["Patchy rain nearby", "Местами дождь"]
        };
        const d = c => ({
                weatherDesc: [
                    {
                        value: desc[c][0]
                    }
                ],
                lang_ru: [
                    {
                        value: desc[c][1]
                    }
                ]
            });
        const days = [[17, 11, ["116", "116", "113", "113", "113", "116", "116", "119"], [0, 0, 0, 0, 5, 10, 10, 20]], [15, 10, ["119", "119", "176", "176", "119", "116", "116", "116"], [20, 30, 60, 70, 40, 20, 10, 10]], [18, 12, ["113", "113", "113", "113", "116", "116", "113", "113"], [0, 0, 0, 0, 0, 5, 0, 0]]];
        const weather = days.map((w, i) => ({
                    date: isoDay(i),
                    maxtempC: String(w[0]),
                    mintempC: String(w[1]),
                    astronomy: [
                        {
                            sunrise: "07:55 AM",
                            sunset: "05:26 PM"
                        }
                    ],
                    hourly: w[2].map((c, j) => Object.assign({
                                time: String(j * 300),
                                tempC: String(Math.round(w[1] + (w[0] - w[1]) * Math.sin(Math.PI * Math.max(0, j - 1) / 7))),
                                weatherCode: c,
                                chanceofrain: String(w[3][j])
                            }, d(c)))
                }));
        return JSON.stringify({
            current_condition: [Object.assign({
                    temp_C: "16",
                    FeelsLikeC: "15",
                    weatherCode: "116",
                    humidity: "64",
                    windspeedKmph: "12",
                    uvIndex: "2"
                }, d("116"))],
            weather: weather,
            nearest_area: [
                {
                    areaName: [
                        {
                            value: "Lisbon"
                        }
                    ]
                }
            ]
        });
    }

    // ── Notifications: real ones, marked so only they show in demo mode ──
    readonly property string hint: "x-kasumi-demo"
    function isDemoNotification(n) {
        return !!(n && n.hints && n.hints[hint]);
    }
    function notify() {
        const send = (delay, app, icon, summary, body, ago) => "sleep " + delay + "; notify-send -a '" + app + "' -i '" + icon + "' -h string:" + hint + ":1 -h int:" + hint + "-ago:" + ago + " '" + summary + "' '" + body + "'";
        Quickshell.execDetached(["sh", "-c", [send(0, "Calendar", "x-office-calendar", "Design review", "Starts in 15 minutes · Room 2", 42), send(0.3, "Downloads", "folder-download", "Download complete", "wallpapers-pack.zip · 48 MB", 18), send(1.2, "Messages", "mail-message-new", "Alex", "Are we still on for dinner at 7?", 0)].join("; ")]);
    }

    IpcHandler {
        target: "demo"

        function on(): void {
            root.active = true;
        }
        function off(): void {
            root.active = false;
        }
        function toggle(): void {
            root.active = !root.active;
        }
        function status(): string {
            return root.active ? "on" : "off";
        }
        // Three notifications as if they had just come in
        function notify(): void {
            root.notify();
        }
    }
}
