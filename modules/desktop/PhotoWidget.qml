import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.config
import qs.services
import qs.components

// Pictures from a folder, one at a time; a click shows the next one
Item {
    id: root

    property var opts: ({})
    property bool live: true
    readonly property int pad: 0
    // Demo mode: the made-up album cover instead of the user's photos
    readonly property string folder: Demo.active ? Quickshell.shellDir + "/assets/demo" : Config.expand(opts.folder || "~/Pictures")
    property int current: -1
    property bool front: true

    implicitWidth: 300
    implicitHeight: 220

    function next() {
        if (files.count === 0) {
            current = -1;
            return;
        }
        let i = Math.floor(Math.random() * files.count);
        if (files.count > 1 && i === current)
            i = (i + 1) % files.count;
        current = i;
        const url = files.get(i, "fileUrl");
        if (front)
            back.source = url;
        else
            face.source = url;
        front = !front;
    }

    FolderListModel {
        id: files
        folder: "file://" + root.folder.split("/").map(encodeURIComponent).join("/")
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.JPG", "*.JPEG", "*.PNG", "*.WEBP", "*.svg"]
        showDirs: false
        onStatusChanged: if (status === FolderListModel.Ready)
            root.next()
    }

    Timer {
        interval: Math.max(1, root.opts.interval || 5) * 60000
        running: root.live && files.count > 1
        repeat: true
        onTriggered: root.next()
    }

    ClippingRectangle {
        anchors.fill: parent
        radius: Theme.cardRadius
        color: "transparent"

        Image {
            id: face
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 640
            sourceSize.height: 480
            asynchronous: true
            opacity: root.front && status === Image.Ready ? 1 : 0
            z: root.front ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animSlow
                }
            }
        }
        Image {
            id: back
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 640
            sourceSize.height: 480
            asynchronous: true
            opacity: !root.front && status === Image.Ready ? 1 : 0
            z: root.front ? 0 : 1

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animSlow
                }
            }
        }
    }

    StyledText {
        anchors.centerIn: parent
        width: parent.width - 40
        visible: files.status === FolderListModel.Ready && files.count === 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: I18n.tr("desktop.photo.empty", {
            folder: Config.contract(root.folder)
        })
        color: Theme.subtext
    }

    TapHandler {
        onTapped: root.next()
    }
}
