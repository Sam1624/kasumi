import QtQuick
import QtQuick.Effects
import qs.theme
import qs.config
import qs.services
import qs.components

// Greeting for the time of day with the name, the date and the weather
Item {
    id: root

    property var opts: ({})
    readonly property int hour: Time.hours
    readonly property string part: hour < 5 ? "night" : (hour < 12 ? "morning" : (hour < 18 ? "afternoon" : "evening"))
    readonly property string userName: {
        if (Config.displayName !== "")
            return Config.displayName;
        const u = HostInfo.userName;
        return u ? u.charAt(0).toUpperCase() + u.slice(1) : "";
    }
    readonly property bool showName: opts.name !== false && userName !== ""

    implicitWidth: col.implicitWidth + 40
    implicitHeight: col.implicitHeight + 30

    Column {
        id: col
        anchors.centerIn: parent
        visible: false
        spacing: 2

        StyledText {
            text: I18n.tr("dashboard.greeting." + root.part) + (root.showName ? "," : "")
            font.pixelSize: 46
            font.weight: Font.ExtraBold
        }
        StyledText {
            visible: root.showName
            text: root.userName
            color: Theme.accent
            font.pixelSize: 46
            font.weight: Font.ExtraBold
        }
        Item {
            visible: line.visible
            width: 1
            height: 8
        }
        StyledText {
            id: line
            visible: root.opts.date !== false
            text: I18n.locale.toString(Time.now, "dddd, d MMMM") + (Weather.current ? "  ·  " + Weather.current.temp + "°  " + Weather.current.desc : "")
            color: Theme.text
            opacity: 0.85
            font.pixelSize: 16
            font.weight: Theme.fontWeightMedium
        }
    }

    MultiEffect {
        source: col
        anchors.fill: col
        shadowEnabled: true
        shadowColor: Qt.alpha(Theme.base, 0.75)
        shadowBlur: 0.9
        shadowVerticalOffset: 3
    }
}
