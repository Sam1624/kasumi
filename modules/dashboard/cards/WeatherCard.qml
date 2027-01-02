import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

DashCard {
    id: card

    property int pageIdx: 0

    implicitHeight: col.implicitHeight + 32
    clip: true

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: card.pageIdx = (card.pageIdx + 1) % 2
    }

    Row {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 16
        spacing: 4
        z: 2

        Repeater {
            model: 2
            delegate: Rectangle {
                required property int index
                width: index === card.pageIdx ? 14 : 6
                height: 6
                radius: 3
                color: index === card.pageIdx ? Theme.accent : Qt.alpha(Theme.text, 0.15)

                Behavior on width {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    ColumnLayout {
        id: col
        width: card.width - 32
        anchors.top: parent.top
        anchors.topMargin: 16
        spacing: 8
        x: card.pageIdx === 0 ? 16 : -card.width
        opacity: card.pageIdx === 0 ? 1 : 0

        Behavior on x {
            NumberAnimation {
                duration: Theme.animPanel
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animNormal
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            StyledText {
                text: Weather.glyph
                opacity: Weather.current ? 1 : 0.4
                font.pixelSize: 46
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    text: Weather.current ? Weather.current.temp + "°" : (Weather.error || !Weather.enabled ? "—" : "…")
                    color: Theme.accent
                    font.pixelSize: 40
                    font.weight: Font.Black
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Weather.current ? Weather.current.desc : I18n.tr(!Weather.enabled ? "weather.off" : Weather.error ? "weather.noData" : "weather.loading")
                    font.pixelSize: Theme.fontSizeSmall - 2
                    elide: Text.ElideRight
                }

                IconLabel {
                    Layout.fillWidth: true
                    visible: Weather.area !== ""
                    icon: ""
                    spaces: 1
                    text: Weather.area
                    color: Theme.subtext
                    pixelSize: Theme.fontSizeSmall - 3
                    elide: Text.ElideRight
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            spacing: 5
            visible: Weather.current !== null

            WeatherChip {
                icon: ""
                text: Weather.current ? Weather.current.feels + "°" : ""
            }
            WeatherChip {
                icon: ""
                text: Weather.current ? Weather.current.humidity + "%" : ""
            }
            WeatherChip {
                icon: ""
                text: Weather.current ? Weather.current.wind + " " + I18n.tr("units.kmh") : ""
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            visible: Weather.forecast.length > 0

            Repeater {
                model: Weather.forecast

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: fc.implicitHeight + 12
                    radius: Theme.innerRadius
                    color: Qt.alpha(Theme.base, 0.45)

                    ColumnLayout {
                        id: fc
                        anchors.centerIn: parent
                        spacing: 1

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.day
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 4
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Weather.glyphFor(modelData.code)
                            font.pixelSize: 18
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.max + "°/" + modelData.min + "°"
                            font.pixelSize: Theme.fontSizeSmall - 3
                            font.weight: Theme.fontWeightBold
                        }
                    }
                }
            }
        }
    }

    Item {
        id: page2
        width: card.width - 32
        height: card.height - 32
        y: 16
        x: card.pageIdx === 1 ? 16 : card.width
        opacity: card.pageIdx === 1 ? 1 : 0

        Behavior on x {
            NumberAnimation {
                duration: Theme.animPanel
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animNormal
            }
        }

        StyledText {
            id: p2title
            text: I18n.tr("weather.hourly")
            color: Theme.accent
            font.pixelSize: Theme.fontSizeSmall - 1
            font.weight: Theme.fontWeightBold
        }

        Canvas {
            id: chart
            anchors.top: p2title.bottom
            anchors.topMargin: 6
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: chips.top
            anchors.bottomMargin: 6

            readonly property var pts: Weather.hourly
            readonly property color lineColor: Theme.accent
            readonly property color textColor: Theme.text
            readonly property color subColor: Theme.subtext
            onPtsChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onLineColorChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const p = pts;
                if (!p || p.length < 2)
                    return;
                const temps = p.map(x => x.temp);
                const lo = Math.min.apply(null, temps), hi = Math.max.apply(null, temps);
                const top = 16, bottom = height - 16;
                const stepX = (width - 16) / (p.length - 1);
                const xy = p.map((x, i) => [8 + i * stepX, hi === lo ? (top + bottom) / 2 : bottom - (x.temp - lo) / (hi - lo) * (bottom - top)]);

                const grad = ctx.createLinearGradient(0, top, 0, height);
                grad.addColorStop(0, Qt.rgba(lineColor.r, lineColor.g, lineColor.b, 0.35));
                grad.addColorStop(1, Qt.rgba(lineColor.r, lineColor.g, lineColor.b, 0));
                ctx.beginPath();
                ctx.moveTo(xy[0][0], xy[0][1]);
                for (let i = 1; i < xy.length; i++) {
                    const mx = (xy[i - 1][0] + xy[i][0]) / 2;
                    ctx.bezierCurveTo(mx, xy[i - 1][1], mx, xy[i][1], xy[i][0], xy[i][1]);
                }
                ctx.lineTo(xy[xy.length - 1][0], height);
                ctx.lineTo(xy[0][0], height);
                ctx.closePath();
                ctx.fillStyle = grad;
                ctx.fill();

                ctx.beginPath();
                ctx.moveTo(xy[0][0], xy[0][1]);
                for (let i = 1; i < xy.length; i++) {
                    const mx = (xy[i - 1][0] + xy[i][0]) / 2;
                    ctx.bezierCurveTo(mx, xy[i - 1][1], mx, xy[i][1], xy[i][0], xy[i][1]);
                }
                ctx.strokeStyle = lineColor;
                ctx.lineWidth = 2.5;
                ctx.stroke();

                ctx.font = "bold 10px '" + Theme.fontFamily + "'";
                ctx.textAlign = "center";
                for (let i = 0; i < xy.length; i++) {
                    ctx.fillStyle = lineColor;
                    ctx.beginPath();
                    ctx.arc(xy[i][0], xy[i][1], 3, 0, Math.PI * 2);
                    ctx.fill();
                    if (i % 2 === 0 || p.length <= 5) {
                        ctx.fillStyle = textColor;
                        ctx.fillText(p[i].temp + "°", xy[i][0], xy[i][1] - 7);
                        ctx.fillStyle = subColor;
                        ctx.fillText(p[i].label.substring(0, 2), xy[i][0], height - 2);
                    }
                }
            }
        }

        Flow {
            id: chips
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: 5

            WeatherChip {
                visible: Weather.sunrise !== ""
                icon: "󰖜"
                text: Weather.sunrise
            }
            WeatherChip {
                visible: Weather.sunset !== ""
                icon: "󰖛"
                text: Weather.sunset
            }
            WeatherChip {
                visible: Weather.uv >= 0
                icon: "󰖙"
                text: I18n.tr("weather.uv", {
                    n: Weather.uv
                })
            }
        }
    }
}
