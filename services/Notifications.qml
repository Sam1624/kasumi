pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Notification store: receives notifications over D-Bus, keeps the history,
// drives toasts and Do Not Disturb.
Singleton {
    id: root

    property bool dnd: false
    onDndChanged: if (Persist.loaded)
        Persist.set("dnd", dnd)
    property bool centerOpen: false
    property int unread: 0
    property var toasts: []
    readonly property int maxToasts: 5
    property var collapsed: ({})
    property var times: ({})
    property real nowMs: Date.now()

    // Demo mode shows only notifications marked as made up (Demo.notify);
    // real ones still arrive and wait until it is off
    readonly property var list: Demo.active ? server.trackedNotifications.values.filter(n => Demo.isDemoNotification(n)) : server.trackedNotifications.values
    property int _realUnread: 0
    readonly property int count: list.length
    readonly property var groups: buildGroups(list)

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: true
        persistenceSupported: true

        onNotification: notif => {
            notif.tracked = true;
            root.register(notif);
        }
    }

    onCenterOpenChanged: if (centerOpen)
        markRead()

    Timer {
        interval: 20000
        running: root.count > 0
        repeat: true
        onTriggered: root.nowMs = Date.now()
    }

    function register(n) {
        var t = times;
        // A made-up notification may say how long ago it came
        var ago = Demo.isDemoNotification(n) ? (parseInt(n.hints[Demo.hint + "-ago"]) || 0) : 0;
        t[n.id] = Date.now() - ago * 60000;
        times = t;
        nowMs = Date.now();

        var id = n.id;
        n.closed.connect(function () {
            root.removeToast(n);
            root.forget(id);
        });

        if (Demo.active && !Demo.isDemoNotification(n)) {
            if (!centerOpen)
                _realUnread++;
            return;
        }

        if (!centerOpen)
            unread++;

        var critical = n.urgency === NotificationUrgency.Critical;
        if (!centerOpen && (!dnd || critical)) {
            // Past the limit the oldest calm toast steps aside (it stays in the centre)
            var next = toasts.concat([n]);
            while (next.length > root.maxToasts) {
                var drop = next.findIndex(function (x) {
                    return x.urgency !== NotificationUrgency.Critical;
                });
                if (drop < 0)
                    break;
                next.splice(drop, 1);
            }
            toasts = next;
        }
    }

    Connections {
        target: Demo
        function onActiveChanged() {
            if (Demo.active) {
                root._realUnread = root.unread;
                root.unread = 0;
                root.toasts = root.toasts.filter(x => Demo.isDemoNotification(x));
                return;
            }
            // The made-up ones go, the real ones come back
            const made = server.trackedNotifications.values.filter(x => Demo.isDemoNotification(x));
            for (const x of made)
                x.dismiss();
            root.toasts = [];
            root.unread = root._realUnread;
            root._realUnread = 0;
        }
    }

    function forget(id) {
        var t = times;
        delete t[id];
        times = t;
    }

    function removeToast(n) {
        toasts = toasts.filter(function (x) {
            return x !== n;
        });
    }

    function toastDone(n) {
        removeToast(n);
        if (n && n.tracked && n["transient"])
            n.dismiss();
    }

    function dismiss(n) {
        removeToast(n);
        if (n && n.tracked)
            n.dismiss();
    }

    function clearGroup(items) {
        var copy = [];
        for (var i = 0; i < items.length; i++)
            copy.push(items[i]);
        for (var j = 0; j < copy.length; j++)
            dismiss(copy[j]);
    }

    function clearAll() {
        var copy = [];
        for (var i = 0; i < list.length; i++)
            copy.push(list[i]);
        for (var j = 0; j < copy.length; j++)
            copy[j].dismiss();
        toasts = [];
        unread = 0;
    }

    function markRead() {
        unread = 0;
    }

    function toggleDnd() {
        dnd = !dnd;
    }

    function toggleGroup(app) {
        var c = Object.assign({}, collapsed);
        c[app] = !c[app];
        collapsed = c;
    }

    function buildGroups(values) {
        var order = [];
        var map = {};
        for (var i = values.length - 1; i >= 0; i--) {
            var n = values[i];
            var app = n.appName !== "" ? n.appName : I18n.tr("notifications.system");
            if (!map[app]) {
                map[app] = {
                    app: app,
                    items: []
                };
                order.push(map[app]);
            }
            map[app].items.push(n);
        }
        return order;
    }

    function timeAgo(id, now) {
        var t = times[id];
        if (!t)
            return "";
        var s = Math.floor((now - t) / 1000);
        if (s < 45)
            return I18n.tr("common.now");
        var m = Math.floor(s / 60);
        if (m < 60)
            return I18n.tr("units.minutes", {
                n: m
            });
        var h = Math.floor(m / 60);
        if (h < 24)
            return I18n.tr("units.hoursShort", {
                n: h
            });
        return I18n.tr("units.daysShort", {
            n: Math.floor(h / 24)
        });
    }

    Connections {
        target: Persist
        function onReady() {
            root.dnd = Persist.get("dnd", false);
        }
    }
    Component.onCompleted: if (Persist.loaded)
        dnd = Persist.get("dnd", false)
}
