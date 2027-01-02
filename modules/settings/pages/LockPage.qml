import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell.Widgets
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.lock")
    subtitle: I18n.tr("prefs.lock.subtitle")

    SettingsCard {
        icon: G.lock
        title: I18n.tr("prefs.lock.card.lock")

        ConfigToggle {
            skey: "prefs.lock.row.builtin"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.builtin")
            icon: G.lock
            key: "useBuiltinLock"
        }
        SettingRow {
            skey: "prefs.lock.row.command"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.command")
            icon: G.console
            enabled: !Config.useBuiltinLock
            modified: Config.isSet("lockCommand")
            onResetRequested: Config.reset("lockCommand")

            InputField {
                implicitWidth: 240
                text: (Config.lockCommand || []).join(" ")
                onCommitted: t => Config.set("lockCommand", t.trim().split(/\s+/).filter(s => s !== ""))
            }
        }
        ConfigField {
            skey: "prefs.lock.row.pam"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.pam")
            icon: G.shieldCheck
            enabled: Config.useBuiltinLock
            key: "lockPamConfig"
            fieldWidth: 160
        }
        ImagePathRow {
            skey: "prefs.lock.row.wallpaper"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.lock.hint.wallpaper")
            icon: G.image
            key: "lockWallpaper"
            folder: Config.wallpaperDir
        }
        SettingRow {
            skey: "prefs.lock.row.lockNow"
            title: I18n.tr(skey)
            icon: G.lock

            PillButton {
                icon: G.lock
                text: I18n.tr("prefs.lock.lockNow")
                onClicked: Session.run("lock")
            }
        }
    }

    // Backgrounds of the login screen: the folder belongs to the user, so
    // nothing here needs sudo
    SettingsCard {
        icon: G.imageMultiple
        title: I18n.tr("prefs.lock.card.greeter")
        trailing: LoginScreen.installed ? I18n.tr("prefs.lock.greeter.count", {
            n: greeterFiles.count
        }) : ""

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            text: LoginScreen.installed ? I18n.tr("prefs.lock.greeter.hint") : I18n.tr("prefs.lock.greeter.notInstalled")
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
            wrapMode: Text.Wrap
        }

        GridView {
            id: greeterGrid
            visible: LoginScreen.installed
            Layout.fillWidth: true
            Layout.topMargin: 4
            Layout.preferredHeight: Math.min(3, Math.ceil((greeterFiles.count + 1) / columns)) * cellHeight
            readonly property int columns: Math.max(2, Math.floor(width / 200))
            cellWidth: width / columns
            cellHeight: cellWidth * 9 / 16 + 8
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            // The scene of the theme first, then the files
            model: greeterFiles.count + 1

            delegate: Item {
                id: tile
                required property int index
                readonly property string name: index === 0 ? "" : String(greeterFiles.get(index - 1, "fileName") || "")
                readonly property bool current: name === LoginScreen.background
                readonly property bool video: name !== "" && LoginScreen.isVideo(name)

                width: greeterGrid.cellWidth
                height: greeterGrid.cellHeight

                ClippingRectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.innerRadius
                    color: Qt.alpha(Theme.text, 0.05)
                    scale: tileArea.pressed ? 0.96 : 1

                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.animFast
                        }
                    }

                    // The scene: the colours of the theme
                    Rectangle {
                        anchors.fill: parent
                        visible: tile.name === ""
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop {
                                position: 0
                                color: Qt.alpha(Theme.accent, 0.35)
                            }
                            GradientStop {
                                position: 1
                                color: Qt.alpha(Theme.accentAlt, 0.25)
                            }
                        }

                        StyledText {
                            anchors.centerIn: parent
                            text: I18n.tr("prefs.lock.greeter.scene")
                            color: Theme.text
                            font.pixelSize: Theme.fontSizeSmall - 1
                        }
                    }

                    Image {
                        anchors.fill: parent
                        visible: tile.name !== ""
                        // A video waits for the first run of thumbs.sh, which makes missing frames
                        source: tile.name === "" || (tile.video && LoginScreen.thumbsGeneration === 0) ? "" : LoginScreen.thumbUrl(tile.name) + (tile.video ? "?" + LoginScreen.thumbsGeneration : "")
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 320
                        asynchronous: true
                        cache: false
                        opacity: status === Image.Ready ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.animNormal
                            }
                        }
                    }

                    // Video: a badge, and its name until the thumbnail is made
                    Rectangle {
                        visible: tile.video
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.margins: 8
                        width: 24
                        height: 24
                        radius: 12
                        color: Qt.alpha(Theme.base, 0.7)

                        StyledText {
                            anchors.centerIn: parent
                            text: G.play
                            color: Theme.text
                            font.family: Theme.iconFontFamily
                            font.pixelSize: 14
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        radius: Theme.innerRadius
                        border.width: tile.current ? 3 : (tileArea.containsMouse ? 2 : 0)
                        border.color: tile.current ? Theme.accent : Qt.alpha(Theme.text, 0.5)
                    }

                    Rectangle {
                        visible: tile.current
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
                    id: tileArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: LoginScreen.setBackground(tile.name)
                }

                // Remove, on hover; above the tile's own area
                Rectangle {
                    visible: tile.name !== "" && (tileArea.containsMouse || removeArea.containsMouse)
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.margins: 12
                    width: 24
                    height: 24
                    radius: 12
                    color: removeArea.containsMouse ? Theme.error : Qt.alpha(Theme.base, 0.85)
                    // A rim keeps it visible on dark pictures
                    border.width: 1
                    border.color: Qt.alpha(Theme.text, removeArea.containsMouse ? 0 : 0.45)

                    StyledText {
                        anchors.centerIn: parent
                        text: G.close
                        color: removeArea.containsMouse ? Theme.base : Theme.text
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 14
                    }

                    MouseArea {
                        id: removeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: LoginScreen.removeBackground(tile.name)
                    }
                }
            }
        }

        RowLayout {
            visible: LoginScreen.installed
            Layout.fillWidth: true
            Layout.topMargin: 4
            spacing: 6

            PillButton {
                icon: G.plus
                text: I18n.tr("prefs.lock.greeter.add")
                enabledBtn: !LoginScreen.busy
                onClicked: greeterDialog.open()
            }
            PillButton {
                icon: G.image
                text: I18n.tr("prefs.lock.greeter.current")
                enabledBtn: !LoginScreen.busy && Wallpaper.path !== ""
                onClicked: LoginScreen.addBackgrounds([Wallpaper.path])
            }
            Item {
                Layout.fillWidth: true
            }
            PillButton {
                icon: G.eye
                text: I18n.tr("prefs.lock.greeter.preview")
                onClicked: LoginScreen.preview()
            }
        }

        StyledText {
            Layout.fillWidth: true
            visible: LoginScreen.lastError !== ""
            text: LoginScreen.lastError
            color: Theme.error
            font.pixelSize: Theme.fontSizeSmall - 3
            wrapMode: Text.Wrap
        }

        FolderListModel {
            id: greeterFiles
            folder: LoginScreen.installed ? LoginScreen.fileUrl(LoginScreen.backgroundsDir) : ""
            nameFilters: LoginScreen.imageExt.concat(LoginScreen.videoExt).map(e => "*." + e)
            caseSensitive: false
            showDirs: false
            sortField: FolderListModel.Name
            onCountChanged: LoginScreen.makeThumbs()
        }

        FileDialog {
            id: greeterDialog
            title: I18n.tr("prefs.lock.card.greeter")
            fileMode: FileDialog.OpenFiles
            currentFolder: LoginScreen.fileUrl(Config.wallpaperDir)
            nameFilters: [I18n.tr("prefs.lock.greeter.files") + " (" + LoginScreen.imageExt.concat(LoginScreen.videoExt).map(e => "*." + e).join(" ") + ")"]
            onAccepted: LoginScreen.addBackgrounds(selectedFiles.map(f => decodeURIComponent(String(f).replace(/^file:\/\//, ""))))
        }
    }
}
