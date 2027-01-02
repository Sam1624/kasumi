import QtQuick
import qs.theme
import qs.services
import qs.components

// The sun on its arc between sunrise and sunset, and the phase of the moon
Item {
    id: root

    property var opts: ({})
    readonly property int nowMin: Time.hours * 60 + Time.minutes
    readonly property int riseMin: toMin(Weather.sunrise)
    readonly property int setMin: toMin(Weather.sunset)
    readonly property bool known: riseMin >= 0 && setMin > riseMin
    readonly property real dayFrac: known ? (nowMin - riseMin) / (setMin - riseMin) : -1
    readonly property bool day: dayFrac >= 0 && dayFrac <= 1

    // Moon age in days since a known new moon, as a fraction of the cycle
    readonly property real moonPhase: {
        const synodic = 29.530588853;
        const ref = Date.UTC(2000, 0, 6, 18, 14);
        const age = ((Time.now.getTime() - ref) / 86400000) % synodic;
        return (age < 0 ? age + synodic : age) / synodic;
    }
    readonly property int moonLit: Math.round((1 - Math.cos(2 * Math.PI * moonPhase)) / 2 * 100)
    readonly property string moonName: ["new", "waxingCrescent", "firstQuarter", "waxingGibbous", "full", "waningGibbous", "lastQuarter", "waningCrescent"][Math.floor(moonPhase * 8 + 0.5) % 8]

    function toMin(t) {
        const m = String(t || "").match(/^(\d{1,2}):(\d{2})/);
        return m ? Number(m[1]) * 60 + Number(m[2]) : -1;
    }

    implicitWidth: 300
    implicitHeight: col.implicitHeight

    onDayFracChanged: arc.requestPaint()

    Column {
        id: col
        width: parent.width
        spacing: 10

        Item {
            width: parent.width
            height: 96

            Canvas {
                id: arc
                anchors.fill: parent

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    const w = width, base = height - 10, rx = w / 2 - 14, ry = base - 14, cx = w / 2;
                    // Horizon
                    ctx.strokeStyle = Qt.alpha(Theme.text, 0.18);
                    ctx.lineWidth = 1;
                    ctx.beginPath();
                    ctx.moveTo(0, base);
                    ctx.lineTo(w, base);
                    ctx.stroke();
                    // The whole path, dashed
                    ctx.setLineDash([3, 5]);
                    ctx.strokeStyle = Qt.alpha(Theme.text, 0.28);
                    ctx.lineWidth = 2;
                    ctx.beginPath();
                    for (let i = 0; i <= 60; i++) {
                        const a = Math.PI * (1 - i / 60);
                        const x = cx + rx * Math.cos(a), y = base - ry * Math.sin(a);
                        if (i === 0)
                            ctx.moveTo(x, y);
                        else
                            ctx.lineTo(x, y);
                    }
                    ctx.stroke();
                    ctx.setLineDash([]);
                    if (!root.known)
                        return;
                    // The part of the day behind; at night the sun waits at an end
                    const f = Math.max(0, Math.min(1, root.dayFrac));
                    if (root.day) {
                        ctx.strokeStyle = Theme.accent;
                        ctx.lineWidth = 3;
                        ctx.lineCap = "round";
                        ctx.beginPath();
                        for (let i = 0; i <= 60; i++) {
                            const a = Math.PI * (1 - f * i / 60);
                            const x = cx + rx * Math.cos(a), y = base - ry * Math.sin(a);
                            if (i === 0)
                                ctx.moveTo(x, y);
                            else
                                ctx.lineTo(x, y);
                        }
                        ctx.stroke();
                    }
                    // The sun, or its place on the horizon at night
                    const a = Math.PI * (1 - f);
                    const sx = cx + rx * Math.cos(a), sy = root.day ? base - ry * Math.sin(a) : base;
                    ctx.fillStyle = Qt.alpha(Theme.warning, root.day ? 0.25 : 0.1);
                    ctx.beginPath();
                    ctx.arc(sx, sy, 13, 0, Math.PI * 2);
                    ctx.fill();
                    ctx.fillStyle = root.day ? Theme.warning : Qt.alpha(Theme.text, 0.35);
                    ctx.beginPath();
                    ctx.arc(sx, sy, 7, 0, Math.PI * 2);
                    ctx.fill();
                }
            }

            StyledText {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 10
                visible: !root.known
                text: I18n.tr("desktop.sky.noData")
                color: Theme.subtext
                font.pixelSize: 12
            }
        }

        Row {
            visible: root.known
            width: parent.width

            Row {
                id: riseRow
                spacing: 6

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\uDB81\uDD9C"
                    color: Theme.warning
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 15
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Weather.sunrise
                    font.weight: Theme.fontWeightBold
                }
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - riseRow.width - setRow.width
                horizontalAlignment: Text.AlignHCenter
                text: I18n.tr("desktop.sky.dayLength", {
                    h: Math.floor((root.setMin - root.riseMin) / 60),
                    m: (root.setMin - root.riseMin) % 60
                })
                color: Theme.subtext
                font.pixelSize: 11
            }
            Row {
                id: setRow
                spacing: 6

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "\uDB81\uDD9B"
                    color: Theme.warning
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 15
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Weather.sunset
                    font.weight: Theme.fontWeightBold
                }
            }
        }

        Rectangle {
            visible: root.opts.moon !== false
            width: parent.width
            height: 1
            color: Qt.alpha(Theme.text, 0.08)
        }

        Row {
            visible: root.opts.moon !== false
            spacing: 14

            Canvas {
                id: moon
                width: 40
                height: 40

                readonly property real phase: root.moonPhase
                onPhaseChanged: requestPaint()

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    const r = width / 2 - 1, cx = width / 2, cy = height / 2;
                    ctx.fillStyle = Qt.alpha(Theme.text, 0.1);
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, 0, Math.PI * 2);
                    ctx.fill();
                    // Lit limb on one side, the terminator back along an ellipse
                    const side = phase < 0.5 ? 1 : -1;
                    const c = Math.cos(2 * Math.PI * phase);
                    ctx.fillStyle = Theme.text;
                    ctx.beginPath();
                    for (let i = 0; i <= 40; i++) {
                        const t = -Math.PI / 2 + Math.PI * i / 40;
                        ctx.lineTo(cx + side * r * Math.cos(t), cy + r * Math.sin(t));
                    }
                    for (let i = 40; i >= 0; i--) {
                        const t = -Math.PI / 2 + Math.PI * i / 40;
                        ctx.lineTo(cx + side * r * c * Math.cos(t), cy + r * Math.sin(t));
                    }
                    ctx.closePath();
                    ctx.fill();
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                StyledText {
                    text: I18n.tr("desktop.sky.moon." + root.moonName)
                    font.weight: Theme.fontWeightBold
                }
                StyledText {
                    text: I18n.tr("desktop.sky.lit", {
                        n: root.moonLit
                    })
                    color: Theme.subtext
                    font.pixelSize: 11
                }
            }
        }
    }
}
