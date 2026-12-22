import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."

// Greeting, a large clock and the day's progress, lit by an accent glow.
DashCard {
    id: card

    readonly property real dayProgress: (Time.hours * 3600 + Time.minutes * 60 + Time.seconds) / 86400
    readonly property int hour: Time.hours
    readonly property string greeting: I18n.tr("dashboard.greeting." + (hour < 5 ? "night" : (hour < 12 ? "morning" : (hour < 18 ? "afternoon" : "evening"))))
    readonly property string userName: {
        if (Config.displayName !== "")
            return Config.displayName;
        const u = HostInfo.userName;
        return u ? u.charAt(0).toUpperCase() + u.slice(1) : "";
    }

    implicitHeight: col.implicitHeight + 36
    clip: true

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: card.width * 0.08
                centerY: card.height * 0.05
                centerRadius: card.width * 0.85
                focalX: centerX
                focalY: centerY
                GradientStop {
                    position: 0
                    color: Qt.alpha(Theme.accent, 0.2)
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
            PathRectangle {
                width: card.width
                height: card.height
                radius: card.radius
            }
        }
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 18
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            spacing: 11

            Avatar {
                implicitWidth: 32
                implicitHeight: 32
                Layout.leftMargin: 3
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: card.greeting + (card.userName !== "" ? ", " + card.userName : "")
                    font.pixelSize: Theme.fontSizeNormal
                    font.weight: Theme.fontWeightBold
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: I18n.tr("overview.uptime", {
                        t: HostInfo.uptimeText
                    })
                    color: Theme.subtext
                    font.pixelSize: Theme.labelSize
                    elide: Text.ElideRight
                }
            }
        }

        Row {
            Layout.topMargin: 6
            spacing: 0

            StyledText {
                text: Time.format(Config.clock24h ? "HH" : "hh")
                color: Theme.accent
                font.pixelSize: 74
                font.weight: Font.Black
            }

            StyledText {
                text: ":"
                color: Theme.subtext
                font.pixelSize: 74
                font.weight: Font.Black
                opacity: Time.seconds % 2 === 0 ? 1 : 0.25

                Behavior on opacity {
                    NumberAnimation {
                        duration: 400
                    }
                }
            }

            StyledText {
                text: Time.format("mm")
                font.pixelSize: 74
                font.weight: Font.Black
            }
        }

        StyledText {
            Layout.topMargin: -4
            text: I18n.date(Time.now, "dddd, d MMMM")
            color: Theme.text
            font.pixelSize: Theme.fontSizeNormal
            font.weight: Theme.fontWeightMedium
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 14
            spacing: 10

            Item {
                Layout.fillWidth: true
                implicitHeight: 4

                Rectangle {
                    anchors.fill: parent
                    radius: 2
                    color: Qt.alpha(Theme.text, 0.08)
                }

                Rectangle {
                    height: parent.height
                    radius: 2
                    width: Math.max(height, parent.width * card.dayProgress)
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop {
                            position: 0
                            color: Qt.alpha(Theme.accent, 0.35)
                        }
                        GradientStop {
                            position: 1
                            color: Theme.accent
                        }
                    }
                }

                // Now marker
                Rectangle {
                    x: Math.max(0, parent.width * card.dayProgress - width / 2)
                    anchors.verticalCenter: parent.verticalCenter
                    width: 10
                    height: 10
                    radius: 5
                    color: Theme.accent
                    border.width: 2
                    border.color: Theme.base
                }
            }

            StyledText {
                text: I18n.tr("overview.dayProgress", {
                    n: Math.round(card.dayProgress * 100)
                })
                color: Theme.subtext
                font.pixelSize: Theme.labelSize
            }
        }
    }
}
