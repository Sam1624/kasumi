import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs.theme
import qs.services

// The glass behind a panel card that slides out of the screen frame. Put it
// first inside the card, with the card's corner radii; the card's own colour
// goes transparent while it shows. The panel's ears fill from `frost`.
//
// Frosted (the default): the same frosted wallpaper as the frame's, so they
// match where they meet.
// Live blur: the card is tinted over the windows Hyprland blurs behind it,
// and the frame's frost fades in towards the sides that meet the frame, so
// the panel carries on from the bar instead of changing shade at a seam.
ClippingRectangle {
    id: root

    required property size screenSize
    // Where the card is on the screen right now
    required property rect area
    // Sides of the card that meet the bar or the screen frame
    property var edges: ["top"]
    readonly property alias frost: frost
    readonly property bool live: !Glass.frosted
    // How far the frame's frost reaches into the card with live blur
    property int fade: 96

    anchors.fill: parent
    color: live ? Theme.panel : "transparent"
    visible: Glass.enabled

    WallFrost {
        id: frost
        anchors.fill: parent
        screenSize: root.screenSize
        area: root.area

        layer.enabled: root.live
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: fadeMask
            // A soft edge: full frost for the first quarter, then a fade
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
    }

    // Opaque at the sides in `edges`, clear `fade` px in
    Item {
        id: fadeMask
        anchors.fill: parent
        visible: false
        layer.enabled: root.live

        Repeater {
            model: root.live ? root.edges : []

            Rectangle {
                required property string modelData
                readonly property bool across: modelData === "left" || modelData === "right"
                readonly property bool far: modelData === "right" || modelData === "bottom"

                x: modelData === "right" ? parent.width - width : 0
                y: modelData === "bottom" ? parent.height - height : 0
                width: across ? root.fade : parent.width
                height: across ? parent.height : root.fade
                gradient: Gradient {
                    orientation: across ? Gradient.Horizontal : Gradient.Vertical
                    GradientStop {
                        position: 0
                        color: Qt.rgba(0, 0, 0, far ? 0 : 1)
                    }
                    GradientStop {
                        position: 1
                        color: Qt.rgba(0, 0, 0, far ? 1 : 0)
                    }
                }
            }
        }
    }
}
