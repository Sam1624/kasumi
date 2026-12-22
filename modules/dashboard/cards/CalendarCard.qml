import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."

DashCard {
    id: card

    readonly property var weekHeader: [1, 2, 3, 4, 5, 6, 0].map(d => I18n.dayName(d, true))
    readonly property string todayKey: Time.now.getFullYear() + "-" + Time.now.getMonth() + "-" + Time.now.getDate()

    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth()
    readonly property var cells: buildCells(viewYear, viewMonth)

    implicitHeight: calCol.implicitHeight + 28

    function buildCells(y, m) {
        const first = new Date(y, m, 1);
        const offset = (first.getDay() + 6) % 7;
        const res = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(y, m, 1 - offset + i);
            res.push({
                day: d.getDate(),
                key: d.getFullYear() + "-" + d.getMonth() + "-" + d.getDate(),
                inMonth: d.getMonth() === m
            });
        }
        return res;
    }

    function shiftMonth(delta) {
        const d = new Date(viewYear, viewMonth + delta, 1);
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
    }

    function goToday() {
        const d = new Date();
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => card.shiftMonth(event.angleDelta.y > 0 ? -1 : 1)
    }

    ColumnLayout {
        id: calCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.cardPad
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            visible: Config.showMonthTitle
            spacing: 0

            StyledText {
                Layout.leftMargin: 4
                text: I18n.monthName(card.viewMonth) + "  <font color=\"" + Theme.subtext + "\">" + card.viewYear + "</font>"
                textFormat: Text.StyledText
                color: Theme.text
                font.pixelSize: Theme.fontSizeLarge
                font.weight: Theme.fontWeightBold

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.goToday()
                }
            }

            Item {
                Layout.fillWidth: true
            }

            MiniBtn {
                icon: ""
                onClicked: card.shiftMonth(-1)
            }

            MiniBtn {
                icon: ""
                onClicked: card.shiftMonth(1)
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 0
            rowSpacing: 2
            uniformCellWidths: true

            Repeater {
                model: card.weekHeader

                delegate: StyledText {
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.bottomMargin: 4
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: index >= 5 ? Theme.accentAlt : Theme.subtext
                    font.pixelSize: Theme.labelSize
                    font.weight: Theme.fontWeightBold
                    font.capitalization: Font.AllUppercase
                }
            }

            Repeater {
                model: card.cells

                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property bool isToday: modelData.key === card.todayKey

                    Layout.fillWidth: true
                    Layout.preferredHeight: 28

                    Rectangle {
                        anchors.centerIn: parent
                        width: 28
                        height: 26
                        radius: 9
                        color: cell.isToday ? Theme.accent : (cellArea.containsMouse ? Qt.alpha(Theme.text, 0.08) : "transparent")

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animFast
                            }
                        }

                        StyledText {
                            anchors.centerIn: parent
                            text: cell.modelData.day
                            opacity: cell.modelData.inMonth ? 1.0 : 0.3
                            color: cell.isToday ? Theme.base : Theme.text
                            font.pixelSize: Theme.fontSizeSmall - 2
                            font.weight: cell.isToday ? Theme.fontWeightBold : Theme.fontWeightNormal
                        }

                        MouseArea {
                            id: cellArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (!cell.modelData.inMonth)
                                    card.shiftMonth(cell.index < 7 ? -1 : 1);
                            }
                        }
                    }
                }
            }
        }
    }
}
