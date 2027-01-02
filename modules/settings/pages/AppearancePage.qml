import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.appearance")
    subtitle: I18n.tr("prefs.appearance.subtitle")

    readonly property var paletteKeys: ["background", "foreground", "color0", "color1", "color2", "color3", "color4", "color5", "color6", "color7", "color8", "color9", "color10", "color11", "color12", "color13", "color14", "color15"]
    property string copied: ""

    function options(list) {
        return list.map(v => ({
                    value: v,
                    label: v
                }));
    }

    function pickRandom() {
        if (wallFiles.count === 0)
            return;
        let i = Math.floor(Math.random() * wallFiles.count);
        if (wallFiles.get(i, "filePath") === Wallpaper.path && wallFiles.count > 1)
            i = (i + 1) % wallFiles.count;
        Wallpaper.apply(wallFiles.get(i, "filePath"));
    }

    FolderListModel {
        id: wallFiles
        folder: "file://" + Config.wallpaperDir.split("/").map(encodeURIComponent).join("/")
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    Timer {
        id: copiedReset
        interval: 1400
        onTriggered: page.copied = ""
    }

    // Current wallpaper with the palette over it
    SettingsCard {
        icon: G.image
        title: I18n.tr("prefs.appearance.card.current")
        trailing: Wallpaper.path !== "" ? Wallpaper.path.split("/").pop() : ""

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 2
            spacing: 14

            ClippingRectangle {
                Layout.preferredWidth: 300
                Layout.preferredHeight: 169
                radius: Theme.innerRadius
                color: Qt.alpha(Theme.text, 0.05)

                Image {
                    anchors.fill: parent
                    source: Wallpaper.url
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 600
                    asynchronous: true
                    cache: false
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 10

                // 18 swatches: background, foreground and color0..15
                GridLayout {
                    Layout.fillWidth: true
                    columns: 9
                    rowSpacing: 6
                    columnSpacing: 6

                    Repeater {
                        model: page.paletteKeys

                        delegate: Rectangle {
                            id: sw
                            required property string modelData
                            readonly property color c: WallustColors[modelData]
                            readonly property string hex: String(c).toUpperCase()

                            Layout.fillWidth: true
                            Layout.preferredHeight: 34
                            radius: 10
                            color: c
                            border.width: 1
                            border.color: Theme.outline
                            scale: swArea.pressed ? 0.92 : (swArea.containsMouse ? 1.06 : 1)

                            Behavior on scale {
                                NumberAnimation {
                                    duration: Theme.animFast
                                    easing.type: Easing.OutBack
                                }
                            }

                            StyledText {
                                anchors.centerIn: parent
                                visible: page.copied === sw.hex || swArea.containsMouse
                                text: page.copied === sw.hex ? G.check : sw.modelData.replace("color", "").replace("background", "bg").replace("foreground", "fg")
                                color: sw.c.hslLightness > 0.55 ? "#000000" : "#ffffff"
                                font.family: Theme.iconFontFamily
                                font.pixelSize: 11
                                font.weight: Theme.fontWeightBold
                            }

                            MouseArea {
                                id: swArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.clipboardText = sw.hex;
                                    page.copied = sw.hex;
                                    copiedReset.restart();
                                }
                            }
                        }
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    text: I18n.tr("prefs.appearance.paletteHint")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 3
                    wrapMode: Text.Wrap
                }

                RowLayout {
                    spacing: 6

                    PillButton {
                        icon: G.dice5
                        text: I18n.tr("prefs.appearance.random")
                        enabledBtn: wallFiles.count > 0
                        onClicked: page.pickRandom()
                    }
                    PillButton {
                        icon: G.autoFix
                        text: Wallust.running ? I18n.tr("prefs.appearance.regenerating") : I18n.tr("prefs.appearance.regenerate")
                        enabledBtn: !Wallust.running && Wallpaper.path !== ""
                        onClicked: Wallust.regenerate()
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: Wallust.lastError !== ""
                    text: Wallust.lastError
                    color: Theme.error
                    font.pixelSize: Theme.fontSizeSmall - 3
                    wrapMode: Text.Wrap
                }
            }
        }
    }

    // Wallpaper gallery
    SettingsCard {
        icon: G.folderImage
        title: I18n.tr("prefs.appearance.card.gallery")
        trailing: I18n.tr("prefs.appearance.count", {
            n: wallFiles.count
        })

        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(3, Math.ceil(count / columns)) * cellHeight
            readonly property int columns: Math.max(2, Math.floor(width / 200))
            cellWidth: width / columns
            cellHeight: cellWidth * 9 / 16 + 8
            clip: true
            interactive: true
            boundsBehavior: Flickable.StopAtBounds
            model: wallFiles

            delegate: Item {
                id: thumb
                required property string filePath
                required property string fileName
                readonly property bool current: filePath === Wallpaper.path

                width: grid.cellWidth
                height: grid.cellHeight

                ClippingRectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.innerRadius
                    color: Qt.alpha(Theme.text, 0.05)
                    scale: thumbArea.pressed ? 0.96 : 1

                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }

                    Image {
                        anchors.fill: parent
                        source: "file://" + thumb.filePath.split("/").map(encodeURIComponent).join("/")
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 320
                        asynchronous: true
                        opacity: status === Image.Ready ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.animNormal
                            }
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        radius: Theme.innerRadius
                        border.width: thumb.current ? 3 : (thumbArea.containsMouse ? 2 : 0)
                        border.color: thumb.current ? Theme.accent : Qt.alpha(Theme.text, 0.5)
                    }

                    Rectangle {
                        visible: thumb.current
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 8
                        width: 24
                        height: 24
                        radius: 12
                        color: Theme.accent

                        StyledText {
                            anchors.centerIn: parent
                            text: G.check
                            color: Theme.base
                            font.family: Theme.iconFontFamily
                            font.pixelSize: 14
                        }
                    }
                }

                MouseArea {
                    id: thumbArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Wallpaper.apply(thumb.filePath)
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            visible: wallFiles.count === 0
            text: I18n.tr("prefs.appearance.noWallpapers", {
                dir: Config.contract(Config.wallpaperDir)
            })
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
        }

        ConfigField {
            skey: "prefs.appearance.row.folder"
            title: I18n.tr(skey)
            icon: G.folder
            key: "wallpaperDir"
            isPath: true
            fieldWidth: 300
        }
    }

    SettingsCard {
        icon: G.palette
        title: I18n.tr("prefs.appearance.card.wallust")
        trailing: Config.contract(Config.wallustConfig)

        SettingRow {
            skey: "prefs.appearance.row.backend"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.appearance.hint.backend")
            icon: G.image
            Dropdown {
                options: page.options(Wallust.backends)
                value: Wallust.get("backend", "fastresize")
                onPicked: v => Wallust.set("backend", v)
            }
        }
        SettingRow {
            skey: "prefs.appearance.row.colorSpace"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.appearance.hint.colorSpace")
            icon: G.contrastCircle
            Dropdown {
                options: page.options(Wallust.colorSpaces)
                value: Wallust.get("color_space", "lch")
                onPicked: v => Wallust.set("color_space", v)
            }
        }
        SettingRow {
            skey: "prefs.appearance.row.palette"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.appearance.hint.palette")
            icon: G.palette
            Dropdown {
                options: page.options(Wallust.palettes)
                value: Wallust.get("palette", "dark")
                onPicked: v => Wallust.set("palette", v)
            }
        }
        SettingRow {
            skey: "prefs.appearance.row.contrast"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.appearance.hint.contrast")
            icon: G.eye
            Toggle {
                checked: Wallust.get("check_contrast", false) === true
                onToggled: next => Wallust.set("check_contrast", next)
            }
        }
        SettingRow {
            skey: "prefs.appearance.row.saturation"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.appearance.hint.saturation")
            icon: G.water
            modified: Wallust.conf.saturation !== undefined
            onResetRequested: Wallust.set("saturation", undefined)
            ValueSlider {
                from: 0
                to: 100
                stepSize: 5
                value: Wallust.get("saturation", 0)
                format: v => v > 0 ? "+" + v + "%" : I18n.tr("common.off")
                onCommitted: v => Wallust.set("saturation", v > 0 ? Math.round(v) : undefined)
            }
        }
        SettingRow {
            skey: "prefs.appearance.row.threshold"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.appearance.hint.threshold")
            icon: G.tune
            modified: Wallust.conf.threshold !== undefined
            onResetRequested: Wallust.set("threshold", undefined)
            ValueSlider {
                from: 0
                to: 100
                stepSize: 1
                value: Wallust.get("threshold", 0)
                format: v => v > 0 ? String(v) : I18n.tr("prefs.appearance.auto")
                onCommitted: v => Wallust.set("threshold", v > 0 ? Math.round(v) : undefined)
            }
        }
        SettingRow {
            skey: "prefs.appearance.row.fallback"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.appearance.hint.fallback")
            icon: G.magicStaff
            Choice {
                options: page.options(Wallust.fallbacks)
                value: Wallust.get("fallback_generator", "interpolate")
                onPicked: v => Wallust.set("fallback_generator", v)
            }
        }
    }

}
