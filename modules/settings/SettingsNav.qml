import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.state
import qs.services
import qs.components
import "glyphs.js" as G

// Left column of the settings window: search over every setting, then the
// pages grouped as kasumi / system / tools.
Item {
    id: nav

    property var groups: []        // [{ title, pages: [{ id, icon }] }]
    property var pageIcons: ({})
    property string current: ""
    property alias searchField: search
    signal pageSelected(string id)
    signal resultSelected(string page, string key)

    readonly property string query: search.input.text.trim().toLowerCase()
    property int resultIndex: 0

    // Every row title (prefs.<page>.row.<name>) and its hint, in the current
    // language and in English, so either finds it
    readonly property var index: {
        const out = [];
        const all = Object.assign({}, I18n.fallback, I18n.strings);
        for (const key in all) {
            const m = key.match(/^prefs\.(\w+)\.row\.(\w+)$/);
            if (!m || !(m[1] in nav.pageIcons))
                continue;
            const hint = "prefs." + m[1] + ".hint." + m[2];
            out.push({
                page: m[1],
                key: key,
                title: I18n.tr(key),
                hay: [I18n.tr(key), I18n.fallback[key] || "", I18n.strings[hint] || "", I18n.fallback[hint] || "", I18n.tr("prefs.page." + m[1])].join(" ").toLowerCase()
            });
        }
        return out;
    }
    readonly property var results: {
        if (query === "")
            return [];
        const words = query.split(/\s+/);
        const pages = Object.keys(pageIcons).filter(p => I18n.tr("prefs.page." + p).toLowerCase().indexOf(query) >= 0).map(p => ({
                    page: p,
                    key: "",
                    title: I18n.tr("prefs.page." + p),
                    score: 2000
                }));
        const rows = index.filter(e => words.every(w => e.hay.indexOf(w) >= 0)).map(e => Object.assign({
                score: e.title.toLowerCase().indexOf(query) === 0 ? 1000 : (e.title.toLowerCase().indexOf(query) >= 0 ? 500 : 0)
            }, e));
        rows.sort((a, b) => b.score - a.score || a.title.localeCompare(b.title));
        return pages.concat(rows).slice(0, 60);
    }
    onQueryChanged: resultIndex = 0

    function activate(r) {
        if (!r)
            return;
        if (r.key === "")
            nav.pageSelected(r.page);
        else
            nav.resultSelected(r.page, r.key);
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        anchors.rightMargin: 6
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 6
            Layout.topMargin: 6
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: 12
                color: Theme.tonal

                StyledText {
                    anchors.centerIn: parent
                    text: G.cog
                    color: Theme.accent
                    font.family: Theme.iconFontFamily
                    font.pixelSize: 19
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    text: I18n.tr("prefs.title")
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Theme.fontWeightBold
                }
                StyledText {
                    text: "kasumi"
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 3
                }
            }
        }

        InputField {
            id: search
            Layout.fillWidth: true
            icon: G.magnify
            placeholder: I18n.tr("prefs.search")
            liveUpdate: true
            onDownPressed: nav.resultIndex = Math.min(nav.results.length - 1, nav.resultIndex + 1)
            onUpPressed: nav.resultIndex = Math.max(0, nav.resultIndex - 1)
            onAccepted: nav.activate(nav.results[nav.resultIndex])
        }

        // Search results
        ListView {
            id: resultList
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: nav.query !== ""
            clip: true
            spacing: 2
            model: nav.results
            currentIndex: nav.resultIndex
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: res
                required property var modelData
                required property int index
                readonly property bool sel: index === nav.resultIndex

                width: resultList.width
                height: 46
                radius: Theme.innerRadius
                color: sel ? Theme.tonal : (resArea.containsMouse ? Qt.alpha(Theme.text, 0.05) : "transparent")

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    StyledText {
                        text: nav.pageIcons[res.modelData.page] || ""
                        color: res.sel ? Theme.accent : Theme.subtext
                        font.family: Theme.iconFontFamily
                        font.pixelSize: 16
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: res.modelData.title
                            color: res.sel ? Theme.accent : Theme.text
                            font.pixelSize: Theme.fontSizeSmall - 1
                            font.weight: Theme.fontWeightMedium
                            elide: Text.ElideRight
                        }
                        StyledText {
                            Layout.fillWidth: true
                            visible: res.modelData.key !== ""
                            text: I18n.tr("prefs.page." + res.modelData.page)
                            color: Theme.subtext
                            font.pixelSize: Theme.fontSizeSmall - 4
                            elide: Text.ElideRight
                        }
                    }
                }

                MouseArea {
                    id: resArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: nav.activate(res.modelData)
                }
            }

            StyledText {
                anchors.centerIn: parent
                visible: nav.results.length === 0
                text: I18n.tr("prefs.noResults")
                color: Theme.subtext
                font.pixelSize: Theme.fontSizeSmall - 2
            }
        }

        // Pages
        Flickable {
            id: pageFlick
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: nav.query === ""
            clip: true
            contentHeight: groupCol.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: groupCol
                width: pageFlick.width
                spacing: 2

                Repeater {
                    model: nav.groups

                    delegate: ColumnLayout {
                        id: group
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        spacing: 2

                        StyledText {
                            Layout.leftMargin: 12
                            Layout.topMargin: group.index > 0 ? 12 : 0
                            Layout.bottomMargin: 4
                            text: group.modelData.title
                            color: Theme.subtext
                            font.pixelSize: Theme.labelSize
                            font.weight: Theme.fontWeightBold
                            font.capitalization: Font.AllUppercase
                            font.letterSpacing: 1.2
                        }

                        Repeater {
                            model: group.modelData.pages

                            delegate: Rectangle {
                                id: item
                                required property var modelData
                                readonly property bool on: nav.current === modelData.id

                                Layout.fillWidth: true
                                implicitHeight: 38
                                radius: height / 2
                                color: on ? Theme.tonal : (itemArea.containsMouse ? Qt.alpha(Theme.text, 0.05) : "transparent")

                                Behavior on color {
                                    ColorAnimation {
                                        duration: Theme.animFast
                                    }
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 12
                                    spacing: 12

                                    StyledText {
                                        Layout.preferredWidth: 18
                                        text: item.modelData.icon
                                        color: item.on ? Theme.accent : (itemArea.containsMouse ? Theme.text : Theme.subtext)
                                        font.family: Theme.iconFontFamily
                                        font.pixelSize: 16
                                        horizontalAlignment: Text.AlignHCenter
                                    }

                                    StyledText {
                                        Layout.fillWidth: true
                                        text: I18n.tr("prefs.page." + item.modelData.id)
                                        color: item.on ? Theme.accent : Theme.text
                                        font.pixelSize: Theme.fontSizeSmall - 1
                                        font.weight: item.on ? Theme.fontWeightBold : Theme.fontWeightNormal
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    id: itemArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: nav.pageSelected(item.modelData.id)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
