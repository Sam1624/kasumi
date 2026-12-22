import QtQuick
import QtQuick.Effects
import qs.theme

// Scene of the theme, with the image, GIF or video fading in on top once it is
// ready. If the file is missing or cannot be played, the scene stays.
Item {
    id: root

    readonly property string url: GreeterConfig.fileUrl(GreeterConfig.backgroundPath)
    readonly property bool ready: {
        switch (GreeterConfig.kind) {
        case "video":
            return video.item !== null && video.item.ready;
        case "animated":
            return animated.status === Image.Ready;
        case "image":
            return still.status === Image.Ready;
        }
        return false;
    }

    // Not drawn while it is covered
    Loader {
        id: scene
        anchors.fill: parent
        active: media.opacity < 1
        sourceComponent: GreeterScene {
            scene: GreeterThemes.scene
        }
    }

    Item {
        id: media
        anchors.fill: parent
        opacity: root.ready ? 1 : 0
        layer.enabled: GreeterConfig.blur > 0
        layer.effect: MultiEffect {
            blurEnabled: true
            blurMax: 64
            blur: GreeterConfig.blur
            autoPaddingEnabled: false
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 700
                easing.type: Easing.OutCubic
            }
        }

        Image {
            id: still
            anchors.fill: parent
            source: GreeterConfig.kind === "image" ? root.url : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        AnimatedImage {
            id: animated
            anchors.fill: parent
            source: GreeterConfig.kind === "animated" ? root.url : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
        }

        Loader {
            id: video
            anchors.fill: parent
            active: GreeterConfig.kind === "video"
            source: "VideoBackground.qml"
            // Bindings, not plain values: the config may arrive after the player
            onLoaded: {
                item.speed = Qt.binding(() => GreeterConfig.videoSpeed);
                item.source = Qt.binding(() => root.url);
            }
        }
    }

    // Keeps the clock and the form readable on any background
    Rectangle {
        anchors.fill: parent
        opacity: media.opacity
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.alpha(Theme.base, GreeterConfig.dim)
            }
            GradientStop {
                position: 0.5
                color: Qt.alpha(Theme.base, GreeterConfig.dim * 0.8)
            }
            GradientStop {
                position: 1
                color: Qt.alpha(Theme.base, Math.min(1, GreeterConfig.dim * 1.9))
            }
        }
    }
}
