import QtQuick
import QtQuick.Effects
import qs.theme
import qs.services
import qs.components

// Large two-tone digits, by default straight on the wallpaper
Item {
    id: root

    property var opts: ({})
    readonly property bool showSeconds: opts.seconds === true

    implicitWidth: col.implicitWidth + 40
    implicitHeight: col.implicitHeight + 30

    Column {
        id: col
        anchors.centerIn: parent
        visible: false
        spacing: -10

        Row {
            anchors.horizontalCenter: parent.horizontalCenter

            Repeater {
                model: {
                    const parts = [
                        { text: Time.pad(Time.hours), accent: false, dim: 1 },
                        { text: ":", accent: true, dim: 0.6 },
                        { text: Time.pad(Time.minutes), accent: true, dim: 1 }
                    ];
                    if (root.showSeconds)
                        parts.push({ text: ":", accent: true, dim: 0.6 }, { text: Time.pad(Time.seconds), accent: false, dim: 0.85 });
                    return parts;
                }

                StyledText {
                    required property var modelData
                    text: modelData.text
                    color: modelData.accent ? Theme.accent : Theme.text
                    opacity: modelData.dim
                    font.pixelSize: 140
                    font.weight: Font.ExtraBold
                }
            }
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.opts.date !== false
            text: I18n.locale.toString(Time.now, "dddd, d MMMM").toLocaleUpperCase(I18n.locale.name)
            font.pixelSize: 17
            font.weight: Theme.fontWeightBold
            font.letterSpacing: 5
        }
    }

    MultiEffect {
        source: col
        anchors.fill: col
        shadowEnabled: true
        shadowColor: Qt.alpha(Theme.base, 0.75)
        shadowBlur: 0.9
        shadowVerticalOffset: 3
    }
}
