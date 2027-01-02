pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.theme

// Keeps the shell and the login screen (greeter.qml) in step:
//  - the language picked on the login screen becomes the language of the shell,
//    once per login, so it can still be changed in Settings afterwards;
//  - language, avatar and wallpaper colours go back to the login screen;
//  - its backgrounds are picked, added and removed from Settings → Lock.
// Does nothing if the login screen is not installed.
Singleton {
    id: root

    // Settings and backgrounds of the login screen, owned by the user
    readonly property string dataDir: "/var/lib/kasumi-greeter"
    readonly property string backgroundsDir: dataDir + "/backgrounds"
    readonly property string thumbsDir: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/kasumi-greeter/thumbs"
    property bool installed: false
    // File name in backgroundsDir, "" = the scene of the theme
    property string background: ""
    property string lastError: ""
    readonly property bool busy: edit.running
    // Bumped when new video thumbnails are ready
    property int thumbsGeneration: 0

    readonly property var videoExt: ["mp4", "webm", "mkv", "mov", "m4v", "avi"]
    readonly property var imageExt: ["png", "jpg", "jpeg", "webp", "gif"]

    function isVideo(name) {
        return videoExt.indexOf(String(name).split(".").pop().toLowerCase()) >= 0;
    }

    function fileUrl(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    // What a tile shows: the picture itself, or the first frame of a video
    function thumbUrl(name) {
        return fileUrl(isVideo(name) ? thumbsDir + "/" + name + ".jpg" : backgroundsDir + "/" + name);
    }

    // Copies files in and uses the first one
    function addBackgrounds(paths) {
        const files = paths.filter(p => p !== "");
        if (files.length > 0)
            run(["background"].concat(files));
    }

    function setBackground(name) {
        run(["background", name === "" ? "none" : name]);
    }

    function removeBackground(name) {
        run(["background", "--remove", name]);
    }

    // The login screen in a window, with a fake password check
    function preview() {
        Quickshell.execDetached(["sh", Quickshell.shellDir + "/scripts/greeter.sh", "preview"]);
    }

    function makeThumbs() {
        if (installed && !thumbs.running)
            thumbs.running = true;
    }

    function run(args) {
        if (edit.running) {
            queue.push(args);
            return;
        }
        lastError = "";
        edit.command = ["sh", Quickshell.shellDir + "/scripts/greeter.sh"].concat(args);
        edit.running = true;
    }
    property var queue: []

    Process {
        id: edit
        stderr: StdioCollector {
            id: editErr
        }
        onExited: code => {
            if (code !== 0)
                root.lastError = editErr.text.trim().replace(/^greeter: /, "");
            configFile.reload();
            root.makeThumbs();
            if (root.queue.length > 0)
                root.run(root.queue.shift());
        }
    }

    Process {
        id: thumbs
        command: ["sh", Quickshell.shellDir + "/greeter/thumbs.sh", root.dataDir, root.thumbsDir]
        onExited: root.thumbsGeneration++
    }

    FileView {
        id: configFile
        path: root.dataDir + "/config.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const c = JSON.parse(text());
                root.background = String(c.background || "").replace(/^backgrounds\//, "");
                root.installed = true;
            } catch (e) {
                root.installed = false;
            }
        }
        onLoadFailed: root.installed = false
    }

    // Called from shell.qml: a singleton is created on first use
    function start() {
        if (Persist.loaded)
            adopt();
    }

    function adopt() {
        const login = Quickshell.env("KASUMI_LOGIN_ID") || "";
        const language = Quickshell.env("KASUMI_LANGUAGE") || "";
        if (login !== "" && language !== "" && Persist.get("loginId", "") !== login) {
            Persist.set("loginId", login);
            I18n.setLanguage(language);
        }
        syncTimer.restart();
    }

    Connections {
        target: Persist
        function onReady() {
            root.adopt();
        }
    }
    Connections {
        target: I18n
        function onLanguageChanged() {
            syncTimer.restart();
        }
    }
    Connections {
        target: Config
        function onAvatarPathChanged() {
            syncTimer.restart();
        }
    }
    Connections {
        target: WallustColors
        function onColor4Changed() {
            syncTimer.restart();
        }
    }

    // Colours fade and settings are saved with a delay, so wait for things to settle
    Timer {
        id: syncTimer
        interval: 2500
        onTriggered: sync.running = true
    }

    Process {
        id: sync
        command: ["sh", Quickshell.shellDir + "/scripts/greeter.sh", "sync", "--quiet"]
    }
}
