import QtQuick
import qs.theme
import qs.services
import qs.components

BarPill {
    interactive: true
    tooltip: (KeyboardLayout.fullName || KeyboardLayout.layout) + "\n" + I18n.tr("bar.layoutHint")
    onClicked: KeyboardLayout.next()

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: KeyboardLayout.layout
        color: Theme.barAccent
        font.pixelSize: Theme.fontSizeNormal + 3
        font.weight: Theme.fontWeightBold
    }
}
