import QtQuick
import qs.theme
import qs.services
import qs.components

// Days, hours, minutes and seconds left until a date; New Year by default
Item {
    id: root

    property var opts: ({})
    readonly property date now: Time.now
    // "YYYY-MM-DD" or "YYYY-MM-DD HH:MM"; empty or invalid = next New Year
    readonly property var custom: {
        const m = String(opts.target || "").trim().match(/^(\d{4})-(\d{1,2})-(\d{1,2})(?:[ T](\d{1,2}):(\d{2}))?$/);
        if (!m)
            return null;
        const d = new Date(+m[1], +m[2] - 1, +m[3], m[4] ? +m[4] : 0, m[5] ? +m[5] : 0);
        return isNaN(d.getTime()) ? null : d;
    }
    readonly property date target: custom || new Date(now.getFullYear() + 1, 0, 1)
    readonly property string title: opts.title ? opts.title : (custom ? I18n.locale.toString(target, "d MMMM yyyy") : I18n.tr("desktop.countdown.newYear", {
        year: target.getFullYear()
    }))
    readonly property real remain: Math.max(0, Math.floor((target.getTime() - now.getTime()) / 1000))
    readonly property bool done: remain <= 0
    readonly property var parts: {
        const out = [
            { n: Math.floor(remain / 86400), key: "days" },
            { n: Math.floor(remain % 86400 / 3600), key: "hours" },
            { n: Math.floor(remain % 3600 / 60), key: "minutes" }
        ];
        if (opts.seconds !== false)
            out.push({ n: remain % 60, key: "seconds" });
        return out;
    }

    implicitWidth: col.implicitWidth
    implicitHeight: col.implicitHeight

    Column {
        id: col
        spacing: 12

        Row {
            spacing: 8

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.done ? "\uDB84\uDC56" : "\uDB81\uDD1F"
                color: Theme.accent
                font.family: Theme.iconFontFamily
                font.pixelSize: 16
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Theme.fontWeightBold
            }
        }

        StyledText {
            visible: root.done
            text: I18n.tr("desktop.countdown.done")
            color: Theme.accent
            font.pixelSize: 28
            font.weight: Font.Black
        }

        Row {
            visible: !root.done
            spacing: 8

            Repeater {
                model: root.parts

                Rectangle {
                    required property var modelData
                    required property int index
                    width: 58
                    height: 66
                    radius: Theme.innerRadius
                    color: Qt.alpha(Theme.text, 0.06)

                    Column {
                        anchors.centerIn: parent
                        spacing: 0

                        StyledText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: index === 0 ? String(modelData.n) : Time.pad(modelData.n)
                            color: index === 0 ? Theme.accent : Theme.text
                            font.pixelSize: 26
                            font.weight: Font.Black
                        }
                        StyledText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: I18n.tr("desktop.countdown." + modelData.key)
                            color: Theme.subtext
                            font.pixelSize: 10
                            font.weight: Theme.fontWeightMedium
                        }
                    }
                }
            }
        }
    }
}
