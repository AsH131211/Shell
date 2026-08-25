import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import "."
import "./components"
import "./popups"

PanelWindow {
    id: barWindow

    property var modelData: null
    property var launcher: null
    property var desktopWidgets: null

    screen: modelData
    color: "transparent"

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: Theme.barMarginTop
        left: Theme.barMarginHorizontal
        right: Theme.barMarginHorizontal
    }

    implicitHeight: Theme.barHeight + (calendarPopup.isOpen || mediaPopup.isOpen || controlCenterPopup.isOpen || themePopup.isOpen || widgetsPopup.isOpen || notificationPopup.isOpen ? 640 : 0)

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.exclusiveZone: Theme.barHeight + Theme.barMarginTop + 6

    // Services
    NiriService { id: niri }
    property var stats: null
    SystemStatsService { id: defaultStats }
    readonly property var statsRef: barWindow.stats ? barWindow.stats : defaultStats

    readonly property MprisPlayer activePlayer: {
        if (!Mpris.players || Mpris.players.values.length === 0) return null;
        for (var i = 0; i < Mpris.players.values.length; i++) {
            var p = Mpris.players.values[i];
            if (p.playbackState === MprisPlaybackState.Playing) return p;
        }
        return Mpris.players.values[0];
    }

    readonly property bool isPlayingMedia: !!activePlayer && activePlayer.playbackState === MprisPlaybackState.Playing

    function toggleControlCenter(subView) {
        if (subView !== undefined && typeof subView === "string") {
            controlCenterPopup.activeSubView = subView;
            controlCenterPopup.isOpen = true;
        } else {
            controlCenterPopup.isOpen = !controlCenterPopup.isOpen;
            if (!controlCenterPopup.isOpen) {
                controlCenterPopup.activeSubView = "";
            }
        }
        calendarPopup.isOpen = false;
        mediaPopup.isOpen = false;
        themePopup.isOpen = false;
        widgetsPopup.isOpen = false;
        notificationPopup.isOpen = false;
    }

    function toggleCalendar() {
        calendarPopup.isOpen = !calendarPopup.isOpen;
        controlCenterPopup.isOpen = false;
        mediaPopup.isOpen = false;
        themePopup.isOpen = false;
        widgetsPopup.isOpen = false;
        notificationPopup.isOpen = false;
    }

    function toggleMediaPopup() {
        mediaPopup.isOpen = !mediaPopup.isOpen;
        calendarPopup.isOpen = false;
        controlCenterPopup.isOpen = false;
        themePopup.isOpen = false;
        widgetsPopup.isOpen = false;
        notificationPopup.isOpen = false;
    }

    function toggleThemeSwitcher() {
        themePopup.isOpen = !themePopup.isOpen;
        controlCenterPopup.isOpen = false;
        calendarPopup.isOpen = false;
        mediaPopup.isOpen = false;
        widgetsPopup.isOpen = false;
        notificationPopup.isOpen = false;
    }

    function toggleWidgetsPopup() {
        widgetsPopup.isOpen = !widgetsPopup.isOpen;
        themePopup.isOpen = false;
        controlCenterPopup.isOpen = false;
        calendarPopup.isOpen = false;
        mediaPopup.isOpen = false;
        notificationPopup.isOpen = false;
    }

    function toggleNotificationPanel() {
        notificationPopup.isOpen = !notificationPopup.isOpen;
        widgetsPopup.isOpen = false;
        themePopup.isOpen = false;
        controlCenterPopup.isOpen = false;
        calendarPopup.isOpen = false;
        mediaPopup.isOpen = false;
    }

    function openWifiExtension() {
        controlCenterPopup.activeSubView = "wifi";
        controlCenterPopup.isOpen = true;
        calendarPopup.isOpen = false;
        mediaPopup.isOpen = false;
        themePopup.isOpen = false;
        widgetsPopup.isOpen = false;
        notificationPopup.isOpen = false;
        statsRef.scanWifi();
    }

    function closeAllPopups() {
        controlCenterPopup.isOpen = false;
        controlCenterPopup.activeSubView = "";
        calendarPopup.isOpen = false;
        mediaPopup.isOpen = false;
        themePopup.isOpen = false;
        widgetsPopup.isOpen = false;
        notificationPopup.isOpen = false;
    }

    // Dismiss backdrop when any popup is open
    MouseArea {
        anchors.fill: parent
        visible: calendarPopup.isOpen || mediaPopup.isOpen || controlCenterPopup.isOpen || themePopup.isOpen || widgetsPopup.isOpen || notificationPopup.isOpen
        onClicked: barWindow.closeAllPopups()
    }

    // ════════════════ OLED BLACK / LIQUID GLASS STADIUM BAR ════════════════
    Item {
        id: barRoot
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Theme.barHeight

        // Centered Dynamic Stadium Island
        Rectangle {
            id: dynamicIsland
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            height: Theme.barHeight
            implicitWidth: islandRow.implicitWidth + 28
            radius: Theme.islandRadius
            color: Theme.liquidGlassBg
            border.color: Theme.liquidGlassBorder
            border.width: 1

            // Specular Top Rim Reflection
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 1
                height: 1
                radius: Theme.islandRadius
                color: Theme.specularHighlight
            }

            Behavior on implicitWidth { 
                NumberAnimation { 
                    duration: Theme.animNormal
                    easing.type: Theme.easingType 
                } 
            }

            RowLayout {
                id: islandRow
                anchors.centerIn: parent
                spacing: 10

                // ── 1. APP LAUNCHER PILL BUTTON ──
                Rectangle {
                    height: 28
                    width: 28
                    radius: 14
                    color: launcherHover.containsMouse ? Theme.accentBg : Theme.liquidGlassPill
                    border.color: launcherHover.containsMouse ? Theme.borderHighlight : Theme.liquidGlassBorderSubtle
                    border.width: 1
                    scale: launcherHover.pressed ? 0.92 : (launcherHover.containsMouse ? 1.08 : 1.0)

                    Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰀻"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: launcherHover.containsMouse ? Theme.accent : Theme.textPrimary
                    }

                    MouseArea {
                        id: launcherHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (barWindow.launcher) {
                                barWindow.launcher.toggle();
                            } else {
                                Quickshell.execDetached(["quickshell", "ipc", "call", "launcher", "toggle"]);
                            }
                        }
                    }
                }

                // ── 2. CLOCK MODULE ({:%H:%M}) ──
                Rectangle {
                    height: 28
                    implicitWidth: timeLabel.implicitWidth + 14
                    radius: 14
                    color: timeHover.containsMouse ? Theme.liquidGlassPillHover : "transparent"
                    border.color: timeHover.containsMouse ? Theme.liquidGlassBorder : "transparent"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }

                    Text {
                        id: timeLabel
                        anchors.centerIn: parent
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Bold
                        color: Theme.textPrimary

                        Timer {
                            interval: 1000
                            running: true
                            repeat: true
                            triggeredOnStart: true
                            onTriggered: timeLabel.text = Qt.formatDateTime(new Date(), "HH:mm")
                        }
                    }

                    MouseArea {
                        id: timeHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: barWindow.toggleCalendar()
                    }
                }

                // ── 3. MPRIS PLAYER ({player_icon} {title} — {artist} - NO BEAT IN BAR) ──
                Item {
                    visible: barWindow.isPlayingMedia
                    implicitHeight: 28
                    implicitWidth: mediaInnerRow.implicitWidth + 14

                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: Theme.liquidGlassPill
                        border.color: Theme.borderHighlight
                        border.width: 1

                        RowLayout {
                            id: mediaInnerRow
                            anchors.centerIn: parent
                            spacing: 6

                            // Direct Play/Pause Click Handler (z: 10)
                            Rectangle {
                                width: 18
                                height: 18
                                radius: 9
                                color: playIconMouse.containsMouse ? Theme.accent : "transparent"
                                z: 10

                                Text {
                                    anchors.centerIn: parent
                                    text: (barWindow.activePlayer && barWindow.activePlayer.playbackState === MprisPlaybackState.Playing) ? "󰏤" : "󰐊"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 11
                                    color: playIconMouse.containsMouse ? "#000000" : Theme.accent
                                }

                                MouseArea {
                                    id: playIconMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (barWindow.activePlayer) {
                                            try { barWindow.activePlayer.togglePlaying(); } catch(e) {}
                                        }
                                        Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv play-pause || playerctl play-pause"]);
                                    }
                                }
                            }

                            // Track Title Pill (Opens MediaPopup)
                            Text {
                                text: {
                                    if (!barWindow.activePlayer) return "Media";
                                    var t = barWindow.activePlayer.trackTitle || "Media";
                                    var a = barWindow.activePlayer.trackArtist || "";
                                    return a ? (t + " — " + a) : t;
                                }
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                color: Theme.textPrimary
                                elide: Text.ElideRight
                                Layout.maximumWidth: 160
                                z: 10

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onClicked: function(mouse) {
                                        if (mouse.button === Qt.RightButton) {
                                            if (barWindow.activePlayer && typeof barWindow.activePlayer.next === "function") barWindow.activePlayer.next();
                                            Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv next || playerctl next"]);
                                        } else {
                                            barWindow.toggleMediaPopup();
                                        }
                                    }
                                    onWheel: function(wheel) {
                                        if (wheel.angleDelta.y > 0) {
                                            Quickshell.execDetached(["sh", "-c", "playerctl volume 0.05+"]);
                                        } else {
                                            Quickshell.execDetached(["sh", "-c", "playerctl volume 0.05-"]);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ── 4. NIRI WORKSPACES (6 persistent workspaces: focused: 󰮯, active: 󰊠, default: 󰊠) ──
                Rectangle {
                    height: 28
                    implicitWidth: wsRow.implicitWidth + 10
                    radius: 14
                    color: Theme.liquidGlassPill
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    RowLayout {
                        id: wsRow
                        anchors.centerIn: parent
                        spacing: 3

                        Repeater {
                            model: 6

                            Rectangle {
                                readonly property int wsIdx: index + 1
                                readonly property bool isActive: niri.activeWorkspaceIdx === wsIdx
                                readonly property bool isHovered: wsPillMouse.containsMouse

                                width: isActive ? 24 : 18
                                height: isActive ? 22 : 18
                                radius: isActive ? 11 : 9

                                color: isActive ? Theme.accentBg : (isHovered ? Theme.liquidGlassPillHover : "transparent")
                                border.color: isActive ? Theme.borderHighlight : "transparent"
                                border.width: isActive ? 1 : 0
                                scale: wsPillMouse.pressed ? 0.92 : 1.0

                                Behavior on width { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                                Behavior on height { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: parent.isActive ? "󰮯" : (parent.isHovered ? parent.wsIdx : "󰊠")
                                    font.family: Theme.fontMono
                                    font.pixelSize: parent.isActive ? 13 : 10
                                    color: parent.isActive ? Theme.accent : (parent.isHovered ? Theme.textPrimary : Theme.textMuted)
                                }

                                MouseArea {
                                    id: wsPillMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: niri.focusWorkspace(parent.wsIdx)
                                }
                            }
                        }
                    }
                }

                // ── 5. DYNAMIC ACTIVE WINDOW EXPANDER PILL ──
                Item {
                    visible: (niri.activeWindowTitle && niri.activeWindowTitle.length > 0) || (niri.activeWindowAppId && niri.activeWindowAppId.length > 0)
                    implicitHeight: 28
                    implicitWidth: Math.min(220, winPillRow.implicitWidth + 14)

                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: winMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1
                        scale: winMouse.pressed ? 0.96 : 1.0

                        Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                        RowLayout {
                            id: winPillRow
                            anchors.centerIn: parent
                            spacing: 5

                            Text {
                                text: "󰖲"
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                color: Theme.accent
                            }

                            Text {
                                text: niri.activeWindowTitle || niri.activeWindowAppId || ""
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                color: Theme.textPrimary
                                elide: Text.ElideRight
                                Layout.maximumWidth: 170
                            }
                        }

                        MouseArea {
                            id: winMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["niri", "msg", "action", "toggle-overview"])
                        }
                    }
                }

                // ── 5. PULSEAUDIO VOLUME ──
                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: volHover.containsMouse ? Theme.liquidGlassPillHover : "transparent"
                    border.color: volHover.containsMouse ? Theme.liquidGlassBorderSubtle : "transparent"
                    border.width: 1
                    scale: volHover.pressed ? 0.90 : (volHover.containsMouse ? 1.08 : 1.0)
                    Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: barWindow.statsRef.isMuted ? "󰝟" : (barWindow.statsRef.volume > 50 ? "󰕾" : "󰖀")
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: barWindow.statsRef.isMuted ? Theme.accentRed : (volHover.containsMouse ? Theme.accent : Theme.textPrimary)
                    }

                    MouseArea {
                        id: volHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: barWindow.statsRef.toggleMute()
                        onWheel: function(wheel) {
                            if (wheel.angleDelta.y > 0) {
                                barWindow.statsRef.setVolumePercent(barWindow.statsRef.volume + 5);
                            } else {
                                barWindow.statsRef.setVolumePercent(barWindow.statsRef.volume - 5);
                            }
                        }
                    }
                }

                // ── 6. NETWORK WI-FI ──
                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: wifiHover.containsMouse ? Theme.liquidGlassPillHover : "transparent"
                    border.color: wifiHover.containsMouse ? Theme.liquidGlassBorderSubtle : "transparent"
                    border.width: 1
                    scale: wifiHover.pressed ? 0.90 : (wifiHover.containsMouse ? 1.08 : 1.0)
                    Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: barWindow.statsRef.wifiConnected ? "󰖩" : (barWindow.statsRef.wifiEnabled ? "󰤯" : "󰖪")
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: barWindow.statsRef.wifiConnected ? Theme.accent : (wifiHover.containsMouse ? Theme.textPrimary : Theme.textMuted)
                    }

                    MouseArea {
                        id: wifiHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: barWindow.openWifiExtension()
                    }
                }

                // ── 7. BATTERY ──
                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: batHover.containsMouse ? Theme.liquidGlassPillHover : "transparent"
                    border.color: batHover.containsMouse ? Theme.liquidGlassBorderSubtle : "transparent"
                    border.width: 1
                    scale: batHover.pressed ? 0.90 : (batHover.containsMouse ? 1.08 : 1.0)
                    Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: barWindow.statsRef.isCharging ? "󰂄" : (barWindow.statsRef.batteryPercent > 80 ? "󰁹" : (barWindow.statsRef.batteryPercent > 40 ? "󰁾" : "󰁻"))
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: barWindow.statsRef.isCharging ? Theme.accentGreen : (barWindow.statsRef.batteryPercent <= 20 ? Theme.accentRed : Theme.textPrimary)
                    }

                    MouseArea {
                        id: batHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: barWindow.toggleControlCenter()
                    }
                }

                // ── 8. NOTIFICATION PANEL TRIGGER (󱅫 / 󰂚 / 󰂛) ──
                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: notificationPopup.isOpen ? Theme.accent : (bellHover.containsMouse ? Theme.liquidGlassPillHover : "transparent")
                    border.color: notificationPopup.isOpen ? Theme.accent : (bellHover.containsMouse ? Theme.liquidGlassBorderSubtle : "transparent")
                    border.width: 1
                    scale: bellHover.pressed ? 0.90 : (bellHover.containsMouse ? 1.08 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: barWindow.statsRef.dndActive ? "󰂛" : "󰂚"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: notificationPopup.isOpen ? "#000000" : (bellHover.containsMouse ? Theme.accent : Theme.textPrimary)
                    }

                    MouseArea {
                        id: bellHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: barWindow.toggleNotificationPanel()
                    }
                }

                // ── 9. SETTINGS & WIDGET STUDIO TRIGGER (󰒓) ──
                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: widgetsPopup.isOpen ? Theme.accent : (settingsHover.containsMouse ? Theme.liquidGlassPillHover : "transparent")
                    border.color: widgetsPopup.isOpen ? Theme.accent : (settingsHover.containsMouse ? Theme.liquidGlassBorderSubtle : "transparent")
                    border.width: 1
                    scale: settingsHover.pressed ? 0.90 : (settingsHover.containsMouse ? 1.08 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰒓"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: widgetsPopup.isOpen ? "#000000" : (settingsHover.containsMouse ? Theme.accent : Theme.textPrimary)
                    }

                    MouseArea {
                        id: settingsHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: barWindow.toggleWidgetsPopup()
                    }
                }

                // ── 10. THEME SWITCHER TRIGGER (󰏘) ──
                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: themePopup.isOpen ? Theme.accent : (themeHover.containsMouse ? Theme.liquidGlassPillHover : "transparent")
                    border.color: themePopup.isOpen ? Theme.accent : (themeHover.containsMouse ? Theme.liquidGlassBorderSubtle : "transparent")
                    border.width: 1
                    scale: themeHover.pressed ? 0.90 : (themeHover.containsMouse ? 1.08 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: "󰏘"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: themePopup.isOpen ? "#000000" : (themeHover.containsMouse ? Theme.accent : Theme.textPrimary)
                    }

                    MouseArea {
                        id: themeHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: barWindow.toggleThemeSwitcher()
                    }
                }
            }
        }
    }

    // ════════════════ POPUPS & PANELS ════════════════

    // 1. Calendar Popup
    CalendarPopup {
        id: calendarPopup
        property bool isOpen: false
        visible: opacity > 0
        opacity: isOpen ? 1.0 : 0.0
        scale: isOpen ? 1.0 : 0.94
        y: barRoot.height + 12 + (isOpen ? 0 : -10)
        anchors.horizontalCenter: parent.horizontalCenter

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingSpring } }
        Behavior on y { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
    }

    // 2. Media Popup
    MediaPopup {
        id: mediaPopup
        property bool isOpen: false
        visible: opacity > 0
        opacity: isOpen ? 1.0 : 0.0
        scale: isOpen ? 1.0 : 0.94
        y: barRoot.height + 12 + (isOpen ? 0 : -10)
        anchors.horizontalCenter: parent.horizontalCenter

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingSpring } }
        Behavior on y { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
    }

    // 3. Notification Panel
    NotificationPanel {
        id: notificationPopup
        property bool isOpen: false
        visible: opacity > 0
        opacity: isOpen ? 1.0 : 0.0
        scale: isOpen ? 1.0 : 0.94
        y: barRoot.height + 12 + (isOpen ? 0 : -10)
        stats: barWindow.statsRef
        anchors.horizontalCenter: parent.horizontalCenter

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingSpring } }
        Behavior on y { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
    }

    // 4. Shell Settings & Widgets Studio Popup
    SettingsPopup {
        id: widgetsPopup
        property bool isOpen: false
        visible: opacity > 0
        opacity: isOpen ? 1.0 : 0.0
        scale: isOpen ? 1.0 : 0.94
        y: barRoot.height + 12 + (isOpen ? 0 : -10)
        stats: barWindow.statsRef
        anchors.horizontalCenter: parent.horizontalCenter

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingSpring } }
        Behavior on y { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
    }

    // 5. Theme Switcher Popup
    ThemeSwitcher {
        id: themePopup
        property bool isOpen: false
        visible: opacity > 0
        opacity: isOpen ? 1.0 : 0.0
        scale: isOpen ? 1.0 : 0.94
        y: barRoot.height + 12 + (isOpen ? 0 : -10)
        anchors.horizontalCenter: parent.horizontalCenter

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingSpring } }
        Behavior on y { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
    }

    // 6. Control Center Popup
    ControlCenter {
        id: controlCenterPopup
        property bool isOpen: false
        visible: opacity > 0
        opacity: isOpen ? 1.0 : 0.0
        scale: isOpen ? 1.0 : 0.94
        y: barRoot.height + 12 + (isOpen ? 0 : -10)
        stats: barWindow.statsRef
        anchors.horizontalCenter: parent.horizontalCenter

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingSpring } }
        Behavior on y { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
    }
}
