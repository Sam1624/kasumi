import QtQuick
import QtQuick.Effects
import qs.theme
import qs.config
import qs.services
import qs.components

// Round user picture from Config.avatarPath, a glyph when there is none.
Item {
    id: av

    implicitWidth: 36
    implicitHeight: 36

    Rectangle {
        id: avMask
        anchors.fill: parent
        radius: width / 2
        visible: false
        layer.enabled: true
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Theme.tonal
        visible: avImg.status !== Image.Ready

        StyledText {
            anchors.centerIn: parent
            text: "\uDB80\uDC04"
            color: Theme.accent
            font.family: Theme.iconFontFamily
            font.pixelSize: Math.round(av.width * 0.5)
        }
    }

    Image {
        id: avImg
        anchors.fill: parent
        visible: false
        // Demo mode: a made-up picture instead of the user's
        source: Demo.active ? Demo.avatarUrl : (Config.avatarPath !== "" ? "file://" + Config.avatarPath.split("/").map(encodeURIComponent).join("/") : "")
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 120
        sourceSize.height: 120
        asynchronous: true
    }

    MultiEffect {
        anchors.fill: parent
        source: avImg
        visible: avImg.status === Image.Ready
        maskEnabled: true
        maskSource: avMask
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: width / 2
        color: "transparent"
        border.width: 1.5
        border.color: Qt.alpha(Theme.accent, 0.55)
    }
}
