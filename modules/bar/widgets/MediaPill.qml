import QtQuick
import qs.theme
import qs.config
import qs.state
import qs.services
import qs.components

Item {
    id: root

    property bool shown: false
    readonly property int maxTitleWidth: 120

    implicitHeight: Theme.barHeight
    implicitWidth: shown ? pill.implicitWidth : 0
    visible: implicitWidth > 0.5
    clip: true

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Theme.animSlow
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curveEmphasized
        }
    }

    // Show at once, hide with a delay so the pill does not blink between tracks
    Timer {
        id: hideDelay
        interval: 6000
        onTriggered: root.shown = false
    }
    Connections {
        target: Media
        function onPlayingChanged() {
            if (Media.playing) {
                hideDelay.stop();
                root.shown = true;
            } else {
                hideDelay.restart();
            }
        }
    }
    Component.onCompleted: shown = Media.playing

    Watch {
        target: Cava
        when: root.shown && Media.playing && Config.barSpectrum
    }

    BarPill {
        id: pill
        interactive: true
        spacing: 8
        tooltip: Media.displayTitle + (Media.cleanArtist !== "" ? "\n" + Media.cleanArtist : "") + "\n\n" + I18n.tr("bar.mediaHint")
        onClicked: button => {
            if (button === Qt.MiddleButton)
                Media.next();
            else if (button === Qt.RightButton)
                PopupState.openDashboard(1);
            else
                Media.togglePlaying();
        }
        onWheel: delta => Media.changeVolume(delta > 0 ? 0.05 : -0.05)

        Row {
            id: spectrum
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            height: 14

            readonly property int count: 6

            Repeater {
                model: spectrum.count

                delegate: Item {
                    required property int index
                    width: 3
                    height: spectrum.height

                    readonly property real v: {
                        const vals = Cava.values;
                        if (!Media.playing || !Config.barSpectrum || vals.length === 0)
                            return 0;
                        const per = Math.floor(vals.length / spectrum.count);
                        let s = 0;
                        for (let i = index * per; i < (index + 1) * per; i++)
                            s += vals[i];
                        return Math.min(1, s / per * 1.4);
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: 3
                        height: Math.max(3, parent.height * parent.v)
                        radius: 1.5
                        color: Media.playing ? Theme.accent : Theme.subtext

                        Behavior on height {
                            NumberAnimation {
                                duration: 80
                            }
                        }
                    }
                }
            }
        }

        Marquee {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitTitle.implicitWidth, root.maxTitleWidth)
            text: Media.displayTitle
            weight: Theme.fontWeightBold
            color: Media.playing ? Theme.text : Theme.subtext
            run: Media.playing

            Text {
                id: implicitTitle
                visible: false
                text: Media.displayTitle
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeNormal
                font.weight: Theme.fontWeightBold
            }
        }
    }
}
