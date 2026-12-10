import QtQuick
import qs.theme
import qs.state
import qs.services
import qs.components

BarPill {
    interactive: true
    onClicked: PopupState.openDashboard(2)
    tooltip: {
        const c = SystemStats.cpuCores;
        const rows = [];
        for (let i = 0; i < c.length; i += 2) {
            let r = I18n.tr("bar.core") + " " + (i < 10 ? " " : "") + i + "  " + c[i].toFixed(2);
            if (i + 1 < c.length)
                r += "     " + I18n.tr("bar.core") + " " + (i + 1 < 10 ? " " : "") + (i + 1) + "  " + c[i + 1].toFixed(2);
            rows.push(r);
        }
        return I18n.tr("bar.cpuHeader", {
            pct: Math.round(SystemStats.cpuUsage * 100),
            temp: SystemStats.cpuTemp
        }) + "\n" + rows.join("\n") + "\n\n" + I18n.tr("bar.clickSystemTab");
    }
    level: SystemStats.cpuUsage
    levelColor: SystemStats.cpuUsage > 0.85 ? Theme.error : Theme.accent
    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰻠"
        color: Theme.accent
        font.pixelSize: Theme.fontSizeNormal + 10
        font.bold: true
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: SystemStats.cpuFreq.toFixed(2) + "GHz | " + Math.round(SystemStats.cpuUsage * 100) + "%"
        font.bold: true
    }
}
