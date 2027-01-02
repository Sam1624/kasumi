pragma Singleton
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.config

// Translations for every user-facing string in the shell.
//
// Strings live in i18n/<code>.json (nested objects, looked up by dotted key).
// en.json is the reference: any key missing from the active language falls back
// to English, then to the key itself. See i18n/README.md.
//
//   I18n.tr("battery.app")                       -> "Battery"
//   I18n.tr("notifications.count", { n: 3 })     -> "3 notifications" (plural forms)
//   I18n.tr("dashboard.greeting.morning", { name: "Sam" })
//   I18n.date(new Date(), "dddd, d MMMM")        -> localized date
Singleton {
    id: root

    readonly property string dir: Quickshell.shellDir + "/i18n"
    readonly property string fallbackCode: "en"

    // The C and POSIX locales (LANG=C.UTF-8 on minimal Ubuntu) name no language
    readonly property string systemCode: {
        const code = Qt.locale().name.split("_")[0];
        return /^[a-z]{2,3}$/.test(code) ? code : fallbackCode;
    }
    readonly property string preferred: Persist.get("language", Config.language || "")
    // A "C" saved by an older version counts as nothing chosen
    readonly property string language: /^[a-z]{2,3}$/.test(preferred) ? preferred : systemCode

    property var strings: ({})
    property var fallback: ({})
    property var meta: ({})
    property var languages: [
        {
            code: "en",
            name: "English"
        }
    ]

    readonly property var locale: Qt.locale(meta.locale || "en_US")

    function setLanguage(code) {
        if (!/^[a-z]{2,3}$/.test(code))
            code = fallbackCode;
        Persist.set("language", code);
    }

    function tr(key, args) {
        let value = strings[key];
        if (value === undefined)
            value = fallback[key];
        if (value === undefined)
            return key;
        if (Array.isArray(value))
            value = value[pluralIndex(args && args.n !== undefined ? args.n : 1)] ?? value[value.length - 1];
        if (args)
            value = value.replace(/\{(\w+)\}/g, (m, k) => args[k] !== undefined ? args[k] : m);
        return value;
    }

    function date(d, format) {
        return capitalize(locale.toString(d, format));
    }

    function capitalize(s) {
        return s ? s.charAt(0).toLocaleUpperCase(locale.name) + s.slice(1) : s;
    }

    function monthName(m, abbreviated) {
        return capitalize(locale.standaloneMonthName(m, abbreviated ? Locale.ShortFormat : Locale.LongFormat).replace(/\.$/, ""));
    }

    function dayName(d, abbreviated) {
        return capitalize(locale.standaloneDayName(d, abbreviated ? Locale.ShortFormat : Locale.LongFormat).replace(/\.$/, ""));
    }

    function pluralIndex(n) {
        n = Math.abs(Math.floor(n));
        switch (meta.plural || "one-other") {
        case "none":
            return 0;
        case "east-slavic":
            if (n % 10 === 1 && n % 100 !== 11)
                return 0;
            if (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 10 || n % 100 >= 20))
                return 1;
            return 2;
        case "one-other-zero-one":
            return n <= 1 ? 0 : 1;
        default:
            return n === 1 ? 0 : 1;
        }
    }

    function flatten(obj, prefix, out) {
        for (const k in obj) {
            if (k === "_meta")
                continue;
            const v = obj[k];
            const key = prefix ? prefix + "." + k : k;
            if (v !== null && typeof v === "object" && !Array.isArray(v))
                flatten(v, key, out);
            else
                out[key] = v;
        }
        return out;
    }

    function parse(view) {
        try {
            return JSON.parse(view.text());
        } catch (e) {
            console.warn("i18n: cannot parse", view.path, e);
            return null;
        }
    }

    FileView {
        id: current
        path: root.dir + "/" + root.language + ".json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const data = root.parse(current);
            if (!data) {
                retryCurrent.restart();
                return;
            }
            root.meta = data._meta || {};
            root.strings = root.flatten(data, "", {});
        }
        onLoadFailed: {
            root.meta = {};
            root.strings = {};
        }
    }

    FileView {
        id: fallbackFile
        path: root.dir + "/" + root.fallbackCode + ".json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const data = root.parse(fallbackFile);
            if (data)
                root.fallback = root.flatten(data, "", {});
            else
                retryFallback.restart();
        }
    }

    // A file caught half-written (an editor or git saving it) parses on a
    // second read; until then the strings already loaded stay
    Timer {
        id: retryCurrent
        interval: 300
        onTriggered: current.reload()
    }
    Timer {
        id: retryFallback
        interval: 300
        onTriggered: fallbackFile.reload()
    }

    IpcHandler {
        target: "i18n"

        function set(code: string): void {
            root.setLanguage(code);
        }
        function get(): string {
            return root.language;
        }
        function list(): string {
            return root.languages.map(l => l.code + "\t" + l.name).join("\n");
        }
    }

    FolderListModel {
        id: files
        folder: "file://" + root.dir
        nameFilters: ["*.json"]
        showDirs: false
    }

    Instantiator {
        model: files
        delegate: FileView {
            id: langFile
            required property string fileName
            path: root.dir + "/" + fileName
            blockLoading: true
            onLoaded: {
                const data = root.parse(langFile);
                const code = langFile.fileName.replace(/\.json$/, "");
                const name = data && data._meta ? data._meta.name : code;
                const list = root.languages.filter(l => l.code !== code);
                list.push({
                    code: code,
                    name: name
                });
                list.sort((a, b) => a.code.localeCompare(b.code));
                root.languages = list;
            }
        }
    }
}
