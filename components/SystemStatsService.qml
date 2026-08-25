import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    // CPU
    property int cpuUsage: 0
    property var lastCpuTotal: 0
    property var lastCpuIdle: 0

    // Memory
    property int memUsagePercent: 0
    property real memUsedGiB: 0.0
    property real memTotalGiB: 0.0

    // Disk
    property int diskUsagePercent: 0
    property real diskUsedGiB: 0.0
    property real diskTotalGiB: 0.0

    // Battery
    property int batteryPercent: 100
    property bool isCharging: false
    property bool hasBattery: true

    // Audio & Brightness
    property int volume: 50
    property bool isMuted: false
    property int brightness: 100
    property bool isMicMuted: false

    // Network & Wi-Fi
    property string wifiSsid: "Disconnected"
    property bool wifiConnected: false
    property bool wifiEnabled: true
    property var wifiNetworks: []
    property bool isWifiScanning: false

    // Bluetooth
    property bool bluetoothEnabled: false
    property string bluetoothDevice: ""
    property var bluetoothDevices: []
    property bool isBtScanning: false

    // DND & Nightlight
    property bool dndActive: false
    property bool nightLightActive: false

    // Profile & User info
    property string userName: "Ash"
    property string hostName: "ash"
    property string profileName: "Ash"

    // Weather
    property string weatherTemp: "24°C"
    property string weatherCondition: "Clear"
    property string weatherIcon: "󰖙"
    property string weatherCity: "Local"

    function toggleMute() {
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
        isMuted = !isMuted;
    }

    function toggleMicMute() {
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"]);
        isMicMuted = !isMicMuted;
    }

    function setVolumePercent(val) {
        val = Math.max(0, Math.min(100, val));
        volume = val;
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (val / 100.0).toFixed(2)]);
    }

    function setBrightnessPercent(val) {
        val = Math.max(5, Math.min(100, val));
        brightness = val;
        Quickshell.execDetached(["brightnessctl", "set", val + "%"]);
    }

    function toggleWifi() {
        if (wifiEnabled) {
            Quickshell.execDetached(["nmcli", "radio", "wifi", "off"]);
            wifiEnabled = false;
            wifiConnected = false;
            wifiSsid = "Disconnected";
        } else {
            Quickshell.execDetached(["nmcli", "radio", "wifi", "on"]);
            wifiEnabled = true;
            scanWifi();
        }
    }

    function scanWifi() {
        isWifiScanning = true;
        wifiScanTimer.restart();
        Quickshell.execDetached(["sh", "-c", "nmcli dev wifi rescan 2>/dev/null; sleep 1"]);
    }

    function connectWifi(ssid, password) {
        if (!ssid) return;
        if (password && password.trim() !== "") {
            Quickshell.execDetached(["nmcli", "dev", "wifi", "connect", ssid, "password", password]);
        } else {
            Quickshell.execDetached(["nmcli", "dev", "wifi", "connect", ssid]);
        }
        wifiScanTimer.restart();
    }

    function disconnectWifi() {
        Quickshell.execDetached(["sh", "-c", "nmcli dev disconnect wlan0 2>/dev/null || nmcli con down id \"" + wifiSsid + "\" 2>/dev/null"]);
        wifiConnected = false;
        wifiSsid = "Disconnected";
        wifiScanTimer.restart();
    }

    function openNmtui() {
        Quickshell.execDetached(["kitty", "--title", "Network Settings", "-e", "nmtui"]);
    }

    function toggleBluetooth() {
        if (bluetoothEnabled) {
            Quickshell.execDetached(["bluetoothctl", "power", "off"]);
            bluetoothEnabled = false;
            bluetoothDevice = "";
        } else {
            Quickshell.execDetached(["bluetoothctl", "power", "on"]);
            bluetoothEnabled = true;
            scanBluetooth();
        }
    }

    function scanBluetooth() {
        isBtScanning = true;
        btScanTimer.restart();
        Quickshell.execDetached(["sh", "-c", "bluetoothctl --timeout 4 scan on 2>/dev/null"]);
    }

    function connectBluetooth(mac) {
        if (!mac) return;
        Quickshell.execDetached(["bluetoothctl", "connect", mac]);
        btScanTimer.restart();
    }

    function disconnectBluetooth(mac) {
        if (!mac) return;
        Quickshell.execDetached(["bluetoothctl", "disconnect", mac]);
        btScanTimer.restart();
    }

    function openBluetuith() {
        Quickshell.execDetached(["kitty", "--title", "Bluetooth Manager", "-e", "bluetuith"]);
    }

    function toggleDnd() {
        dndActive = !dndActive;
        Quickshell.execDetached(["swaync-client", "-d"]);
    }

    function toggleNightLight() {
        nightLightActive = !nightLightActive;
        if (nightLightActive) {
            Quickshell.execDetached(["sh", "-c", "wlsunset -t 4500 -T 6500 & gammastep -O 4500 &"]);
        } else {
            Quickshell.execDetached(["sh", "-c", "killall wlsunset gammastep 2>/dev/null"]);
        }
    }

    function takeScreenshot() {
        Quickshell.execDetached(["niri", "msg", "action", "screenshot"]);
    }

    function takeScreenshotScreen() {
        Quickshell.execDetached(["niri", "msg", "action", "screenshot-screen"]);
    }

    function pickColor() {
        Quickshell.execDetached(["sh", "-c", "hyprpicker -a 2>/dev/null || walker -m color 2>/dev/null || grim -g \"$(slurp -p 2>/dev/null)\" -t ppm - 2>/dev/null | convert - -format '%[pixel:p{0,0}]' txt:- | tail -n 1 | awk '{print $3}' | wl-copy"]);
    }

    function toggleClipboard() {
        Quickshell.execDetached(["sh", "-c", "walker -m clipboard || walker"]);
    }

    function lockScreen() {
        Quickshell.execDetached(["sh", "-c", "swaylock -f -c 0a0a0c || loginctl lock-session"]);
    }

    function sleepMonitors() {
        Quickshell.execDetached(["sh", "-c", "swaylock -f -c 0a0a0c & sleep 0.3 && niri msg action power-off-monitors"]);
    }

    function suspendSystem() {
        // Safe lock and display sleep for reliable wake up on Wayland/Niri
        Quickshell.execDetached(["sh", "-c", "swaylock -f -c 0a0a0c & sleep 0.4 && (niri msg action power-off-monitors || systemctl suspend)"]);
    }

    function logoutSession() {
        Quickshell.execDetached(["niri", "msg", "action", "quit"]);
    }

    function rebootSystem() {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function poweroffSystem() {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }

    // ── User Profile Reader ──
    Process {
        id: userProc
        command: ["sh", "-c", "echo \"$USER|$(cat /etc/hostname 2>/dev/null || hostname)|$(getent passwd $USER | cut -d: -f5 | cut -d, -f1)\""]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                var parts = text.trim().split("|");
                if (parts.length >= 1 && parts[0]) root.userName = parts[0];
                if (parts.length >= 2 && parts[1]) root.hostName = parts[1];
                if (parts.length >= 3 && parts[2]) root.profileName = parts[2];
                else if (parts.length >= 1 && parts[0]) root.profileName = parts[0].charAt(0).toUpperCase() + parts[0].slice(1);
            }
        }
    }

    // ── CPU & Memory Reader ──
    Process {
        id: statProc
        command: ["cat", "/proc/stat", "/proc/meminfo"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                var lines = text.split("\n");
                var memTotal = 0, memAvail = 0;

                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i].trim();
                    if (line.startsWith("cpu ")) {
                        var parts = line.split(/\s+/);
                        if (parts.length >= 5) {
                            var user = parseInt(parts[1]) || 0;
                            var nice = parseInt(parts[2]) || 0;
                            var system = parseInt(parts[3]) || 0;
                            var idle = parseInt(parts[4]) || 0;
                            var iowait = parseInt(parts[5]) || 0;
                            var irq = parseInt(parts[6]) || 0;
                            var softirq = parseInt(parts[7]) || 0;

                            var total = user + nice + system + idle + iowait + irq + softirq;
                            var totalIdle = idle + iowait;

                            if (root.lastCpuTotal > 0) {
                                var deltaTotal = total - root.lastCpuTotal;
                                var deltaIdle = totalIdle - root.lastCpuIdle;
                                if (deltaTotal > 0) {
                                    root.cpuUsage = Math.round(((deltaTotal - deltaIdle) / deltaTotal) * 100);
                                }
                            }
                            root.lastCpuTotal = total;
                            root.lastCpuIdle = totalIdle;
                        }
                    } else if (line.startsWith("MemTotal:")) {
                        var m = line.match(/\d+/);
                        if (m) memTotal = parseInt(m[0]);
                    } else if (line.startsWith("MemAvailable:")) {
                        var m2 = line.match(/\d+/);
                        if (m2) memAvail = parseInt(m2[0]);
                    }
                }

                if (memTotal > 0) {
                    var used = memTotal - memAvail;
                    root.memTotalGiB = (memTotal / 1048576.0);
                    root.memUsedGiB = (used / 1048576.0);
                    root.memUsagePercent = Math.round((used / memTotal) * 100);
                }
            }
        }
    }

    // ── Disk Reader ──
    Process {
        id: diskProc
        command: ["df", "-k", "/"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                var lines = text.trim().split("\n");
                if (lines.length >= 2) {
                    var parts = lines[1].trim().split(/\s+/);
                    if (parts.length >= 5) {
                        var totalK = parseInt(parts[1]) || 0;
                        var usedK = parseInt(parts[2]) || 0;
                        var pctStr = parts[4].replace("%", "");
                        var pct = parseInt(pctStr) || 0;

                        root.diskTotalGiB = totalK / 1048576.0;
                        root.diskUsedGiB = usedK / 1048576.0;
                        root.diskUsagePercent = pct;
                    }
                }
            }
        }
    }

    // ── Volume / Audio status ──
    Process {
        id: volumeProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                root.isMuted = text.indexOf("[MUTED]") !== -1;
                var match = text.match(/Volume:\s+([0-9.]+)/);
                if (match && match[1]) {
                    var v = parseFloat(match[1]);
                    root.volume = Math.round(v * 100);
                }
            }
        }
    }

    // ── Mic status ──
    Process {
        id: micProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SOURCE@"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                root.isMicMuted = text.indexOf("[MUTED]") !== -1;
            }
        }
    }

    // ── Brightness status ──
    Process {
        id: brightProc
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                var parts = text.trim().split(",");
                if (parts.length >= 4) {
                    var pct = parseInt(parts[3].replace("%", ""));
                    if (!isNaN(pct)) root.brightness = pct;
                }
            }
        }
    }

    // ── Battery status ──
    Process {
        id: batteryProc
        command: ["sh", "-c", "cat /sys/class/power_supply/BAT*/capacity 2>/dev/null || echo 100; cat /sys/class/power_supply/BAT*/status 2>/dev/null || echo Discharging"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                var lines = text.trim().split("\n");
                if (lines.length >= 1) {
                    var cap = parseInt(lines[0]);
                    if (!isNaN(cap)) root.batteryPercent = cap;
                }
                if (lines.length >= 2) {
                    root.isCharging = lines[1].toLowerCase().indexOf("charging") !== -1 || lines[1].toLowerCase().indexOf("full") !== -1;
                }
            }
        }
    }

    // ── Rich Wi-Fi Reader ──
    Process {
        id: wifiProc
        command: ["python3", "/home/ash/.config/quickshell/scripts/get_wifi.py"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var data = JSON.parse(text);
                    if (data) {
                        root.wifiEnabled = !!data.enabled;
                        root.wifiConnected = !!data.connected;
                        root.wifiSsid = data.active_ssid || (data.connected ? "Connected" : "Disconnected");
                        root.wifiNetworks = Array.isArray(data.networks) ? data.networks : [];
                    }
                } catch (e) {}
                root.isWifiScanning = false;
            }
        }
    }

    // ── Rich Bluetooth Reader ──
    Process {
        id: btProc
        command: ["python3", "/home/ash/.config/quickshell/scripts/get_bluetooth.py"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var data = JSON.parse(text);
                    if (data) {
                        root.bluetoothEnabled = !!data.enabled;
                        root.bluetoothDevice = data.connected_device || "";
                        root.bluetoothDevices = Array.isArray(data.devices) ? data.devices : [];
                    }
                } catch (e) {}
                root.isBtScanning = false;
            }
        }
    }

    // ── Real-time Weather Reader ──
    Process {
        id: weatherProc
        command: ["python3", "/home/ash/.config/quickshell/scripts/get_weather.py"]
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var w = JSON.parse(text);
                    if (w) {
                        root.weatherTemp = w.temp || "24°C";
                        root.weatherCondition = w.condition || "Clear";
                        root.weatherIcon = w.icon || "󰖙";
                        root.weatherCity = w.city || "Local";
                    }
                } catch (e) {}
            }
        }
    }

    Timer {
        id: weatherTimer
        interval: 600000 // 10 mins
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: weatherProc.running = true
    }

    Timer {
        id: wifiScanTimer
        interval: 800
        running: false
        repeat: false
        onTriggered: wifiProc.running = true
    }

    Timer {
        id: btScanTimer
        interval: 800
        running: false
        repeat: false
        onTriggered: btProc.running = true
    }

    Timer {
        id: statsPoller
        interval: 4000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            wifiProc.running = true;
            btProc.running = true;
            micProc.running = true;
            diskProc.running = true;
        }
    }

    Timer {
        interval: 1500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statProc.running = true;
            volumeProc.running = true;
            brightProc.running = true;
            batteryProc.running = true;
        }
    }
}
