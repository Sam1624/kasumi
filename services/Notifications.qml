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
    property var collapsed: ({})
    property var times: ({})
    property real nowMs: Date.now()

    readonly property var list: server.trackedNotifications.values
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
        t[n.id] = Date.now();
        times = t;
        nowMs = Date.now();

        if (!centerOpen)
            unread++;

        var critical = n.urgency === NotificationUrgency.Critical;
        if (!centerOpen && (!dnd || critical))
            toasts = toasts.concat([n]);

        var id = n.id;
        n.closed.connect(function () {
            root.removeToast(n);
            root.forget(id);
        });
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
        if (n && n["transient"])
            n.dismiss();
    }

    function dismiss(n) {
        removeToast(n);
        if (n)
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
