import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import qs.services

// Login state shared by all monitors. The password goes to greetd, which
// checks it through PAM and starts the session once the greeter has quit.
Scope {
    id: root

    property bool preview: false
    // `greeter.sh test` from a running session: check the password, start nothing
    readonly property bool dry: (Quickshell.env("KASUMI_GREETER_DRY") || "") !== ""

    property string buffer: ""
    // idle | auth | prompt (PAM asks for something else, e.g. a code) | fail | error
    property string state: "idle"
    property string message: ""
    property string prompt: ""
    property bool echo: false
    property int failCount: 0
    // Success: the exit animation plays, then the session starts
    property bool leaving: false
    readonly property bool busy: state === "auth" || leaving

    readonly property var users: GreeterLists.users
    readonly property var sessions: GreeterLists.sessions
    property int userIndex: 0
    property int sessionIndex: 0
    readonly property var user: users[userIndex] ?? null
    readonly property var session: sessions[sessionIndex] ?? null

    property bool passwordSent: false

    signal failed

    function submit() {
        if (busy || buffer === "")
            return;
        message = "";
        if (state === "prompt") {
            state = "auth";
            Greetd.respond(buffer);
            buffer = "";
            return;
        }
        if (!Greetd.available)
            return fail("error", I18n.tr("greeter.unavailable"));
        if (!user)
            return fail("error", I18n.tr("greeter.noUsers"));
        if (!session)
            return fail("error", I18n.tr("greeter.noSessions"));
        state = "auth";
        passwordSent = false;
        Greetd.createSession(user.login);
    }

    function fail(newState, text) {
        buffer = "";
        prompt = "";
        echo = false;
        leaving = false;
        state = newState;
        message = text;
        failed();
    }

    function clear() {
        buffer = "";
        if (state === "prompt") {
            Greetd.cancelSession();
            prompt = "";
            echo = false;
            state = "idle";
        }
    }

    function selectUser(i) {
        if (busy || i < 0 || i >= users.length)
            return;
        clear();
        userIndex = i;
        const last = (GreeterConfig.memory.sessions || {})[users[i].login];
        const at = sessions.findIndex(s => s.id === last);
        if (at >= 0)
            sessionIndex = at;
    }

    function selectSession(i) {
        if (!busy && i >= 0 && i < sessions.length)
            sessionIndex = i;
    }

    // Quote a string for sh
    function quote(s) {
        return "'" + s.replace(/'/g, "'\\''") + "'";
    }

    function launch() {
        const s = session;
        if (dry)
            return Greetd.launch(["true"], [], false);
        // Drop desktop-entry field codes (%f, %U…). The session runs through the
        // user's login shell, so /etc/profile, ~/.zprofile etc. are applied.
        const exec = s.exec.replace(/%[a-zA-Z]/g, "").trim();
        const command = "\"${SHELL:-/bin/sh}\" -l -c " + quote("exec systemd-cat -t kasumi-session " + exec);
        const env = ["XDG_SESSION_TYPE=wayland", "XDG_SESSION_DESKTOP=" + s.id, "DESKTOP_SESSION=" + s.id,
            // Picked up by services/LoginScreen.qml, once per login
            "KASUMI_LANGUAGE=" + I18n.language, "KASUMI_LOGIN_ID=" + Date.now()];
        if (s.desktops !== "")
            env.push("XDG_CURRENT_DESKTOP=" + s.desktops);
        Greetd.launch([command], env, false);
    }

    onBufferChanged: if (buffer !== "" && (state === "fail" || state === "error"))
        state = "idle"

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) {
                // Fingerprint hints, "account is locked" and the like
                root.message = message;
                return;
            }
            if (!root.passwordSent) {
                root.passwordSent = true;
                Greetd.respond(root.buffer);
                return;
            }
            root.buffer = "";
            root.prompt = message.replace(/:\s*$/, "");
            root.echo = echoResponse;
            root.state = "prompt";
        }

        function onAuthFailure(message) {
            root.failCount += 1;
            root.fail("fail", root.message || I18n.tr("lock.wrong"));
        }

        function onError(error) {
            // After a wrong password greetd has already ended the session, so
            // the cancel that Quickshell sends on its own fails ("unable to send
            // message: Connection refused"). Nothing was asked of greetd then:
            // keep the wrong-password message, the next attempt works.
            if (root.state !== "auth" && root.state !== "prompt") {
                console.warn("greetd:", error);
                return;
            }
            root.fail("error", I18n.tr("greeter.error", {
                error: error
            }));
        }

        function onReadyToLaunch() {
            root.buffer = "";
            root.message = "";
            root.leaving = true;
            root.remember();
            launchTimer.start();
        }

        function onLaunched() {
            if (markFile.path !== "")
                markFile.setText("ok\n");
            Qt.quit();
        }
    }

    // Let the exit animation play: greetd wants the greeter gone right after launch()
    Timer {
        id: launchTimer
        interval: 520
        onTriggered: root.launch()
    }

    // ── Last user and session ──
    function remember() {
        const last = Object.assign({}, GreeterConfig.memory.sessions);
        last[user.login] = session.id;
        GreeterConfig.remember({
            user: user.login,
            sessions: last
        });
    }

    readonly property bool listed: GreeterLists.loaded && GreeterConfig.ready
    onListedChanged: restore()
    Component.onCompleted: restore()

    function restore() {
        if (!listed)
            return;
        const login = GreeterConfig.memory.user || GreeterConfig.defaultUser;
        sessionIndex = Math.max(0, sessions.findIndex(s => s.id === GreeterConfig.defaultSession));
        selectUser(Math.max(0, users.findIndex(u => u.login === login)));
    }

    // Tells greeter/launch.sh that a session was really started
    FileView {
        id: markFile
        path: Quickshell.env("KASUMI_GREETER_MARK") || ""
        blockWrites: true
        printErrors: false
    }
}
