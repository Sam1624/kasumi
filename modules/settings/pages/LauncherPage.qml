import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.config
import qs.services
import qs.components
import ".."
import "../glyphs.js" as G

SettingsPage {
    id: page

    title: I18n.tr("prefs.page.launcher")
    subtitle: I18n.tr("prefs.launcher.subtitle")

    readonly property var links: Config.launcherLinks || []

    function update(i, field, value) {
        const list = links.map(l => Object.assign({}, l));
        list[i][field] = value;
        Config.set("launcherLinks", list);
    }

    function remove(i) {
        const list = links.slice();
        list.splice(i, 1);
        Config.set("launcherLinks", list);
    }

    function move(i, d) {
        const j = i + d;
        if (j < 0 || j >= links.length)
            return;
        const list = links.slice();
        const t = list[i];
        list[i] = list[j];
        list[j] = t;
        Config.set("launcherLinks", list);
    }

    function add() {
        Config.set("launcherLinks", links.concat([
            {
                name: I18n.tr("prefs.launcher.newLink"),
                url: "https://",
                icon: G.link
            }
        ]));
    }

    SettingsCard {
        icon: G.rocketLaunch
        title: I18n.tr("prefs.launcher.card.general")

        ConfigField {
            skey: "prefs.launcher.row.terminal"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.launcher.hint.terminal")
            icon: G.console
            key: "terminal"
            fieldWidth: 200
        }
        ConfigField {
            skey: "prefs.launcher.row.searchUrl"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.launcher.hint.searchUrl")
            icon: G.magnify
            key: "searchUrl"
            fieldWidth: 320
        }
        SettingRow {
            skey: "prefs.launcher.row.shortcuts"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.launcher.hint.shortcuts")
            icon: G.keyboard
        }
    }

    SettingsCard {
        icon: G.link
        title: I18n.tr("prefs.launcher.card.links")
        trailing: String(page.links.length)
        spacing: 6
        labelActions: [
            PillButton {
                icon: G.plus
                text: I18n.tr("prefs.launcher.addLink")
                onClicked: page.add()
            },
            PillButton {
                visible: Config.isSet("launcherLinks")
                icon: G.restore
                onClicked: Config.reset("launcherLinks")
            }
        ]

        SettingRow {
            skey: "prefs.launcher.row.links"
            title: I18n.tr(skey)
            description: I18n.tr("prefs.launcher.hint.links")
            icon: G.link
        }

        Repeater {
            model: page.links

            delegate: Rectangle {
                id: link
                required property var modelData
                required property int index

                Layout.fillWidth: true
                implicitHeight: 48
                radius: Theme.innerRadius
                color: Qt.alpha(Theme.text, 0.035)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    InputField {
                        implicitWidth: 44
                        text: link.modelData.icon || ""
                        input.font.family: Theme.iconFontFamily
                        input.font.pixelSize: 16
                        input.horizontalAlignment: TextInput.AlignHCenter
                        onCommitted: t => page.update(link.index, "icon", t.trim())
                    }
                    InputField {
                        Layout.preferredWidth: 180
                        text: link.modelData.name || ""
                        placeholder: I18n.tr("prefs.launcher.linkName")
                        onCommitted: t => page.update(link.index, "name", t.trim())
                    }
                    InputField {
                        Layout.fillWidth: true
                        text: link.modelData.url || ""
                        placeholder: "https://"
                        onCommitted: t => page.update(link.index, "url", t.trim())
                    }
                    IconButton {
                        size: 28
                        iconSize: 14
                        icon: G.arrowUp
                        idleColor: "transparent"
                        enabledBtn: link.index > 0
                        onClicked: page.move(link.index, -1)
                    }
                    IconButton {
                        size: 28
                        iconSize: 14
                        icon: G.arrowDown
                        idleColor: "transparent"
                        enabledBtn: link.index < page.links.length - 1
                        onClicked: page.move(link.index, 1)
                    }
                    IconButton {
                        size: 28
                        iconSize: 14
                        icon: G.trash
                        idleColor: "transparent"
                        hoverColor: Qt.alpha(Theme.error, 0.25)
                        onClicked: page.remove(link.index)
                    }
                }
            }
        }
    }
}
