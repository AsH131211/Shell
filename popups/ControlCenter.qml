import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Services.Mpris
import ".."
import "../components"

Rectangle {
    id: root

    required property SystemStatsService stats
    property string activeSubView: "" // "" = main, "wifi", "bluetooth"
    property string selectedWifiSsid: ""
    property string wifiPasswordInput: ""

    readonly property MprisPlayer activePlayer: {
        if (!Mpris.players || Mpris.players.values.length === 0) return null;
        for (var i = 0; i < Mpris.players.values.length; i++) {
            var p = Mpris.players.values[i];
            if (p.playbackState === MprisPlaybackState.Playing) return p;
        }
        return Mpris.players.values[0];
    }

    width: 410
    height: {
        if (activeSubView === "wifi" || activeSubView === "bluetooth") {
            return 560;
        }
        return activePlayer ? 610 : 550;
    }

    color: Theme.liquidGlassBgElevated
    radius: Theme.popupRadius
    border.color: Theme.liquidGlassBorder
    border.width: 1
    clip: true

    Behavior on height { 
        NumberAnimation { 
            duration: Theme.animSlow
            easing.type: Theme.easingType 
        } 
    }

    // Top Specular Gradient Highlight
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 1
        height: 1
        radius: Theme.popupRadius
        color: Theme.specularHighlight
    }

    // ══════════════════════════════════════════════════════════════════
    // MAIN DASHBOARD VIEW
    // ══════════════════════════════════════════════════════════════════
    Item {
        id: mainDashboardView
        anchors.fill: parent
        anchors.margins: 18
        visible: opacity > 0
        opacity: root.activeSubView === "" ? 1.0 : 0.0
        x: root.activeSubView === "" ? 0 : -60

        Behavior on opacity { NumberAnimation { duration: Theme.animSlow; easing.type: Theme.easingType } }
        Behavior on x { NumberAnimation { duration: Theme.animSlow; easing.type: Theme.easingType } }

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            // ── Header: Profile, Weather & Utilities ──
            RowLayout {
                Layout.fillWidth: true

                // Avatar Emblem
                Rectangle {
                    width: 40
                    height: 40
                    radius: 20
                    color: Theme.accentBg
                    border.color: Theme.borderHighlight
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "󰣇"
                        font.family: Theme.fontMono
                        font.pixelSize: 18
                        color: Theme.accent
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: root.stats && root.stats.profileName ? root.stats.profileName : "Ash"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Bold
                        color: Theme.textPrimary
                    }

                    RowLayout {
                        spacing: 6
                        Text {
                            text: root.stats.weatherIcon + " " + root.stats.weatherTemp + " · " + root.stats.weatherCondition
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            color: Theme.textSecondary
                        }
                    }
                }

                // Quick Tool Badges
                RowLayout {
                    spacing: 6

                    // Screenshot
                    Rectangle {
                        width: 30
                        height: 30
                        radius: 8
                        color: ssHover.containsMouse ? Theme.accent : Theme.bgPill
                        border.color: Theme.borderSubtle
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "󰄀"
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                            color: ssHover.containsMouse ? "#000000" : Theme.textSecondary
                        }

                        MouseArea {
                            id: ssHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.stats.takeScreenshot()
                        }
                    }

                    // Color Picker
                    Rectangle {
                        width: 30
                        height: 30
                        radius: 8
                        color: cpHover.containsMouse ? Theme.accent : Theme.bgPill
                        border.color: Theme.borderSubtle
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "󰈊"
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                            color: cpHover.containsMouse ? "#000000" : Theme.textSecondary
                        }

                        MouseArea {
                            id: cpHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.stats.pickColor()
                        }
                    }

                    // Clipboard History
                    Rectangle {
                        width: 30
                        height: 30
                        radius: 8
                        color: clipHover.containsMouse ? Theme.accent : Theme.bgPill
                        border.color: Theme.borderSubtle
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "󰅌"
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                            color: clipHover.containsMouse ? "#000000" : Theme.textSecondary
                        }

                        MouseArea {
                            id: clipHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.stats.toggleClipboard()
                        }
                    }

                    // Matugen Wallpaper Theme Sync
                    Rectangle {
                        width: 30
                        height: 30
                        radius: 8
                        color: matugenHover.containsMouse ? Theme.accent : (Theme.activeTheme.id === "matugen" ? Theme.accentBg : Theme.bgPill)
                        border.color: Theme.activeTheme.id === "matugen" ? Theme.borderHighlight : Theme.borderSubtle
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "󰸉"
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                            color: matugenHover.containsMouse ? "#000000" : (Theme.activeTheme.id === "matugen" ? Theme.accent : Theme.textSecondary)
                        }

                        MouseArea {
                            id: matugenHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Theme.syncMatugen()
                        }
                    }
                }
            }

            // ── 2x2 Quick Action Tiles with Extension Arrows ──
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                // 1. Wi-Fi Tile with Expand Arrow
                Rectangle {
                    Layout.fillWidth: true
                    height: 56
                    radius: Theme.pillRadius
                    color: root.stats.wifiConnected ? Theme.accent : (wifiHover.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill)
                    border.color: root.stats.wifiConnected ? Theme.borderHighlight : Theme.liquidGlassBorderSubtle
                    border.width: 1
                    scale: wifiHover.pressed ? 0.96 : (wifiHover.containsMouse ? 1.02 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        // Toggle area
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            RowLayout {
                                anchors.fill: parent
                                spacing: 8

                                Text {
                                    text: root.stats.wifiConnected ? "󰤨" : "󰤭"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 20
                                    color: root.stats.wifiConnected ? "#000000" : Theme.textMuted
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1

                                    Text {
                                        text: "Wi-Fi"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                        color: root.stats.wifiConnected ? "#000000" : Theme.textPrimary
                                    }

                                    Text {
                                        text: root.stats.wifiConnected ? root.stats.wifiSsid : (root.stats.wifiEnabled ? "Available" : "Off")
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        color: root.stats.wifiConnected ? "#202020" : Theme.textMuted
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            MouseArea {
                                id: wifiHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.stats.toggleWifi()
                            }
                        }

                        // Dedicated Extension Arrow
                        Rectangle {
                            width: 24
                            height: 24
                            radius: 12
                            color: wifiArrowHover.containsMouse ? (root.stats.wifiConnected ? "#30000000" : Theme.liquidGlassPillHover) : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: "󰅂"
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: root.stats.wifiConnected ? "#000000" : Theme.textSecondary
                            }

                            MouseArea {
                                id: wifiArrowHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.activeSubView = "wifi";
                                    root.stats.scanWifi();
                                }
                            }
                        }
                    }
                }

                // 2. Bluetooth Tile with Expand Arrow
                Rectangle {
                    Layout.fillWidth: true
                    height: 56
                    radius: Theme.pillRadius
                    color: root.stats.bluetoothEnabled ? Theme.accent : (btHover.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill)
                    border.color: root.stats.bluetoothEnabled ? Theme.borderHighlight : Theme.liquidGlassBorderSubtle
                    border.width: 1
                    scale: btHover.pressed ? 0.96 : (btHover.containsMouse ? 1.02 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        // Toggle area
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            RowLayout {
                                anchors.fill: parent
                                spacing: 8

                                Text {
                                    text: root.stats.bluetoothEnabled ? "󰂯" : "󰂲"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 20
                                    color: root.stats.bluetoothEnabled ? "#000000" : Theme.textMuted
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1

                                    Text {
                                        text: "Bluetooth"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                        color: root.stats.bluetoothEnabled ? "#000000" : Theme.textPrimary
                                    }

                                    Text {
                                        text: root.stats.bluetoothDevice !== "" ? root.stats.bluetoothDevice : (root.stats.bluetoothEnabled ? "Active" : "Off")
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        color: root.stats.bluetoothEnabled ? "#202020" : Theme.textMuted
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            MouseArea {
                                id: btHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.stats.toggleBluetooth()
                            }
                        }

                        // Dedicated Extension Arrow
                        Rectangle {
                            width: 24
                            height: 24
                            radius: 12
                            color: btArrowHover.containsMouse ? (root.stats.bluetoothEnabled ? "#30000000" : Theme.liquidGlassPillHover) : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: "󰅂"
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: root.stats.bluetoothEnabled ? "#000000" : Theme.textSecondary
                            }

                            MouseArea {
                                id: btArrowHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.activeSubView = "bluetooth";
                                    root.stats.scanBluetooth();
                                }
                            }
                        }
                    }
                }

                // 3. Do Not Disturb
                Rectangle {
                    Layout.fillWidth: true
                    height: 56
                    radius: Theme.pillRadius
                    color: root.stats.dndActive ? Theme.accentPurple : (dndHover.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill)
                    border.color: root.stats.dndActive ? Theme.accentPurple : Theme.liquidGlassBorderSubtle
                    border.width: 1
                    scale: dndHover.pressed ? 0.96 : (dndHover.containsMouse ? 1.02 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Text {
                            text: root.stats.dndActive ? "󰂛" : "󰂚"
                            font.family: Theme.fontMono
                            font.pixelSize: 20
                            color: root.stats.dndActive ? "#000000" : Theme.textMuted
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: "Do Not Disturb"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: root.stats.dndActive ? "#000000" : Theme.textPrimary
                            }

                            Text {
                                text: root.stats.dndActive ? "Silent" : "Off"
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                color: root.stats.dndActive ? "#202020" : Theme.textMuted
                            }
                        }
                    }

                    MouseArea {
                        id: dndHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.toggleDnd()
                    }
                }

                // 4. Night Light
                Rectangle {
                    Layout.fillWidth: true
                    height: 56
                    radius: Theme.pillRadius
                    color: root.stats.nightLightActive ? Theme.accentYellow : (nlHover.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill)
                    border.color: root.stats.nightLightActive ? Theme.accentYellow : Theme.liquidGlassBorderSubtle
                    border.width: 1
                    scale: nlHover.pressed ? 0.96 : (nlHover.containsMouse ? 1.02 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Text {
                            text: "󰖙"
                            font.family: Theme.fontMono
                            font.pixelSize: 20
                            color: root.stats.nightLightActive ? "#000000" : Theme.textMuted
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: "Night Light"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: root.stats.nightLightActive ? "#000000" : Theme.textPrimary
                            }

                            Text {
                                text: root.stats.nightLightActive ? "Warm 4500K" : "Off"
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                color: root.stats.nightLightActive ? "#202020" : Theme.textMuted
                            }
                        }
                    }

                    MouseArea {
                        id: nlHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.toggleNightLight()
                    }
                }
            }

            // ── Volume Slider Card (Neumorphic Debossed Well) ──
            Rectangle {
                Layout.fillWidth: true
                height: 48
                radius: Theme.pillRadius
                color: Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    Text {
                        text: root.stats.isMuted ? "󰝟" : (root.stats.volume > 50 ? "󰕾" : "󰖀")
                        font.family: Theme.fontMono
                        font.pixelSize: 18
                        color: root.stats.isMuted ? Theme.accentRed : Theme.accent
                    }

                    // Interactive Progress Slider
                    Rectangle {
                        id: volTrack
                        Layout.fillWidth: true
                        height: 8
                        radius: 4
                        color: Qt.rgba(0, 0, 0, 0.40)
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1
                        clip: true

                        Rectangle {
                            height: parent.height
                            width: parent.width * (root.stats.isMuted ? 0 : (root.stats.volume / 100.0))
                            radius: 4
                            color: Theme.accent
                            Behavior on width { NumberAnimation { duration: Theme.animFast } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: function(mouse) {
                                var pct = Math.round((mouse.x / width) * 100);
                                root.stats.setVolumePercent(pct);
                            }
                            onPositionChanged: function(mouse) {
                                if (pressed) {
                                    var pct = Math.round((mouse.x / width) * 100);
                                    root.stats.setVolumePercent(pct);
                                }
                            }
                        }
                    }

                    Text {
                        text: root.stats.isMuted ? "0%" : root.stats.volume + "%"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: Theme.textSecondary
                        Layout.minimumWidth: 32
                    }
                }
            }

            // ── Brightness Slider Card (Neumorphic Debossed Well) ──
            Rectangle {
                Layout.fillWidth: true
                height: 48
                radius: Theme.pillRadius
                color: Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    Text {
                        text: "󰃠"
                        font.family: Theme.fontMono
                        font.pixelSize: 18
                        color: Theme.accentYellow
                    }

                    Rectangle {
                        id: brightTrack
                        Layout.fillWidth: true
                        height: 8
                        radius: 4
                        color: Qt.rgba(0, 0, 0, 0.40)
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1
                        clip: true

                        Rectangle {
                            height: parent.height
                            width: parent.width * (root.stats.brightness / 100.0)
                            radius: 4
                            color: Theme.accentYellow
                            Behavior on width { NumberAnimation { duration: Theme.animFast } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: function(mouse) {
                                var pct = Math.round((mouse.x / width) * 100);
                                root.stats.setBrightnessPercent(pct);
                            }
                            onPositionChanged: function(mouse) {
                                if (pressed) {
                                    var pct = Math.round((mouse.x / width) * 100);
                                    root.stats.setBrightnessPercent(pct);
                                }
                            }
                        }
                    }

                    Text {
                        text: root.stats.brightness + "%"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: Theme.textSecondary
                        Layout.minimumWidth: 32
                    }
                }
            }

            // ── Hardware Metrics (CPU, RAM & Mic) ──
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                // CPU Gauge
                Rectangle {
                    Layout.fillWidth: true
                    height: 42
                    radius: Theme.pillRadius
                    color: Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        Text { text: "󰍛"; font.family: Theme.fontMono; font.pixelSize: 16; color: Theme.accent }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text { text: "CPU"; font.family: Theme.fontFamily; font.pixelSize: 9; color: Theme.textMuted }
                            Text { text: root.stats.cpuUsage + "%"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.DemiBold; color: Theme.textPrimary }
                        }
                    }
                }

                // RAM Gauge
                Rectangle {
                    Layout.fillWidth: true
                    height: 42
                    radius: Theme.pillRadius
                    color: Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        Text { text: "󰘚"; font.family: Theme.fontMono; font.pixelSize: 16; color: Theme.accentGreen }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text { text: "RAM"; font.family: Theme.fontFamily; font.pixelSize: 9; color: Theme.textMuted }
                            Text { text: root.stats.memUsedGiB.toFixed(1) + "G"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.DemiBold; color: Theme.textPrimary }
                        }
                    }
                }

                // Mic Toggle
                Rectangle {
                    Layout.fillWidth: true
                    height: 42
                    radius: Theme.pillRadius
                    color: root.stats.isMicMuted ? Theme.accentRed : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        Text {
                            text: root.stats.isMicMuted ? "󰍭" : "󰍬"
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                            color: root.stats.isMicMuted ? "#ffffff" : Theme.accentYellow
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text { text: "Mic"; font.family: Theme.fontFamily; font.pixelSize: 9; color: root.stats.isMicMuted ? "#ffffff" : Theme.textMuted }
                            Text { text: root.stats.isMicMuted ? "Muted" : "On"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.DemiBold; color: root.stats.isMicMuted ? "#ffffff" : Theme.textPrimary }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.toggleMicMute()
                    }
                }
            }

            // ── Power Actions Bottom Strip ──
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                // Lock
                Rectangle {
                    Layout.fillWidth: true
                    height: 36
                    radius: Theme.pillRadius
                    color: pLockHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "󰌾"; font.family: Theme.fontMono; font.pixelSize: 12; color: Theme.textSecondary }
                        Text { text: "Lock"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Medium; color: Theme.textSecondary }
                    }

                    MouseArea {
                        id: pLockHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.lockScreen()
                    }
                }

                // Sleep
                Rectangle {
                    Layout.fillWidth: true
                    height: 36
                    radius: Theme.pillRadius
                    color: pSleepHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "󰤄"; font.family: Theme.fontMono; font.pixelSize: 12; color: Theme.textSecondary }
                        Text { text: "Sleep"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Medium; color: Theme.textSecondary }
                    }

                    MouseArea {
                        id: pSleepHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.sleepMonitors()
                    }
                }

                // Restart
                Rectangle {
                    Layout.fillWidth: true
                    height: 36
                    radius: Theme.pillRadius
                    color: pRebootHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "󰜉"; font.family: Theme.fontMono; font.pixelSize: 12; color: Theme.accentYellow }
                        Text { text: "Reboot"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Medium; color: Theme.textSecondary }
                    }

                    MouseArea {
                        id: pRebootHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.rebootSystem()
                    }
                }

                // Shutdown
                Rectangle {
                    Layout.fillWidth: true
                    height: 36
                    radius: Theme.pillRadius
                    color: pOffHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "󰐥"; font.family: Theme.fontMono; font.pixelSize: 12; color: Theme.accentRed }
                        Text { text: "Power"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Medium; color: Theme.textSecondary }
                    }

                    MouseArea {
                        id: pOffHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.poweroffSystem()
                    }
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════════
    // WI-FI POPUP EXTENSION VIEW
    // ══════════════════════════════════════════════════════════════════
    Item {
        id: wifiExtensionView
        anchors.fill: parent
        anchors.margins: 18
        visible: opacity > 0
        opacity: root.activeSubView === "wifi" ? 1.0 : 0.0
        x: root.activeSubView === "wifi" ? 0 : 60

        Behavior on opacity { NumberAnimation { duration: Theme.animSlow; easing.type: Theme.easingType } }
        Behavior on x { NumberAnimation { duration: Theme.animSlow; easing.type: Theme.easingType } }

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            // Header: Back Button, Title, Rescan, Master Switch
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                // Back Pill Button
                Rectangle {
                    height: 32
                    implicitWidth: backRow.implicitWidth + 16
                    radius: 16
                    color: backHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        id: backRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "❮"; font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.accent }
                        Text { text: "Back"; font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.DemiBold; color: Theme.textPrimary }
                    }

                    MouseArea {
                        id: backHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeSubView = ""
                    }
                }

                Text {
                    text: "󰤨 Wi-Fi Networks"
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                    Layout.fillWidth: true
                }

                // Rescan Spinner Button
                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    color: rescanHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    Text {
                        id: rescanIcon
                        anchors.centerIn: parent
                        text: "󰑐"
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                        color: root.stats.isWifiScanning ? Theme.accent : Theme.textSecondary
                        rotation: root.stats.isWifiScanning ? 360 : 0

                        Behavior on rotation {
                            NumberAnimation { duration: 800; loops: Animation.Infinite }
                        }
                    }

                    MouseArea {
                        id: rescanHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.scanWifi()
                    }
                }

                // On / Off Switch
                Rectangle {
                    width: 44
                    height: 24
                    radius: 12
                    color: root.stats.wifiEnabled ? Theme.accent : Theme.bgPill
                    border.color: root.stats.wifiEnabled ? Theme.borderHighlight : Theme.borderSubtle
                    border.width: 1

                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        color: root.stats.wifiEnabled ? "#000000" : Theme.textSecondary
                        anchors.verticalCenter: parent.verticalCenter
                        x: root.stats.wifiEnabled ? parent.width - width - 3 : 3

                        Behavior on x { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.toggleWifi()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Theme.borderSubtle
            }

            // Wi-Fi Disabled Notice
            Item {
                visible: !root.stats.wifiEnabled
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "󰤭"
                        font.family: Theme.fontMono
                        font.pixelSize: 42
                        color: Theme.textMuted
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Wi-Fi is Turned Off"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: Theme.textPrimary
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Rectangle {
                        height: 32
                        implicitWidth: turnOnRow.implicitWidth + 24
                        radius: 16
                        color: Theme.accent
                        Layout.alignment: Qt.AlignHCenter

                        RowLayout {
                            id: turnOnRow
                            anchors.centerIn: parent
                            spacing: 6
                            Text { text: "Turn On"; font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.Bold; color: "#000000" }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.stats.toggleWifi()
                        }
                    }
                }
            }

            // Networks List
            ListView {
                id: wifiList
                visible: root.stats.wifiEnabled
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: root.stats.wifiNetworks
                spacing: 6
                clip: true

                delegate: Rectangle {
                    id: netItem
                    width: wifiList.width
                    height: (root.selectedWifiSsid === modelData.ssid && !modelData.in_use) ? 88 : 46
                    radius: Theme.pillRadius
                    color: modelData.in_use ? Theme.accentBg : (netMouse.containsMouse ? Theme.bgCardHover : Theme.bgPill)
                    border.color: modelData.in_use ? Theme.borderHighlight : Theme.borderSubtle
                    border.width: 1

                    Behavior on height { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: modelData.icon || "󰤨"
                                font.family: Theme.fontMono
                                font.pixelSize: 18
                                color: modelData.in_use ? Theme.accent : Theme.textPrimary
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Text {
                                    text: modelData.ssid
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: modelData.in_use ? Font.Bold : Font.Medium
                                    color: modelData.in_use ? Theme.accent : Theme.textPrimary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    spacing: 4
                                    Text {
                                        text: modelData.in_use ? "Connected" : modelData.security
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        color: modelData.in_use ? Theme.accentGreen : Theme.textMuted
                                    }
                                    Text {
                                        visible: modelData.is_secure
                                        text: "󰌾"
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                        color: Theme.textMuted
                                    }
                                }
                            }

                            // Disconnect button if active
                            Rectangle {
                                visible: modelData.in_use
                                height: 26
                                implicitWidth: disconText.implicitWidth + 14
                                radius: 13
                                color: Theme.accentRed
                                border.color: Theme.borderSubtle
                                border.width: 1

                                Text {
                                    id: disconText
                                    anchors.centerIn: parent
                                    text: "Disconnect"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                    color: "#ffffff"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.stats.disconnectWifi()
                                }
                            }

                            // Connect / Select chevron
                            Rectangle {
                                visible: !modelData.in_use
                                width: 26
                                height: 26
                                radius: 13
                                color: "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: (root.selectedWifiSsid === modelData.ssid) ? "󰅀" : "󰅂"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: Theme.textSecondary
                                }
                            }
                        }

                        // Inline Password / Connect Strip (when selected)
                        RowLayout {
                            visible: (root.selectedWifiSsid === modelData.ssid && !modelData.in_use)
                            Layout.fillWidth: true
                            spacing: 6

                            Rectangle {
                                Layout.fillWidth: true
                                height: 30
                                radius: 6
                                color: Theme.bgDark
                                border.color: pwdInput.activeFocus ? Theme.accent : Theme.borderSubtle
                                border.width: 1

                                TextInput {
                                    id: pwdInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    echoMode: TextInput.Password
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    color: Theme.textPrimary
                                    clip: true
                                    verticalAlignment: TextInput.AlignVCenter

                                    onTextChanged: root.wifiPasswordInput = text
                                    Keys.onReturnPressed: {
                                        root.stats.connectWifi(modelData.ssid, root.wifiPasswordInput);
                                        root.selectedWifiSsid = "";
                                        root.wifiPasswordInput = "";
                                    }

                                    Text {
                                        anchors.fill: parent
                                        visible: !pwdInput.text
                                        text: modelData.is_secure ? "Password..." : "No password needed"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        color: Theme.textMuted
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }
                            }

                            Rectangle {
                                height: 30
                                implicitWidth: conBtnText.implicitWidth + 16
                                radius: 6
                                color: Theme.accent
                                border.color: Theme.borderHighlight
                                border.width: 1

                                Text {
                                    id: conBtnText
                                    anchors.centerIn: parent
                                    text: "Connect"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    color: "#000000"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.stats.connectWifi(modelData.ssid, root.wifiPasswordInput);
                                        root.selectedWifiSsid = "";
                                        root.wifiPasswordInput = "";
                                    }
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: netMouse
                        anchors.fill: parent
                        enabled: !modelData.in_use && root.selectedWifiSsid !== modelData.ssid
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.selectedWifiSsid = modelData.ssid;
                            root.wifiPasswordInput = "";
                        }
                    }
                }
            }

            // Footer: Advanced Settings
            Rectangle {
                Layout.fillWidth: true
                height: 36
                radius: Theme.pillRadius
                color: advNetHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                border.color: Theme.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "󰒓"; font.family: Theme.fontMono; font.pixelSize: 13; color: Theme.textSecondary }
                    Text { text: "Network Settings (nmtui)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Medium; color: Theme.textSecondary }
                }

                MouseArea {
                    id: advNetHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.stats.openNmtui()
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════════
    // BLUETOOTH POPUP EXTENSION VIEW
    // ══════════════════════════════════════════════════════════════════
    Item {
        id: btExtensionView
        anchors.fill: parent
        anchors.margins: 18
        visible: opacity > 0
        opacity: root.activeSubView === "bluetooth" ? 1.0 : 0.0
        x: root.activeSubView === "bluetooth" ? 0 : 60

        Behavior on opacity { NumberAnimation { duration: Theme.animSlow; easing.type: Theme.easingType } }
        Behavior on x { NumberAnimation { duration: Theme.animSlow; easing.type: Theme.easingType } }

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            // Header: Back Button, Title, Rescan, Master Switch
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                // Back Pill Button
                Rectangle {
                    height: 32
                    implicitWidth: btBackRow.implicitWidth + 16
                    radius: 16
                    color: btBackHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        id: btBackRow
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "❮"; font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.accent }
                        Text { text: "Back"; font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.DemiBold; color: Theme.textPrimary }
                    }

                    MouseArea {
                        id: btBackHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeSubView = ""
                    }
                }

                Text {
                    text: "󰂯 Bluetooth"
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                    Layout.fillWidth: true
                }

                // Scan / Pair Spinner Button
                Rectangle {
                    width: 32
                    height: 32
                    radius: 16
                    color: btRescanHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    Text {
                        id: btRescanIcon
                        anchors.centerIn: parent
                        text: "󰑐"
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                        color: root.stats.isBtScanning ? Theme.accent : Theme.textSecondary
                        rotation: root.stats.isBtScanning ? 360 : 0

                        Behavior on rotation {
                            NumberAnimation { duration: 800; loops: Animation.Infinite }
                        }
                    }

                    MouseArea {
                        id: btRescanHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.scanBluetooth()
                    }
                }

                // On / Off Switch
                Rectangle {
                    width: 44
                    height: 24
                    radius: 12
                    color: root.stats.bluetoothEnabled ? Theme.accent : Theme.bgPill
                    border.color: root.stats.bluetoothEnabled ? Theme.borderHighlight : Theme.borderSubtle
                    border.width: 1

                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        color: root.stats.bluetoothEnabled ? "#000000" : Theme.textSecondary
                        anchors.verticalCenter: parent.verticalCenter
                        x: root.stats.bluetoothEnabled ? parent.width - width - 3 : 3

                        Behavior on x { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.stats.toggleBluetooth()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Theme.borderSubtle
            }

            // Bluetooth Disabled Notice
            Item {
                visible: !root.stats.bluetoothEnabled
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: "󰂲"
                        font.family: Theme.fontMono
                        font.pixelSize: 42
                        color: Theme.textMuted
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Bluetooth is Turned Off"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: Theme.textPrimary
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Rectangle {
                        height: 32
                        implicitWidth: btTurnOnRow.implicitWidth + 24
                        radius: 16
                        color: Theme.accent
                        Layout.alignment: Qt.AlignHCenter

                        RowLayout {
                            id: btTurnOnRow
                            anchors.centerIn: parent
                            spacing: 6
                            Text { text: "Turn On"; font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.Bold; color: "#000000" }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.stats.toggleBluetooth()
                        }
                    }
                }
            }

            // Devices List
            ListView {
                id: btList
                visible: root.stats.bluetoothEnabled
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: root.stats.bluetoothDevices
                spacing: 6
                clip: true

                delegate: Rectangle {
                    id: devItem
                    width: btList.width
                    height: 48
                    radius: Theme.pillRadius
                    color: modelData.connected ? Theme.accentBg : (devMouse.containsMouse ? Theme.bgCardHover : Theme.bgPill)
                    border.color: modelData.connected ? Theme.borderHighlight : Theme.borderSubtle
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Text {
                            text: modelData.icon || "󰂯"
                            font.family: Theme.fontMono
                            font.pixelSize: 18
                            color: modelData.connected ? Theme.accent : Theme.textPrimary
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: modelData.name || modelData.mac
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.weight: modelData.connected ? Font.Bold : Font.Medium
                                color: modelData.connected ? Theme.accent : Theme.textPrimary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                spacing: 4
                                Text {
                                    text: modelData.connected ? "Connected" : "Paired"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    color: modelData.connected ? Theme.accentGreen : Theme.textMuted
                                }
                                Text {
                                    visible: modelData.battery >= 0
                                    text: "· 󰁹 " + modelData.battery + "%"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    color: Theme.accentGreen
                                }
                            }
                        }

                        // Connect / Disconnect Toggle Button
                        Rectangle {
                            height: 26
                            implicitWidth: btActionText.implicitWidth + 14
                            radius: 13
                            color: modelData.connected ? Theme.accentRed : Theme.accent
                            border.color: Theme.borderSubtle
                            border.width: 1

                            Text {
                                id: btActionText
                                anchors.centerIn: parent
                                text: modelData.connected ? "Disconnect" : "Connect"
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                color: modelData.connected ? "#ffffff" : "#000000"
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.connected) {
                                        root.stats.disconnectBluetooth(modelData.mac);
                                    } else {
                                        root.stats.connectBluetooth(modelData.mac);
                                    }
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: devMouse
                        anchors.fill: parent
                        hoverEnabled: true
                    }
                }
            }

            // Footer: Advanced Bluetooth Manager
            Rectangle {
                Layout.fillWidth: true
                height: 36
                radius: Theme.pillRadius
                color: advBtHover.containsMouse ? Theme.bgCardHover : Theme.bgPill
                border.color: Theme.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "󰂯"; font.family: Theme.fontMono; font.pixelSize: 13; color: Theme.textSecondary }
                    Text { text: "Bluetooth Manager (bluetuith)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Medium; color: Theme.textSecondary }
                }

                MouseArea {
                    id: advBtHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.stats.openBluetuith()
                }
            }
        }
    }
}
