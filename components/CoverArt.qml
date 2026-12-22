import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs.theme

// Track cover: the player's image, falling back to a default cover and then
// to a placeholder. `image` and `ready` can feed a blurred background (BlurredArt).
Item {
    id: root

    property string url: ""
    property string fallbackUrl: ""
    property real radius: 18
    property bool shadow: false
    property int iconSize: Math.round(width * 0.35)
    property int textureSize: 512

    readonly property bool useFallback: url === "" || primary.status === Image.Error || primary.status === Image.Null
    readonly property Item image: useFallback ? fallback : primary
    readonly property bool ready: image.status === Image.Ready

    Image {
        id: primary
        anchors.fill: parent
        visible: false
        source: root.url
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: root.textureSize
        sourceSize.height: root.textureSize
        asynchronous: true
        cache: true
    }

    Image {
        id: fallback
        anchors.fill: parent
        visible: false
        source: root.fallbackUrl
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: root.textureSize
        sourceSize.height: root.textureSize
        asynchronous: true
        cache: true
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        opacity: root.ready ? 0 : 1
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop {
                position: 0
                color: Qt.alpha(Theme.accent, 0.22)
            }
            GradientStop {
                position: 1
                color: Qt.alpha(Theme.accentAlt, 0.12)
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animSlow
            }
        }

        StyledText {
            anchors.centerIn: parent
            text: "󰎈"
            color: Theme.accent
            font.family: Theme.iconFontFamily
            font.pixelSize: root.iconSize
        }
    }

    // Clipped with ClippingRectangle: a MultiEffect mask leaves the corners square
    RectangularShadow {
        anchors.fill: art
        visible: root.shadow
        radius: root.radius
        blur: 18
        offset.y: 6
        color: Qt.alpha("black", 0.5)
        opacity: art.opacity
        scale: art.scale
    }

    ClippingRectangle {
        id: art
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        opacity: root.ready ? 1 : 0

        Image {
            anchors.fill: parent
            source: root.useFallback ? root.fallbackUrl : root.url
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: root.textureSize
            sourceSize.height: root.textureSize
            asynchronous: true
            cache: true
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animSlow
                easing.type: Easing.OutCubic
            }
        }
    }

    onImageChanged: pop.restart()
    Connections {
        target: root.image
        function onSourceChanged() {
            pop.restart();
        }
    }
    SequentialAnimation {
        id: pop
        NumberAnimation {
            target: art
            property: "scale"
            to: 0.94
            duration: 90
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: art
            property: "scale"
            to: 1
            duration: Theme.animSlow
            easing.type: Easing.OutBack
        }
    }
}
