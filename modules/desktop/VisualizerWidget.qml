import QtQuick
import qs.theme
import qs.services
import qs.components

// No card: the music spectrum as rounded bars; cava runs only while music plays
Item {
    id: root

    property var opts: ({})
    property bool live: true
    readonly property bool mirror: opts.mirror === true
    readonly property int gap: 5
    readonly property real barWidth: (implicitWidth - gap * (Cava.bars - 1)) / Cava.bars

    implicitWidth: 460
    implicitHeight: 130

    Watch {
        target: Cava
        when: Media.playing && root.live
    }

    Row {
        height: parent.height
        spacing: root.gap

        Repeater {
            model: Cava.bars

            Rectangle {
                required property int index
                readonly property real level: Media.playing ? (Cava.values[index] || 0) : 0

                anchors.bottom: root.mirror ? undefined : parent.bottom
                anchors.verticalCenter: root.mirror ? parent.verticalCenter : undefined
                width: root.barWidth
                height: Math.max(width, level * root.implicitHeight)
                radius: width / 2
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: root.opts.gradient === false ? Theme.accent : Theme.accentAlt
                    }
                    GradientStop {
                        position: 1
                        color: Theme.accent
                    }
                }
            }
        }
    }
}
