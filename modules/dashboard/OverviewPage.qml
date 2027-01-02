import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import "cards"

Item {
    id: overview

    property bool active: false
    property int gap: 10
    property bool editMode: false
    signal openTasks
    signal openMedia
    signal openSystem

    readonly property var defaultOrder: ["top", "music", "bottom"]
    readonly property var order: {
        const saved = Persist.get("overviewOrder", defaultOrder);
        return saved.filter(k => defaultOrder.indexOf(k) >= 0).concat(defaultOrder.filter(k => saved.indexOf(k) < 0));
    }
    readonly property var hidden: Persist.get("overviewHidden", [])
    readonly property var rowItems: ({
            top: rowTop,
            music: rowMusic,
            bottom: rowBottom
        })

    function isShown(key) {
        return editMode || hidden.indexOf(key) < 0;
    }

    function yOf(key) {
        let y = 0;
        for (const k of order) {
            if (k === key)
                return y;
            if (isShown(k))
                y += rowItems[k].implicitHeight + gap;
        }
        return y;
    }

    function moveRow(key, dir) {
        const o = order.slice();
        const i = o.indexOf(key), j = i + dir;
        if (j < 0 || j >= o.length)
            return;
        o[i] = o[j];
        o[j] = key;
        Persist.set("overviewOrder", o);
    }

    function toggleHidden(key) {
        const h = hidden.indexOf(key) >= 0 ? hidden.filter(k => k !== key) : hidden.concat([key]);
        Persist.set("overviewHidden", h);
    }

    onActiveChanged: if (!active)
        editMode = false

    implicitHeight: {
        let h = 0, n = 0;
        for (const k of order)
            if (isShown(k)) {
                h += rowItems[k].implicitHeight;
                n++;
            }
        return Math.max(60, h + Math.max(0, n - 1) * gap);
    }

    OverviewRow {
        id: rowTop
        key: "top"
        title: I18n.tr("overview.row.clockWeather")
        page: overview
        implicitHeight: topLayout.implicitHeight

        RowLayout {
            id: topLayout
            anchors.fill: parent
            spacing: overview.gap

            HeroClockCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            WeatherCard {
                visible: Weather.enabled
                Layout.preferredWidth: 268
                Layout.fillHeight: true
            }
        }
    }

    OverviewRow {
        id: rowMusic
        key: "music"
        title: I18n.tr("overview.row.player")
        page: overview
        implicitHeight: 128

        MusicCard {
            anchors.fill: parent
            active: overview.active && rowMusic.visible
            onOpenMedia: overview.openMedia()
        }
    }

    OverviewRow {
        id: rowBottom
        key: "bottom"
        title: I18n.tr("overview.row.calendarTasks")
        page: overview
        implicitHeight: bottomLayout.implicitHeight

        RowLayout {
            id: bottomLayout
            anchors.fill: parent
            spacing: overview.gap

            CalendarCard {
                Layout.fillWidth: true
            }

            ColumnLayout {
                Layout.fillWidth: false
                Layout.preferredWidth: 244
                Layout.fillHeight: true
                spacing: overview.gap

                TodayCard {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    onOpenTasks: overview.openTasks()
                }

                ResourceCard {
                    Layout.fillWidth: true
                    onOpenSystem: overview.openSystem()
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: !overview.editMode && overview.hidden.length >= overview.defaultOrder.length
        text: I18n.tr("overview.allHidden")
        color: Theme.subtext
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeSmall - 2
    }
}
