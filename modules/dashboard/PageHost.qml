import QtQuick
import qs.theme

// Dashboard page wrapper: slides to the current tab and fades inactive pages.
// The page is created lazily (Loader): at once if its tab is open,
// otherwise in the background preloadDelay ms after startup.
Item {
    id: host

    property int index: 0
    property int currentIndex: 0
    property real pageWidth: 0
    property bool animate: true
    property Component pageComponent
    property int preloadDelay: 2500

    readonly property Item page: loader.item
    readonly property bool current: currentIndex === index
    property bool _wanted: current
    onCurrentChanged: if (current)
        _wanted = true

    Timer {
        running: !host._wanted
        interval: host.preloadDelay
        onTriggered: host._wanted = true
    }

    width: pageWidth
    implicitHeight: page ? page.implicitHeight : 0
    height: implicitHeight
    x: (index - currentIndex) * (pageWidth + 24)
    opacity: current ? 1 : 0
    visible: opacity > 0.01 || current

    Behavior on x {
        enabled: host.animate
        NumberAnimation {
            duration: Theme.animPanel
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curveEmphasized
        }
    }
    Behavior on opacity {
        enabled: host.animate
        NumberAnimation {
            duration: Theme.animNormal
        }
    }

    Loader {
        id: loader
        width: parent.width
        active: host._wanted
        asynchronous: !host.current
        sourceComponent: host.pageComponent
    }
}
