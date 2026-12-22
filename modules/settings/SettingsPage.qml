import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

// One page of the settings window: a large title, an optional note, then
// cards. Scrolls on its own; rows ask it to scroll to them after a search.
Flickable {
    id: page

    property string title: ""
    property string subtitle: ""
    property bool active: false
    default property alias content: body.data
    // Controls on the right of the title (buttons, a search field)
    property alias actions: actionsRow.data

    objectName: "settingsFlick"
    contentWidth: width
    contentHeight: col.implicitHeight + 56
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick

    function scrollToItem(item) {
        const p = item.mapToItem(page.contentItem, 0, 0);
        const target = Math.max(0, Math.min(contentHeight - height, p.y - height * 0.3));
        scrollAnim.to = target;
        scrollAnim.restart();
    }

    NumberAnimation {
        id: scrollAnim
        target: page
        property: "contentY"
        duration: Theme.animPanel
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.curveEmphasized
    }

    ColumnLayout {
        id: col
        x: 28
        y: 22
        width: page.width - 56
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: page.subtitle !== "" ? -6 : 2
            spacing: 8

            StyledText {
                Layout.fillWidth: true
                text: page.title
                font.pixelSize: 26
                font.weight: Theme.fontWeightBold
                elide: Text.ElideRight
            }

            RowLayout {
                id: actionsRow
                spacing: 6
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.bottomMargin: 4
            visible: page.subtitle !== ""
            text: page.subtitle
            color: Theme.subtext
            font.pixelSize: Theme.fontSizeSmall - 2
            wrapMode: Text.Wrap
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: 12
        }
    }

    // Thin scroll position marker
    Rectangle {
        visible: page.contentHeight > page.height + 4
        x: page.width - 6
        y: page.contentY + (page.height - height) * (page.contentY / Math.max(1, page.contentHeight - page.height))
        width: 3
        height: Math.max(36, page.height * page.height / page.contentHeight)
        radius: 1.5
        color: Theme.text
        opacity: page.moving || scrollHover.hovered ? 0.3 : 0.1

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animNormal
            }
        }
    }

    HoverHandler {
        id: scrollHover
    }
}
