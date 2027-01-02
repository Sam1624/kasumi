import QtQuick
import qs.theme
import qs.services
import qs.components

// Time with the date and the weather under it
Item {
    id: root

    property var opts: ({})
    property bool live: true

    implicitWidth: Math.max(240, col.implicitWidth)
    implicitHeight: col.implicitHeight

    Column {
        id: col
        spacing: 2

        Row {
            StyledText {
                text: Time.pad(Time.hours)
                font.pixelSize: 76
                font.weight: Font.ExtraBold
            }
            StyledText {
                text: ":"
                color: Theme.accent
                font.pixelSize: 76
                font.weight: Font.ExtraBold
                opacity: !root.live || root.opts.blink === false || Time.seconds % 2 === 0 ? 1 : 0.3

                Behavior on opacity {
                    enabled: root.live
                    NumberAnimation {
                        duration: Theme.animFast
                    }
                }
            }
            StyledText {
                text: Time.pad(Time.minutes)
                color: Theme.accent
                font.pixelSize: 76
                font.weight: Font.ExtraBold
            }
        }

        StyledText {
            visible: root.opts.date !== false
            text: I18n.locale.toString(Time.now, "dddd · d MMMM").toLocaleUpperCase(I18n.locale.name)
            color: Theme.subtext
            font.pixelSize: 12
            font.weight: Theme.fontWeightMedium
            font.letterSpacing: 2
        }

        Item {
            visible: weather.visible
            width: 1
            height: 12
        }

        Row {
            id: weather
            visible: Weather.current !== null && root.opts.weather !== false
            spacing: 10

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Weather.glyph
                color: Theme.accent
                font.family: Theme.iconFontFamily
                font.pixelSize: 24
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Weather.current ? Weather.current.temp + "°" : ""
                font.pixelSize: 20
                font.weight: Theme.fontWeightBold
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Weather.current ? Weather.current.desc : ""
                color: Theme.subtext
            }
        }
    }
}
