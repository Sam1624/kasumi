pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU, memory, GPU, temperature, disk and network load plus graph history.
// Reads /proc and /sys through FileView, no process spawned per tick.
Singleton {
    id: root

    property int interval: 2000

    property real cpuUsage: 0      // 0..1
    property real cpuFreq: 0       // GHz
    property var cpuCores: []      // per-core frequency, GHz
    property var coreUsage: []     // per-core load, 0..1
    property var loadAvg: [0, 0, 0]
    property real diskRead: 0      // bytes/s, all physical disks
    property real diskWrite: 0     // bytes/s
    property real swapUsed: 0      // GB
    property real swapTotal: 0     // GB
    property real ramUsed: 0       // GB
    property real ramTotal: 0      // GB
    property int cpuTemp: 0        // °C
    property real diskUsed: 0      // GB
    property real diskTotal: 0     // GB

    property int gpuUsage: -1      // %, -1 = unavailable
    property string netIface: ""
    property real netDown: 0       // bytes/s
    property real netUp: 0         // bytes/s

    property int historySize: 60
    property var cpuHistory: []
    property var ramHistory: []
    property var downHistory: []
    property var upHistory: []
    property var readHistory: []
    property var writeHistory: []

    readonly property real ramFrac: ramTotal > 0 ? ramUsed / ramTotal : 0
    readonly property real diskFrac: diskTotal > 0 ? diskUsed / diskTotal : 0
    readonly property real tempFrac: Math.min(1, cpuTemp / 100)
    readonly property bool ready: ramTotal > 0

    readonly property string tempState: I18n.tr(cpuTemp >= 80 ? "system.tempState.hot" : (cpuTemp >= 65 ? "system.tempState.warm" : "system.tempState.normal"))

    property real _prevTotal: 0
    property real _prevIdle: 0
    property string _tempPath: ""
    property string _gpuPath: ""
    property real _prevRx: -1
    property real _prevTx: -1
    property real _prevNetTs: 0
    property var _prevCores: []
    property real _prevRd: -1
    property real _prevWr: -1
    property real _prevDiskTs: 0

    function push(arr, v) {
        const a = arr.slice(arr.length >= historySize ? 1 : 0);
        a.push(v);
        return a;
    }

    function formatSpeed(bps) {
        if (bps >= 1048576)
            return I18n.tr("units.mbps", {
                n: (bps / 1048576).toFixed(1)
            });
        if (bps >= 1024)
            return I18n.tr("units.kbps", {
                n: Math.round(bps / 1024)
            });
        return I18n.tr("units.bps", {
            n: Math.round(bps)
        });
    }

    function parseNetDev(text) {
        if (netIface === "")
            return;
        const m = text.match(new RegExp("^\\s*" + netIface + ":\\s*(\\d+)(?:\\s+\\d+){7}\\s+(\\d+)", "m"));
        if (!m)
            return;
        const rx = parseFloat(m[1]);
        const tx = parseFloat(m[2]);
        const now = Date.now();
        if (_prevRx >= 0 && now > _prevNetTs) {
            const dt = (now - _prevNetTs) / 1000;
            netDown = Math.max(0, (rx - _prevRx) / dt);
            netUp = Math.max(0, (tx - _prevTx) / dt);
        }
        _prevRx = rx;
        _prevTx = tx;
        _prevNetTs = now;
    }

    function parseCores(text) {
        const prev = _prevCores;
        const next = [];
        const usage = [];
        for (const l of text.split("\n")) {
            if (!/^cpu\d/.test(l))
                continue;
            const p = l.trim().split(/\s+/);
            let total = 0;
            for (let i = 1; i <= 8 && i < p.length; i++)
                total += parseInt(p[i]) || 0;
            const idle = (parseInt(p[4]) || 0) + (parseInt(p[5]) || 0);
            const k = next.length;
            next.push([total, idle]);
            const o = prev[k];
            usage.push(o && total > o[0] ? Math.max(0, Math.min(1, 1 - (idle - o[1]) / (total - o[0]))) : 0);
        }
        _prevCores = next;
        coreUsage = usage;
    }

    function parseDisk(text) {
        let rd = 0, wr = 0;
        for (const l of text.split("\n")) {
            const p = l.trim().split(/\s+/);
            if (p.length < 10 || !/^(nvme\d+n\d+|sd[a-z]+|vd[a-z]+|xvd[a-z]+|mmcblk\d+)$/.test(p[2]))
                continue;
            rd += parseFloat(p[5]) * 512;
            wr += parseFloat(p[9]) * 512;
        }
        const now = Date.now();
        if (_prevRd >= 0 && now > _prevDiskTs) {
            const dt = (now - _prevDiskTs) / 1000;
            diskRead = Math.max(0, (rd - _prevRd) / dt);
            diskWrite = Math.max(0, (wr - _prevWr) / dt);
        }
        _prevRd = rd;
        _prevWr = wr;
        _prevDiskTs = now;
    }

    function parseStat(text) {
        parseCores(text);
        const line = text.substring(0, text.indexOf("\n"));
        const p = line.trim().split(/\s+/);
        if (p[0] !== "cpu")
            return;
        let total = 0;
        for (let i = 1; i <= 8 && i < p.length; i++)
            total += parseInt(p[i]) || 0;
        const idle = (parseInt(p[4]) || 0) + (parseInt(p[5]) || 0); // idle + iowait
        if (_prevTotal > 0 && total > _prevTotal)
            cpuUsage = Math.max(0, Math.min(1, 1 - (idle - _prevIdle) / (total - _prevTotal)));
        _prevTotal = total;
        _prevIdle = idle;
    }

    function parseMeminfo(text) {
        const total = text.match(/MemTotal:\s+(\d+)/);
        const avail = text.match(/MemAvailable:\s+(\d+)/);
        if (!total || !avail)
            return;
        const t = parseInt(total[1]);
        ramTotal = t / 1048576;
        ramUsed = Math.max(0, t - parseInt(avail[1])) / 1048576;
        const st = text.match(/SwapTotal:\s+(\d+)/);
        const sf = text.match(/SwapFree:\s+(\d+)/);
        if (st && sf) {
            swapTotal = parseInt(st[1]) / 1048576;
            swapUsed = Math.max(0, parseInt(st[1]) - parseInt(sf[1])) / 1048576;
        }
    }

    function parseCpuinfo(text) {
        const re = /cpu MHz\s*:\s*([\d.]+)/g;
        let m, sum = 0, n = 0;
        const cores = [];
        while ((m = re.exec(text)) !== null) {
            const v = parseFloat(m[1]);
            cores.push(v / 1000);
            sum += v;
            n++;
        }
        cpuCores = cores;
        if (n > 0)
            cpuFreq = sum / n / 1000;
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: root.parseStat(text())
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: root.parseMeminfo(text())
    }

    FileView {
        id: cpuinfoFile
        path: "/proc/cpuinfo"
        onLoaded: root.parseCpuinfo(text())
    }

    FileView {
        id: diskFile
        path: "/proc/diskstats"
        onLoaded: root.parseDisk(text())
    }

    FileView {
        id: loadFile
        path: "/proc/loadavg"
        onLoaded: root.loadAvg = text().trim().split(/\s+/).slice(0, 3).map(Number)
    }

    FileView {
        id: netFile
        path: "/proc/net/dev"
        onLoaded: root.parseNetDev(text())
    }

    FileView {
        id: gpuFile
        path: root._gpuPath
        printErrors: false
        onLoaded: {
            const v = parseInt(text());
            if (!isNaN(v))
                root.gpuUsage = v;
        }
    }

    FileView {
        id: tempFile
        path: root._tempPath
        printErrors: false
        onLoaded: {
            const v = parseInt(text());
            if (!isNaN(v) && v > 0)
                root.cpuTemp = Math.round(v / 1000);
        }
    }

    Timer {
        interval: root.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload();
            memFile.reload();
            cpuinfoFile.reload();
            if (root._tempPath !== "")
                tempFile.reload();
            if (root._gpuPath !== "")
                gpuFile.reload();
            netFile.reload();
            diskFile.reload();
            loadFile.reload();
            root.cpuHistory = root.push(root.cpuHistory, root.cpuUsage);
            root.ramHistory = root.push(root.ramHistory, root.ramFrac);
            root.downHistory = root.push(root.downHistory, root.netDown);
            root.upHistory = root.push(root.upHistory, root.netUp);
            root.readHistory = root.push(root.readHistory, root.diskRead);
            root.writeHistory = root.push(root.writeHistory, root.diskWrite);
        }
    }

    // Prefer the real CPU sensor (k10temp / coretemp / zenpower) over acpitz
    Process {
        running: true
        command: ["sh", "-c", "for d in /sys/class/hwmon/hwmon*; do case \"$(cat $d/name 2>/dev/null)\" in k10temp|coretemp|zenpower|cpu_thermal) echo $d/temp1_input; exit;; esac; done; " + "for z in /sys/class/thermal/thermal_zone*; do case \"$(cat $z/type)\" in x86_pkg_temp|cpu*) echo $z/temp; exit;; esac; done; echo /sys/class/thermal/thermal_zone0/temp"]
        stdout: StdioCollector {
            onStreamFinished: root._tempPath = text.trim()
        }
    }

    // AMD GPU busy percentage, when the counter exists
    Process {
        running: true
        command: ["sh", "-c", "ls /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: root._gpuPath = text.trim()
        }
    }

    Process {
        id: ifaceProc
        command: ["sh", "-c", "ip route show default 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i==\"dev\"){print $(i+1); exit}}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const i = text.trim();
                if (i !== root.netIface) {
                    root.netIface = i;
                    root._prevRx = -1;
                }
            }
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: ifaceProc.running = true
    }

    Process {
        id: dfProc
        command: ["df", "-B1", "--output=size,used", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                const d = lines[lines.length - 1].trim().split(/\s+/);
                root.diskTotal = (parseFloat(d[0]) || 0) / 1073741824;
                root.diskUsed = (parseFloat(d[1]) || 0) / 1073741824;
            }
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: dfProc.running = true
    }
}
