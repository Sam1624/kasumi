import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.sound")

    readonly property var all: Pipewire.nodes.values
    readonly property var sinks: all.filter(n => n.audio && !n.isStream && n.isSink)
    readonly property var sources: all.filter(n => n.audio && !n.isStream && !n.isSink && !(n.properties && String(n.properties["media.class"] || "").indexOf("Video") >= 0))
    readonly property var playback: all.filter(n => n.isStream && n.audio && n.properties && n.properties["media.class"] === "Stream/Output/Audio")
    readonly property var recording: all.filter(n => n.isStream && n.audio && n.properties && n.properties["media.class"] === "Stream/Input/Audio" && n.properties["application.process.binary"] !== "cava")

    PwObjectTracker {
        objects: page.all
    }

    actions: [
        PillButton {
            icon: G.tune
            text: I18n.tr("prefs.sound.mixer")
            onClicked: Quickshell.execDetached(["pavucontrol"])
        }
    ]

    SettingsCard {
        icon: G.speaker
        title: I18n.tr("prefs.sound.card.output")
        trailing: String(page.sinks.length)
        spacing: 3

        SettingRow {
            skey: "prefs.sound.row.output"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.sound.hint.output")
            icon: Audio.icon
        }

        Repeater {
            model: page.sinks
            delegate: AudioNodeRow {
                glyph: G.speaker
                isDefault: Pipewire.defaultAudioSink === modelData
                onMakeDefault: Pipewire.preferredDefaultAudioSink = modelData
            }
        }
    }

    SettingsCard {
        icon: G.microphone
        title: I18n.tr("prefs.sound.card.input")
        trailing: String(page.sources.length)
        spacing: 3

        SettingRow {
            skey: "prefs.sound.row.input"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.sound.hint.input")
            icon: G.microphone
        }

        Repeater {
            model: page.sources
            delegate: AudioNodeRow {
                glyph: G.microphone
                isDefault: Pipewire.defaultAudioSource === modelData
                onMakeDefault: Pipewire.preferredDefaultAudioSource = modelData
            }
        }

        StyledText {
            Layout.leftMargin: 8
            visible: page.sources.length === 0
            text: I18n.tr("prefs.sound.noInputs")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
        }
    }

    SettingsCard {
        icon: G.application
        title: I18n.tr("prefs.sound.card.apps")
        trailing: String(page.playback.length + page.recording.length)
        spacing: 3

        SettingRow {
            skey: "prefs.sound.row.apps"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.sound.hint.apps")
            icon: G.application
        }

        Repeater {
            model: page.playback
            delegate: AudioNodeRow {
                selectable: false
                glyph: G.volumeHigh
            }
        }
        Repeater {
            model: page.recording
            delegate: AudioNodeRow {
                selectable: false
                glyph: G.microphone
            }
        }

        StyledText {
            Layout.leftMargin: 8
            visible: page.playback.length + page.recording.length === 0
            text: I18n.tr("media.noStreams")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
        }
    }
}
