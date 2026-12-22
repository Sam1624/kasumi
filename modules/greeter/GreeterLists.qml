pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Users, sessions, themes and backgrounds found by greeter/list.sh.
Singleton {
    id: root

    property var users: []
    property var sessions: []
    property var themes: []
    // Paths inside the data folder
    property var backgrounds: []
    property bool loaded: false

    // Apart from the loop below: qmllint crashes on try inside switch
    function parseTheme(id, json) {
        try {
            return Object.assign(JSON.parse(json), {
                id: id
            });
        } catch (e) {
            console.warn("GreeterLists: broken theme", id, e);
            return null;
        }
    }

    Process {
        running: true
        command: ["sh", Quickshell.shellDir + "/greeter/list.sh", Quickshell.shellDir + "/greeter/themes", GreeterConfig.dataDir]
        stdout: StdioCollector {
            onStreamFinished: {
                const users = [], sessions = [], themes = [], backgrounds = [];
                for (const line of text.split("\n")) {
                    const f = line.split("\t");
                    switch (f[0]) {
                    case "user":
                        users.push({
                            login: f[1],
                            name: f[2] || f[1].charAt(0).toUpperCase() + f[1].slice(1)
                        });
                        break;
                    case "session":
                        sessions.push({
                            id: f[1],
                            name: f[2] || f[1],
                            desktops: f[3],
                            exec: f[4]
                        });
                        break;
                    case "theme":
                        const theme = root.parseTheme(f[1], f[2]);
                        if (theme)
                            themes.push(theme);
                        break;
                    case "background":
                        backgrounds.push(f[1]);
                        break;
                    }
                }
                root.users = users;
                root.sessions = sessions;
                root.themes = themes;
                root.backgrounds = backgrounds;
                root.loaded = true;
            }
        }
    }
}
