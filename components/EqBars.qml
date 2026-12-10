import QtQuick
import qs.theme

Row {
    id: root

    property bool running: false
    property int count: 4
    property int barWidth: 3
    property int maxHeight: 14
    property color color: Theme.accent

    spacing: 2
    height: maxHeight

    Repeater {
        model: root.count

        delegate: Item {
            id: cell
            required property int index
            width: root.barWidth
            height: root.maxHeight

            Rectangle {
                id: bar
                width: root.barWidth
                height: root.barWidth
                radius: width / 2
                anchors.bottom: parent.bottom
                color: root.color

                SequentialAnimation {
                    running: root.running
                    loops: Animation.Infinite
                    onRunningChanged: if (!running)
                        bar.height = root.barWidth

                    NumberAnimation {
                        target: bar
                        property: "height"
                        to: root.maxHeight * (0.4 + ((cell.index * 7) % 9) / 15)
                        duration: 260 + cell.index * 70
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        target: bar
                        property: "height"
                        to: root.barWidth
                        duration: 300 + cell.index * 60
                        easing.type: Easing.InOutSine
                    }
                }
            }
        }
    }
}
