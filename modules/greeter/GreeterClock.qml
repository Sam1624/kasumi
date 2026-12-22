import QtQuick
import QtQuick.Effects
import qs.theme
import qs.services
import qs.components

// Clock and date. Styles: "bold", "thin" and "stack" (minutes under hours).
Item {
    id: root

    property string style: "bold"
    readonly property bool stack: style === "stack"
    readonly property bool thin: style === "thin"
    // Wallpaper colours can come out too dark for a sharp background; themes are
    // left as they are
    readonly property color accent: !GreeterThemes.current.colors && Theme.accent.hsvValue < 0.8 ? Qt.lighter(Theme.accent, 1.35) : Theme.accent
    readonly property int size: stack ? 190 : 150
    readonly property int weight: thin ? Font.Thin : Font.Black

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    component Digits: StyledText {
        font.pixelSize: root.size
        font.weight: root.weight
        // The font leaves a lot of air above and below the digits
        height: root.stack ? root.size * 0.9 : implicitHeight
        verticalAlignment: Text.AlignVCenter
    }

    Column {
        id: column
        anchors.centerIn: parent
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.75
            shadowBlur: 1
            blurMax: 40
            shadowVerticalOffset: 2
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: I18n.date(Time.now, "dddd, d MMMM")
            font.pixelSize: 20
            font.weight: Theme.fontWeightMedium
            font.letterSpacing: 1
        }

        Row {
            visible: !root.stack
            anchors.horizontalCenter: parent.horizontalCenter

            Digits {
                text: Time.format("HH")
            }
            Digits {
                text: ":"
                color: root.accent
                opacity: Time.seconds % 2 === 0 ? 1 : 0.35

                Behavior on opacity {
                    NumberAnimation {
                        duration: 400
                    }
                }
            }
            Digits {
                text: Time.format("mm")
                color: root.accent
            }
        }

        Digits {
            visible: root.stack
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("HH")
        }
        Digits {
            visible: root.stack
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("mm")
            color: root.accent
        }
    }
}
