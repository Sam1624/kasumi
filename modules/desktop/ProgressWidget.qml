import QtQuick
import qs.theme
import qs.services
import qs.components

// How much of the day, week, month and year is behind; the hour dots pulse
Item {
    id: root

    property var opts: ({})
    property bool live: true
    readonly property date now: Time.now
    readonly property real dayFrac: (now.getHours() * 3600 + now.getMinutes() * 60 + now.getSeconds()) / 86400
    readonly property real weekFrac: (((now.getDay() + 6) % 7) + dayFrac) / 7
    readonly property real monthFrac: (now.getDate() - 1 + dayFrac) / new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()
    readonly property real yearFrac: {
        const start = new Date(now.getFullYear(), 0, 1);
        const end = new Date(now.getFullYear() + 1, 0, 1);
        return (now - start) / (end - start);
    }
    readonly property var rows: [
        { label: I18n.tr("desktop.progress.day"), value: dayFrac },
        { label: I18n.tr("desktop.progress.week"), value: weekFrac },
        { label: I18n.tr("desktop.progress.month"), value: monthFrac },
        { label: I18n.tr("desktop.progress.year"), value: yearFrac }
    ]

    implicitWidth: 264
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: parent.width
        spacing: 12

        StyledText {
            width: parent.width
            text: I18n.tr("desktop.progress.title", {
                year: root.now.getFullYear(),
                pct: Math.floor(root.yearFrac * 100)
            })
            font.pixelSize: Theme.fontSizeLarge
            font.weight: Theme.fontWeightBold
            wrapMode: Text.WordWrap
        }

        Row {
            visible: root.opts.hours !== false
            spacing: (parent.width - 24 * 8) / 23

            Repeater {
                model: 24

                Rectangle {
                    id: dot
                    required property int index
                    readonly property bool current: index === root.now.getHours()
                    width: 8
                    height: 8
                    radius: 4
                    color: index <= root.now.getHours() ? Theme.accent : Qt.alpha(Theme.text, 0.12)

                    // A slow pulse at a low frame rate
                    property real t: 0
                    opacity: current && root.live ? 0.625 + 0.375 * Math.cos(t) : 1

                    Timer {
                        interval: 80
                        repeat: true
                        running: dot.current && root.live
                        onTriggered: dot.t = (dot.t + Math.PI * 2 * interval / 1800) % (Math.PI * 2)
                    }
                }
            }
        }

        Repeater {
            model: root.rows.length

            Column {
                required property int index
                readonly property var modelData: root.rows[index] || ({})
                width: parent.width
                spacing: 5

                Row {
                    width: parent.width

                    StyledText {
                        width: parent.width - pct.implicitWidth
                        text: modelData.label
                        color: Theme.subtext
                    }
                    StyledText {
                        id: pct
                        text: Math.floor(modelData.value * 100) + "%"
                        font.weight: Theme.fontWeightBold
                    }
                }
                Rectangle {
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Qt.alpha(Theme.text, 0.08)

                    Rectangle {
                        width: Math.max(height, parent.width * modelData.value)
                        height: parent.height
                        radius: 3
                        color: Theme.accent
                    }
                }
            }
        }
    }
}
