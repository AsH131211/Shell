import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Mpris
import ".."

PanelWindow {
    id: desktopWindow

    property var modelData: null
    property var stats: null
    property var launcher: null

    screen: modelData
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Render at bottom layer (behind active windows, right above desktop wallpaper)
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    readonly property MprisPlayer activePlayer: {
        if (!Mpris.players || Mpris.players.values.length === 0) return null;
        for (var i = 0; i < Mpris.players.values.length; i++) {
            var p = Mpris.players.values[i];
            if (p.playbackState === MprisPlaybackState.Playing) return p;
        }
        return Mpris.players.values[0];
    }

    readonly property bool isPlayingMedia: !!activePlayer && activePlayer.playbackState === MprisPlaybackState.Playing

    // ── Real-time Cava Audio Spectrum Engine ──
    property bool beatPulse: false
    property var realtimeEqBars: [
        2, 3, 5, 8, 12, 18, 26, 35, 48, 62, 54, 42, 32, 24, 18, 14, 10, 8,
        8, 10, 14, 18, 24, 32, 42, 54, 62, 48, 35, 26, 18, 12, 8, 5, 3, 2
    ]

    Process {
        id: cavaProc
        command: ["cava", "-p", "/home/ash/.config/quickshell/cava_visualizer.conf"]
        running: true

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: function(line) {
                if (!line || line.trim() === "") return;
                var parts = line.trim().split(";");
                var vals = [];
                for (var i = 0; i < 36 && i < parts.length; i++) {
                    var v = parseInt(parts[i]);
                    if (!isNaN(v)) {
                        vals.push(v);
                    }
                }
                if (vals.length > 0) {
                    desktopWindow.realtimeEqBars = vals;
                    var bass = (vals[0] + vals[1] + vals[2] + vals[3]) / 4.0;
                    desktopWindow.beatPulse = bass > 28;
                }
            }
        }

        onExited: {
            cavaRestartTimer.start();
        }
    }

    Timer {
        id: cavaRestartTimer
        interval: 1000
        repeat: false
        onTriggered: cavaProc.running = true
    }

    function formatTime(seconds) {
        if (!seconds || isNaN(seconds) || seconds < 0) return "0:00";
        var mins = Math.floor(seconds / 60);
        var secs = Math.floor(seconds % 60);
        return mins + ":" + (secs < 10 ? "0" : "") + secs;
    }

    // ════════════════ MODULAR WIDGET CONFIGURATION ════════════════
    property var enabledWidgets: ({
        "clock_weather": true,
        "live_beat": true,
        "media_player": true,
        "system_monitor": true,
        "network_hub": false,
        "quick_tools": true,
        "analog_clock": false,
        "focus_quote": false
    })

    function toggleWidget(wId) {
        var copy = Object.assign({}, enabledWidgets);
        copy[wId] = !copy[wId];
        enabledWidgets = copy;
        saveConfig();
    }

    function isWidgetActive(wId) {
        return !!enabledWidgets[wId];
    }

    function saveConfig() {
        var jsonStr = JSON.stringify(enabledWidgets);
        Quickshell.execDetached(["sh", "-c", "echo '" + jsonStr + "' > ~/.config/quickshell/widgets_config.json"]);
    }

    Process {
        id: widgetConfigLoader
        command: ["cat", "/home/ash/.config/quickshell/widgets_config.json"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var parsed = JSON.parse(text);
                    if (parsed && typeof parsed === "object") {
                        desktopWindow.enabledWidgets = Object.assign({}, desktopWindow.enabledWidgets, parsed);
                    }
                } catch(e) {}
            }
        }
    }

    Timer {
        id: widgetSyncTimer
        interval: 350
        running: true
        repeat: true
        onTriggered: {
            if (!widgetConfigLoader.running) {
                widgetConfigLoader.running = true;
            }
        }
    }

    // ════════════════ AUTO-ARRANGING MULTI-COLUMN FLOW CONTAINER ════════════════
    Item {
        id: widgetCanvas
        anchors.right: parent.right
        anchors.rightMargin: 32
        anchors.top: parent.top
        anchors.topMargin: Theme.barHeight + 20
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: parent.width - 64

        Flow {
            id: flowLayout
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            flow: Flow.TopToBottom
            layoutDirection: Qt.RightToLeft
            spacing: 14

            // ════════════════ 1. FLUID TIME, DATE & WEATHER CAPSULE ════════════════
            Rectangle {
                id: clockCard
                visible: desktopWindow.isWidgetActive("clock_weather")
                width: 350
                height: 154
                radius: Theme.cardRadius
                color: Theme.liquidGlassBgCard
                border.color: Theme.liquidGlassBorder
                border.width: 1

                DragHandler { target: clockCard }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 1
                    radius: Theme.cardRadius
                    color: Theme.specularHighlight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.cardRadiusInner
                    color: Qt.rgba(Theme.bgCard.r, Theme.bgCard.g, Theme.bgCard.b, 0.45)
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                width: 26
                                height: 26
                                radius: 13
                                color: Theme.accentBg
                                border.color: Theme.borderHighlight
                                border.width: 1

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰣇"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 13
                                    color: Theme.accent
                                }
                            }

                            Text {
                                id: greetingText
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: Theme.textPrimary
                                Layout.fillWidth: true

                                function updateGreeting() {
                                    var hour = new Date().getHours();
                                    var name = (stats && stats.profileName) ? stats.profileName : "Ash";
                                    if (hour >= 5 && hour < 12) text = "Good Morning, " + name;
                                    else if (hour >= 12 && hour < 17) text = "Good Afternoon, " + name;
                                    else text = "Good Evening, " + name;
                                }

                                Component.onCompleted: updateGreeting()
                            }

                            Rectangle {
                                height: 22
                                implicitWidth: weatherRow.implicitWidth + 14
                                radius: 11
                                color: Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1

                                RowLayout {
                                    id: weatherRow
                                    anchors.centerIn: parent
                                    spacing: 5

                                    Text {
                                        text: stats ? stats.weatherIcon : "󰖙"
                                        font.family: Theme.fontMono
                                        font.pixelSize: 12
                                        color: Theme.accent
                                    }
                                    Text {
                                        text: stats ? stats.weatherTemp : "24°C"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.Bold
                                        color: Theme.textPrimary
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Layout.alignment: Qt.AlignLeft

                            Text {
                                id: bigClock
                                font.family: Theme.fontFamily
                                font.pixelSize: 42
                                font.weight: Font.Bold
                                color: Theme.textPrimary
                                font.letterSpacing: -1
                            }

                            Rectangle {
                                height: 22
                                implicitWidth: secLabel.implicitWidth + 10
                                radius: 11
                                color: Theme.accentBg
                                border.color: Theme.borderHighlight
                                border.width: 1
                                Layout.alignment: Qt.AlignVCenter

                                Text {
                                    id: secLabel
                                    anchors.centerIn: parent
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                    color: Theme.accent
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Text {
                                id: fullDate
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: Theme.textSecondary
                            }

                            Text {
                                text: "•"
                                font.pixelSize: 10
                                color: Theme.textMuted
                            }

                            Text {
                                text: stats ? (stats.weatherCondition || "Clear") : "Active"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: Theme.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        Timer {
                            interval: 1000
                            running: true
                            repeat: true
                            triggeredOnStart: true
                            onTriggered: {
                                var now = new Date();
                                bigClock.text = Qt.formatDateTime(now, "hh:mm");
                                secLabel.text = Qt.formatDateTime(now, "ss");
                                fullDate.text = Qt.formatDateTime(now, "dddd, MMMM d");
                                greetingText.updateGreeting();
                            }
                        }
                    }
                }
            }

            // ════════════════ 2. 36-BAND SQUARED GRADIENT REAL-TIME BEAT VISUALIZER ════════════════
            Rectangle {
                id: beatCard
                visible: desktopWindow.isWidgetActive("live_beat")
                width: 350
                height: 136
                radius: Theme.cardRadius
                color: Theme.liquidGlassBgCard
                border.color: Theme.liquidGlassBorder
                border.width: 1

                DragHandler { target: beatCard }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 1
                    radius: Theme.cardRadius
                    color: Theme.specularHighlight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.cardRadiusInner
                    color: Qt.rgba(Theme.bgCard.r, Theme.bgCard.g, Theme.bgCard.b, 0.50)
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    Item {
                        anchors.fill: parent
                        anchors.margins: 12

                        Row {
                            anchors.centerIn: parent
                            spacing: 3

                            Repeater {
                                model: 36

                                Rectangle {
                                    id: barRect
                                    width: 4.5
                                    height: Math.max(4, Math.min(94, Math.round(((desktopWindow.realtimeEqBars[index] || 0) / 100.0) * 94)))
                                    radius: 1
                                    color: Theme.accent
                                    anchors.bottom: parent.bottom
                                    Behavior on height { NumberAnimation { duration: 45; easing.type: Easing.OutQuad } }

                                    Rectangle {
                                        anchors.top: parent.top
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: parent.width
                                        height: Math.min(parent.height * 0.65, 45)
                                        radius: 1
                                        color: Theme.accentPurple
                                        opacity: Math.min(1.0, (barRect.height - 10) / 40.0)
                                    }

                                    Rectangle {
                                        anchors.top: parent.top
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        width: parent.width
                                        height: 2
                                        radius: 0.5
                                        color: "#ffffff"
                                        opacity: 0.85
                                    }
                                }
                            }
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            height: 16
                            implicitWidth: cavaRow.implicitWidth + 8
                            radius: 4
                            color: Qt.rgba(Theme.accentPurple.r, Theme.accentPurple.g, Theme.accentPurple.b, 0.25)
                            border.color: Qt.rgba(Theme.accentPurple.r, Theme.accentPurple.g, Theme.accentPurple.b, 0.5)
                            border.width: 1

                            RowLayout {
                                id: cavaRow
                                anchors.centerIn: parent
                                spacing: 3
                                Text { text: "󰎆"; font.family: Theme.fontMono; font.pixelSize: 8; color: Theme.accentPurple }
                                Text { text: "cava"; font.family: Theme.fontFamily; font.pixelSize: 8; font.weight: Font.Bold; color: Theme.accentPurple }
                            }
                        }
                    }
                }
            }

            // ════════════════ 3. LIQUID GLASS MPRIS MEDIA PLAYER ════════════════
            Rectangle {
                id: mediaCard
                visible: desktopWindow.isWidgetActive("media_player")
                width: 350
                height: 204
                radius: Theme.cardRadius
                color: Theme.liquidGlassBgCard
                border.color: Theme.liquidGlassBorder
                border.width: 1

                DragHandler { target: mediaCard }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 1
                    radius: Theme.cardRadius
                    color: Theme.specularHighlight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.cardRadiusInner
                    color: Qt.rgba(Theme.bgCard.r, Theme.bgCard.g, Theme.bgCard.b, 0.45)
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            Item {
                                width: 56
                                height: 56
                                Layout.alignment: Qt.AlignVCenter

                                Rectangle {
                                    id: vinylDisc
                                    anchors.centerIn: parent
                                    width: 54
                                    height: 54
                                    radius: 27
                                    color: "#0d0e12"
                                    border.color: desktopWindow.isPlayingMedia ? Theme.accent : Theme.liquidGlassBorder
                                    border.width: 2

                                    scale: desktopWindow.isPlayingMedia ? (desktopWindow.beatPulse ? 1.06 : 0.96) : 1.0
                                    Behavior on scale { NumberAnimation { duration: 85; easing.type: Easing.OutQuad } }

                                    RotationAnimator on rotation {
                                        target: vinylDisc
                                        from: 0
                                        to: 360
                                        duration: 3800
                                        loops: Animation.Infinite
                                        running: desktopWindow.isPlayingMedia
                                    }

                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 38
                                        height: 38
                                        radius: 19
                                        color: "transparent"
                                        border.color: "#25ffffff"
                                        border.width: 1
                                    }

                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 16
                                        height: 16
                                        radius: 8
                                        color: Theme.accent

                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰎆"
                                            font.family: Theme.fontMono
                                            font.pixelSize: 9
                                            color: "#000000"
                                        }
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: desktopWindow.activePlayer ? (desktopWindow.activePlayer.trackTitle || "Nothing Playing") : "No Active Media"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    color: Theme.textPrimary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: desktopWindow.activePlayer ? (desktopWindow.activePlayer.trackArtist || desktopWindow.activePlayer.identity || "Idle Player") : "Spotify / MPRIS"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                    color: Theme.textSecondary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        // Progress Scrubber
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3

                            Rectangle {
                                id: scrubTrack
                                Layout.fillWidth: true
                                height: 8
                                radius: 4
                                color: Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorderSubtle
                                border.width: 1
                                z: 10

                                Rectangle {
                                    id: scrubFill
                                    height: parent.height
                                    radius: 4
                                    color: Theme.accent
                                    width: {
                                        if (!desktopWindow.activePlayer || !desktopWindow.activePlayer.length || desktopWindow.activePlayer.length <= 0) return 0;
                                        var p = desktopWindow.activePlayer.position / desktopWindow.activePlayer.length;
                                        return scrubTrack.width * Math.max(0, Math.min(1, p));
                                    }

                                    Behavior on width { NumberAnimation { duration: 180 } }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: function(mouse) {
                                        if (desktopWindow.activePlayer && desktopWindow.activePlayer.length > 0) {
                                            var targetFraction = mouse.x / scrubTrack.width;
                                            var targetPos = targetFraction * desktopWindow.activePlayer.length;
                                            desktopWindow.activePlayer.position = targetPos;
                                            Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv position " + Math.round(targetPos) + " || playerctl position " + Math.round(targetPos)]);
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: desktopWindow.activePlayer ? desktopWindow.formatTime(desktopWindow.activePlayer.position) : "0:00"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    color: Theme.textMuted
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: desktopWindow.activePlayer ? desktopWindow.formatTime(desktopWindow.activePlayer.length) : "0:00"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    color: Theme.textMuted
                                }
                            }
                        }

                        // Playback Controls
                        RowLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 14
                            z: 10

                            Rectangle {
                                width: 32
                                height: 32
                                radius: 16
                                color: prevMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1
                                scale: prevMouse.pressed ? 0.92 : (prevMouse.containsMouse ? 1.06 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰒮"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 13
                                    color: prevMouse.containsMouse ? Theme.accent : Theme.textPrimary
                                }
                                MouseArea {
                                    id: prevMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (desktopWindow.activePlayer && typeof desktopWindow.activePlayer.previous === "function") {
                                            desktopWindow.activePlayer.previous();
                                        }
                                        Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv previous || playerctl previous"]);
                                    }
                                }
                            }

                            Rectangle {
                                width: 40
                                height: 40
                                radius: 20
                                color: Theme.accent
                                scale: playMouse.pressed ? 0.92 : (playMouse.containsMouse ? 1.08 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingSpring } }

                                Text {
                                    anchors.centerIn: parent
                                    text: desktopWindow.isPlayingMedia ? "󰏤" : "󰐊"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 16
                                    color: "#000000"
                                }
                                MouseArea {
                                    id: playMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (desktopWindow.activePlayer) {
                                            try { desktopWindow.activePlayer.togglePlaying(); } catch(e) {}
                                        }
                                        Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv play-pause || playerctl play-pause"]);
                                    }
                                }
                            }

                            Rectangle {
                                width: 32
                                height: 32
                                radius: 16
                                color: nextMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1
                                scale: nextMouse.pressed ? 0.92 : (nextMouse.containsMouse ? 1.06 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰒭"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 13
                                    color: nextMouse.containsMouse ? Theme.accent : Theme.textPrimary
                                }
                                MouseArea {
                                    id: nextMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (desktopWindow.activePlayer && typeof desktopWindow.activePlayer.next === "function") {
                                            desktopWindow.activePlayer.next();
                                        }
                                        Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv next || playerctl next"]);
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ════════════════ 4. HARDWARE ACTIVITY MONITOR BENTO ════════════════
            Rectangle {
                id: sysCard
                visible: desktopWindow.isWidgetActive("system_monitor")
                width: 350
                height: 162
                radius: Theme.cardRadius
                color: Theme.liquidGlassBgCard
                border.color: Theme.liquidGlassBorder
                border.width: 1

                DragHandler { target: sysCard }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 1
                    radius: Theme.cardRadius
                    color: Theme.specularHighlight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.cardRadiusInner
                    color: Qt.rgba(Theme.bgCard.r, Theme.bgCard.g, Theme.bgCard.b, 0.45)
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 9

                        RowLayout {
                            Layout.fillWidth: true

                            RowLayout {
                                spacing: 6
                                Text { text: "󰍛"; font.family: Theme.fontMono; font.pixelSize: 13; color: Theme.accent }
                                Text { text: "Hardware Status"; font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.Bold; color: Theme.textPrimary }
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: (stats ? stats.cpuUsage : 0) + "% CPU"
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                color: Theme.accent
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3

                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Processor"; font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.textSecondary; Layout.fillWidth: true }
                                Text { text: (stats ? stats.cpuUsage : 0) + "%"; font.family: Theme.fontMono; font.pixelSize: 10; font.weight: Font.Bold; color: Theme.textPrimary }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 5
                                radius: 2.5
                                color: Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorderSubtle
                                border.width: 1

                                Rectangle {
                                    width: parent.width * Math.min(1, Math.max(0, (stats ? stats.cpuUsage : 0) / 100))
                                    height: parent.height
                                    radius: 2.5
                                    color: Theme.accent
                                    Behavior on width { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3

                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Memory (RAM)"; font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.textSecondary; Layout.fillWidth: true }
                                Text { text: (stats ? stats.memUsedGiB.toFixed(1) : "0") + " / " + (stats ? stats.memTotalGiB.toFixed(1) : "0") + " GB"; font.family: Theme.fontMono; font.pixelSize: 10; font.weight: Font.Bold; color: Theme.textPrimary }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 5
                                radius: 2.5
                                color: Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorderSubtle
                                border.width: 1

                                Rectangle {
                                    width: parent.width * Math.min(1, Math.max(0, (stats ? stats.memUsagePercent : 0) / 100))
                                    height: parent.height
                                    radius: 2.5
                                    color: Theme.accentGreen
                                    Behavior on width { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3

                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Disk Root"; font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.textSecondary; Layout.fillWidth: true }
                                Text { text: (stats ? stats.diskUsagePercent : 0) + "%"; font.family: Theme.fontMono; font.pixelSize: 10; font.weight: Font.Bold; color: Theme.textPrimary }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 5
                                radius: 2.5
                                color: Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorderSubtle
                                border.width: 1

                                Rectangle {
                                    width: parent.width * Math.min(1, Math.max(0, (stats ? stats.diskUsagePercent : 0) / 100))
                                    height: parent.height
                                    radius: 2.5
                                    color: Theme.accentYellow
                                    Behavior on width { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
                                }
                            }
                        }
                    }
                }
            }

            // ════════════════ 5. NETWORK & CONNECTIVITY HUB ════════════════
            Rectangle {
                id: netCard
                visible: desktopWindow.isWidgetActive("network_hub")
                width: 350
                height: 120
                radius: Theme.cardRadius
                color: Theme.liquidGlassBgCard
                border.color: Theme.liquidGlassBorder
                border.width: 1

                DragHandler { target: netCard }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 1
                    radius: Theme.cardRadius
                    color: Theme.specularHighlight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.cardRadiusInner
                    color: Qt.rgba(Theme.bgCard.r, Theme.bgCard.g, Theme.bgCard.b, 0.45)
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text { text: "󰤨"; font.family: Theme.fontMono; font.pixelSize: 14; color: Theme.accent }
                            Text { text: "Connectivity"; font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.Bold; color: Theme.textPrimary }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: stats && stats.wifiConnected ? "Connected" : "Offline"
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                color: stats && stats.wifiConnected ? Theme.accentGreen : Theme.accentRed
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                height: 42
                                radius: Theme.pillRadius
                                color: Theme.liquidGlassPill

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Text { text: "󰤨"; font.family: Theme.fontMono; font.pixelSize: 14; color: Theme.accent }
                                    Text {
                                        text: stats ? stats.wifiSsid : "Wi-Fi"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.Bold
                                        color: Theme.textPrimary
                                        elide: Text.ElideRight
                                        Layout.maximumWidth: 100
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 42
                                radius: Theme.pillRadius
                                color: Theme.liquidGlassPill

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Text { text: "󰂯"; font.family: Theme.fontMono; font.pixelSize: 14; color: Theme.accentPurple }
                                    Text {
                                        text: stats && stats.bluetoothDevice ? stats.bluetoothDevice : (stats && stats.bluetoothEnabled ? "Active" : "Off")
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.Bold
                                        color: Theme.textPrimary
                                        elide: Text.ElideRight
                                        Layout.maximumWidth: 100
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ════════════════ 6. QUICK ACTION ISLAND & POWER HUB ════════════════
            Rectangle {
                id: toolsCard
                visible: desktopWindow.isWidgetActive("quick_tools")
                width: 350
                height: 118
                radius: Theme.cardRadius
                color: Theme.liquidGlassBgCard
                border.color: Theme.liquidGlassBorder
                border.width: 1

                DragHandler { target: toolsCard }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 1
                    radius: Theme.cardRadius
                    color: Theme.specularHighlight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.cardRadiusInner
                    color: Qt.rgba(Theme.bgCard.r, Theme.bgCard.g, Theme.bgCard.b, 0.45)
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true

                            Rectangle {
                                height: 22
                                implicitWidth: batRow.implicitWidth + 14
                                radius: 11
                                color: Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1

                                RowLayout {
                                    id: batRow
                                    anchors.centerIn: parent
                                    spacing: 5

                                    Text {
                                        text: stats ? (stats.isCharging ? "󰂄" : "󰁹") : "󰁹"
                                        font.family: Theme.fontMono
                                        font.pixelSize: 11
                                        color: stats && stats.isCharging ? Theme.accentGreen : Theme.accent
                                    }
                                    Text {
                                        text: (stats ? stats.batteryPercent : 100) + "%"
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                        color: Theme.textPrimary
                                    }
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Rectangle {
                                height: 22
                                implicitWidth: wifiRow.implicitWidth + 14
                                radius: 11
                                color: Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1

                                RowLayout {
                                    id: wifiRow
                                    anchors.centerIn: parent
                                    spacing: 5

                                    Text {
                                        text: stats && stats.wifiConnected ? "󰤨" : "󰤭"
                                        font.family: Theme.fontMono
                                        font.pixelSize: 11
                                        color: stats && stats.wifiConnected ? Theme.accent : Theme.textMuted
                                    }
                                    Text {
                                        text: stats ? stats.wifiSsid : "Wi-Fi"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                        color: Theme.textPrimary
                                        elide: Text.ElideRight
                                        Layout.maximumWidth: 120
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 8
                            z: 10

                            // 1. Niri Overview
                            Rectangle {
                                width: 34
                                height: 34
                                radius: 17
                                color: niriMouse.containsMouse ? Theme.accent : Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1
                                scale: niriMouse.pressed ? 0.90 : (niriMouse.containsMouse ? 1.08 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰕰"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: niriMouse.containsMouse ? "#000000" : Theme.accent
                                }
                                MouseArea {
                                    id: niriMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Quickshell.execDetached(["niri", "msg", "action", "toggle-overview"])
                                }
                            }

                            // 2. Launcher
                            Rectangle {
                                width: 34
                                height: 34
                                radius: 17
                                color: appMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1
                                scale: appMouse.pressed ? 0.90 : (appMouse.containsMouse ? 1.08 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰀻"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: appMouse.containsMouse ? Theme.accent : Theme.textPrimary
                                }
                                MouseArea {
                                    id: appMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (desktopWindow.launcher) desktopWindow.launcher.toggle();
                                        else Quickshell.execDetached(["quickshell", "ipc", "call", "launcher", "toggle"]);
                                    }
                                }
                            }

                            // 3. Night Light
                            Rectangle {
                                width: 34
                                height: 34
                                radius: 17
                                color: (stats && stats.nightLightActive) ? Theme.accent : (nightMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill)
                                border.color: (stats && stats.nightLightActive) ? Theme.accent : Theme.liquidGlassBorder
                                border.width: 1
                                scale: nightMouse.pressed ? 0.90 : (nightMouse.containsMouse ? 1.08 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰖔"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: (stats && stats.nightLightActive) ? "#000000" : Theme.textPrimary
                                }
                                MouseArea {
                                    id: nightMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (stats && typeof stats.toggleNightLight === "function") {
                                            stats.toggleNightLight();
                                        }
                                    }
                                }
                            }

                            // 4. Screenshot
                            Rectangle {
                                width: 34
                                height: 34
                                radius: 17
                                color: shotMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1
                                scale: shotMouse.pressed ? 0.90 : (shotMouse.containsMouse ? 1.08 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰹑"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: shotMouse.containsMouse ? Theme.accent : Theme.textPrimary
                                }
                                MouseArea {
                                    id: shotMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (stats) stats.takeScreenshot();
                                        else Quickshell.execDetached(["niri", "msg", "action", "screenshot"]);
                                    }
                                }
                            }

                            // 5. Sleep Monitors
                            Rectangle {
                                width: 34
                                height: 34
                                radius: 17
                                color: sleepMouse.containsMouse ? Theme.accent : Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1
                                scale: sleepMouse.pressed ? 0.90 : (sleepMouse.containsMouse ? 1.08 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰤄"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: sleepMouse.containsMouse ? "#000000" : Theme.textPrimary
                                }
                                MouseArea {
                                    id: sleepMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (stats && typeof stats.sleepMonitors === "function") stats.sleepMonitors();
                                        else Quickshell.execDetached(["niri", "msg", "action", "power-off-monitors"]);
                                    }
                                }
                            }

                            // 6. Lock Screen
                            Rectangle {
                                width: 34
                                height: 34
                                radius: 17
                                color: lockMouse.containsMouse ? Theme.accentRed : Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1
                                scale: lockMouse.pressed ? 0.90 : (lockMouse.containsMouse ? 1.08 : 1.0)
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰌾"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: lockMouse.containsMouse ? "#000000" : Theme.textPrimary
                                }
                                MouseArea {
                                    id: lockMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (stats && typeof stats.lockScreen === "function") stats.lockScreen();
                                        else Quickshell.execDetached(["swaylock"]);
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ════════════════ 7. MINIMALIST BAUHAUS ANALOG CLOCK ════════════════
            Rectangle {
                id: analogCard
                visible: desktopWindow.isWidgetActive("analog_clock")
                width: 350
                height: 148
                radius: Theme.cardRadius
                color: Theme.liquidGlassBgCard
                border.color: Theme.liquidGlassBorder
                border.width: 1

                DragHandler { target: analogCard }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 1
                    radius: Theme.cardRadius
                    color: Theme.specularHighlight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.cardRadiusInner
                    color: Qt.rgba(Theme.bgCard.r, Theme.bgCard.g, Theme.bgCard.b, 0.45)
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 16

                        Item {
                            width: 100
                            height: 100
                            Layout.alignment: Qt.AlignVCenter

                            Rectangle {
                                anchors.fill: parent
                                radius: 50
                                color: Theme.liquidGlassPill
                                border.color: Theme.liquidGlassBorder
                                border.width: 1

                                Rectangle { anchors.top: parent.top; anchors.topMargin: 4; anchors.horizontalCenter: parent.horizontalCenter; width: 2; height: 6; color: Theme.accent }
                                Rectangle { anchors.bottom: parent.bottom; anchors.bottomMargin: 4; anchors.horizontalCenter: parent.horizontalCenter; width: 2; height: 6; color: Theme.accent }
                                Rectangle { anchors.left: parent.left; anchors.leftMargin: 4; anchors.verticalCenter: parent.verticalCenter; width: 6; height: 2; color: Theme.accent }
                                Rectangle { anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter; width: 6; height: 2; color: Theme.accent }

                                Rectangle {
                                    width: 3
                                    height: 26
                                    radius: 1.5
                                    color: Theme.textPrimary
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.verticalCenter
                                    transformOrigin: Item.Bottom
                                    rotation: {
                                        var d = new Date();
                                        return (d.getHours() % 12 + d.getMinutes() / 60.0) * 30;
                                    }
                                }

                                Rectangle {
                                    width: 2
                                    height: 38
                                    radius: 1
                                    color: Theme.textSecondary
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.verticalCenter
                                    transformOrigin: Item.Bottom
                                    rotation: {
                                        var d = new Date();
                                        return (d.getMinutes() + d.getSeconds() / 60.0) * 6;
                                    }
                                }

                                Rectangle {
                                    width: 1.5
                                    height: 42
                                    radius: 1
                                    color: Theme.accent
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.verticalCenter
                                    transformOrigin: Item.Bottom
                                    rotation: new Date().getSeconds() * 6
                                }

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 6
                                    height: 6
                                    radius: 3
                                    color: Theme.accent
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Text { text: "Analog Bauhaus"; font.family: Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Bold; color: Theme.textPrimary }
                            Text { text: Qt.formatDateTime(new Date(), "hh:mm:ss A"); font.family: Theme.fontMono; font.pixelSize: 12; font.weight: Font.DemiBold; color: Theme.accent }
                            Text { text: Qt.formatDateTime(new Date(), "dddd, MMMM d"); font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.textSecondary }
                        }
                    }
                }
            }

            // ════════════════ 8. DAILY FOCUS & INSPIRATION ════════════════
            Rectangle {
                id: quoteCard
                visible: desktopWindow.isWidgetActive("focus_quote")
                width: 350
                height: 112
                radius: Theme.cardRadius
                color: Theme.liquidGlassBgCard
                border.color: Theme.liquidGlassBorder
                border.width: 1

                DragHandler { target: quoteCard }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 1
                    radius: Theme.cardRadius
                    color: Theme.specularHighlight
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.cardRadiusInner
                    color: Qt.rgba(Theme.bgCard.r, Theme.bgCard.g, Theme.bgCard.b, 0.45)
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "󰐑 Daily Focus"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Bold; color: Theme.accent }
                            Item { Layout.fillWidth: true }
                            Text { text: "Focus"; font.family: Theme.fontMono; font.pixelSize: 9; color: Theme.textMuted }
                        }

                        Text {
                            text: "“Simplicity is prerequisite for reliability.”"
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.italic: true
                            font.weight: Font.Medium
                            color: Theme.textPrimary
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "— Edsger W. Dijkstra"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            color: Theme.textSecondary
                            Layout.alignment: Qt.AlignRight
                        }
                    }
                }
            }
        }
    }
}
