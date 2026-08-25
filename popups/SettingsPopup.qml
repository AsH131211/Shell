import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
import "../components"

Rectangle {
    id: root

    required property SystemStatsService stats

    width: 640
    height: 520
    color: Theme.liquidGlassBgElevated
    radius: Theme.popupRadius
    border.color: Theme.liquidGlassBorder
    border.width: 1
    clip: true

    property string currentCategory: "wallpapers" // "wallpapers", "widgets", "themes", "windows", "system"

    // Top Specular Highlight Edge
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 1
        height: 1
        radius: Theme.popupRadius
        color: Theme.specularHighlight
    }

    // ── Reactive Widget Configuration State ──
    property var localEnabledWidgets: ({
        "clock_weather": true,
        "live_beat": true,
        "media_player": true,
        "system_monitor": true,
        "network_hub": false,
        "quick_tools": true,
        "analog_clock": false,
        "focus_quote": false
    })

    function isWidgetActive(wId) {
        return !!localEnabledWidgets[wId];
    }

    function toggleWidget(wId) {
        var copy = Object.assign({}, localEnabledWidgets);
        copy[wId] = !copy[wId];
        localEnabledWidgets = copy;
        var jsonStr = JSON.stringify(localEnabledWidgets);
        Quickshell.execDetached(["sh", "-c", "echo '" + jsonStr + "' > ~/.config/quickshell/widgets_config.json"]);
        Quickshell.execDetached(["quickshell", "ipc", "call", "widgets", "reload"]);
    }

    Process {
        id: widgetCfgLoader
        command: ["cat", "/home/ash/.config/quickshell/widgets_config.json"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var parsed = JSON.parse(text);
                    if (parsed && typeof parsed === "object") {
                        root.localEnabledWidgets = Object.assign({}, root.localEnabledWidgets, parsed);
                    }
                } catch(e) {}
            }
        }
    }

    // ── Wallpaper Scanner Engine ──
    property var wallpapersList: []
    property string activeWpPath: ""

    function scanWallpapers() {
        wpScanner.running = true;
    }

    function applyWallpaper(path) {
        if (!path) return;
        activeWpPath = path;
        Quickshell.execDetached(["python3", "/home/ash/.config/quickshell/scripts/set_wallpaper.py", path]);
    }

    Process {
        id: wpScanner
        command: ["python3", "/home/ash/.config/quickshell/scripts/list_wallpapers.py"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var parsed = JSON.parse(text);
                    if (parsed && Array.isArray(parsed)) {
                        root.wallpapersList = parsed;
                    }
                } catch(e) {}
            }
        }
    }

    // ── Window Borders State ──
    property bool squaredBordersActive: true

    function toggleSquaredBorders() {
        squaredBordersActive = !squaredBordersActive;
        var arg = squaredBordersActive ? "on" : "off";
        Quickshell.execDetached(["python3", "/home/ash/.config/quickshell/scripts/toggle_borders.py", arg]);
    }

    Process {
        id: borderStateLoader
        command: ["cat", "/home/ash/.config/quickshell/borders_config.json"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var parsed = JSON.parse(text);
                    if (parsed && typeof parsed.squared_borders === "boolean") {
                        root.squaredBordersActive = parsed.squared_borders;
                    }
                } catch(e) {}
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ════════════════ LEFT SIDEBAR ════════════════
        Rectangle {
            Layout.fillHeight: true
            width: 190
            color: Qt.rgba(0, 0, 0, 0.35)
            border.color: Theme.liquidGlassBorderSubtle
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 6

                // App Branding Header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Layout.bottomMargin: 8

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 14
                        color: Theme.accentBg
                        border.color: Theme.borderHighlight
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "󰒓"
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                            color: Theme.accent
                        }
                    }

                    ColumnLayout {
                        spacing: 1
                        Text { text: "Settings"; font.family: Theme.fontFamily; font.pixelSize: 14; font.weight: Font.Bold; color: Theme.textPrimary }
                        Text { text: "Control Center"; font.family: Theme.fontFamily; font.pixelSize: 10; color: Theme.textMuted }
                    }
                }

                // Sidebar Navigation List
                Repeater {
                    model: [
                        { id: "wallpapers", name: "Wallpapers", icon: "󰸉" },
                        { id: "widgets", name: "Desktop Widgets", icon: "󰥔" },
                        { id: "themes", name: "Themes & Colors", icon: "󰏘" },
                        { id: "windows", name: "Window Borders", icon: "󰖲" },
                        { id: "system", name: "System & Power", icon: "󰒓" }
                    ]

                    Rectangle {
                        Layout.fillWidth: true
                        height: 38
                        radius: Theme.pillRadius
                        color: root.currentCategory === modelData.id ? Theme.accentBg : (sideMouse.containsMouse ? Theme.liquidGlassPillHover : "transparent")
                        border.color: root.currentCategory === modelData.id ? Theme.borderHighlight : "transparent"
                        border.width: 1
                        scale: sideMouse.pressed ? 0.96 : 1.0

                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 8

                            Text {
                                text: modelData.icon
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                                color: root.currentCategory === modelData.id ? Theme.accent : Theme.textSecondary
                            }

                            Text {
                                text: modelData.name
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: root.currentCategory === modelData.id ? Font.Bold : Font.Medium
                                color: root.currentCategory === modelData.id ? Theme.accent : Theme.textPrimary
                                Layout.fillWidth: true
                            }
                        }

                        MouseArea {
                            id: sideMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.currentCategory = modelData.id
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                // Quick Close Button
                Rectangle {
                    Layout.fillWidth: true
                    height: 32
                    radius: 16
                    color: closeMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                    border.color: Theme.liquidGlassBorderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "󰅖"; font.family: Theme.fontMono; font.pixelSize: 11; color: Theme.textSecondary }
                        Text { text: "Done"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.DemiBold; color: Theme.textSecondary }
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.visible = false
                    }
                }
            }
        }

        // ════════════════ RIGHT CONTENT PANE ════════════════
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                // ── CATEGORY 1: WALLPAPERS GALLERY & ADDER ──
                ColumnLayout {
                    visible: root.currentCategory === "wallpapers"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Rectangle {
                            Layout.fillWidth: true
                            height: 32
                            radius: 16
                            color: Theme.liquidGlassPill
                            border.color: Theme.liquidGlassBorderSubtle
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 6

                                Text { text: "󰉍"; font.family: Theme.fontMono; font.pixelSize: 12; color: Theme.accent }
                                Text {
                                    text: "~/Downloads/wallpapers (" + root.wallpapersList.length + " wallpapers available)"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    color: Theme.textPrimary
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        Rectangle {
                            width: 32
                            height: 32
                            radius: 16
                            color: refMouse.containsMouse ? Theme.accent : Theme.liquidGlassPill
                            border.color: Theme.liquidGlassBorderSubtle
                            border.width: 1
                            scale: refMouse.pressed ? 0.92 : 1.0

                            Text {
                                anchors.centerIn: parent
                                text: "󰑐"
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                                color: refMouse.containsMouse ? "#000000" : Theme.textPrimary
                            }

                            MouseArea {
                                id: refMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.scanWallpapers()
                            }
                        }
                    }

                    // Wallpaper Grid
                    GridView {
                        id: wpGrid
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        cellWidth: 210
                        cellHeight: 130
                        clip: true

                        model: root.wallpapersList

                        delegate: Rectangle {
                            width: 200
                            height: 120
                            radius: Theme.pillRadius
                            color: Theme.liquidGlassPill
                            border.color: (root.activeWpPath === modelData.path) ? Theme.accent : (wpCardMouse.containsMouse ? Theme.borderHighlight : Theme.liquidGlassBorderSubtle)
                            border.width: (root.activeWpPath === modelData.path) ? 2 : 1
                            clip: true
                            scale: wpCardMouse.pressed ? 0.96 : (wpCardMouse.containsMouse ? 1.02 : 1.0)

                            Behavior on scale { NumberAnimation { duration: Theme.animFast } }
                            Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                            Image {
                                anchors.fill: parent
                                source: "file://" + modelData.path
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                opacity: 0.85
                            }

                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.right: parent.right
                                height: 34
                                color: Qt.rgba(0, 0, 0, 0.78)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    spacing: 6

                                    Text {
                                        text: modelData.name
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        font.weight: Font.DemiBold
                                        color: "#ffffff"
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Rectangle {
                                        width: 18
                                        height: 18
                                        radius: 9
                                        color: wpCardMouse.containsMouse ? Theme.accent : Qt.rgba(255, 255, 255, 0.2)

                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰄬"
                                            font.family: Theme.fontMono
                                            font.pixelSize: 9
                                            color: wpCardMouse.containsMouse ? "#000000" : "#ffffff"
                                        }
                                    }
                                }
                            }

                            MouseArea {
                                id: wpCardMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.applyWallpaper(modelData.path)
                            }
                        }
                    }

                    // Custom Wallpaper Path Adder
                    Rectangle {
                        Layout.fillWidth: true
                        height: 38
                        radius: 19
                        color: Theme.liquidGlassPill
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 6
                            spacing: 8

                            Text { text: "󰄬"; font.family: Theme.fontMono; font.pixelSize: 12; color: Theme.accent }

                            TextInput {
                                id: pathInput
                                Layout.fillWidth: true
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                color: Theme.textPrimary
                                clip: true
                                selectByMouse: true

                                Text {
                                    anchors.fill: parent
                                    visible: !pathInput.text && !pathInput.activeFocus
                                    text: "Paste wallpaper path & press Enter..."
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    color: Theme.textMuted
                                }

                                Keys.onReturnPressed: {
                                    if (pathInput.text.trim().length > 0) {
                                        root.applyWallpaper(pathInput.text.trim());
                                        pathInput.text = "";
                                    }
                                }
                            }

                            Rectangle {
                                height: 26
                                implicitWidth: addBtnText.implicitWidth + 14
                                radius: 13
                                color: addMouse.containsMouse ? Theme.accent : Theme.liquidGlassPillHover
                                scale: addMouse.pressed ? 0.94 : 1.0

                                Text {
                                    id: addBtnText
                                    anchors.centerIn: parent
                                    text: "Apply"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                    color: addMouse.containsMouse ? "#000000" : Theme.textPrimary
                                }

                                MouseArea {
                                    id: addMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (pathInput.text.trim().length > 0) {
                                            root.applyWallpaper(pathInput.text.trim());
                                            pathInput.text = "";
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ── CATEGORY 2: DESKTOP WIDGETS MANAGER ──
                ColumnLayout {
                    visible: root.currentCategory === "widgets"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 8

                    ListView {
                        id: widgetList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 6
                        clip: true

                        model: [
                            { id: "clock_weather", name: "Clock & Weather Capsule", icon: "󰥔", desc: "Fluid time, date, greeting & ambient weather" },
                            { id: "live_beat", name: "Live Audio Beat Spectrum", icon: "󰎈", desc: "Pure 36-band dancing spectrum with vertical gradient" },
                            { id: "media_player", name: "Liquid Media Player", icon: "󰝚", desc: "Spinning vinyl, track details & reliable playback controls" },
                            { id: "system_monitor", name: "System Activity Bento", icon: "󰍛", desc: "CPU, Memory, and Disk storage progress meters" },
                            { id: "network_hub", name: "Network & Connectivity", icon: "󰤨", desc: "Wi-Fi link, signal quality & Bluetooth status" },
                            { id: "quick_tools", name: "Quick Actions Hub", icon: "󰒓", desc: "Battery pill & shortcuts for Night Light, Lock, Overview" },
                            { id: "analog_clock", name: "Minimal Bauhaus Clock", icon: "󱑎", desc: "Geometric analog clock with rotating hands" },
                            { id: "focus_quote", name: "Daily Focus & Quote", icon: "󰐑", desc: "Minimalist inspirational thought & focus badge" }
                        ]

                        delegate: Rectangle {
                            width: widgetList.width
                            height: 48
                            radius: Theme.pillRadius
                            color: itemMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                            border.color: root.isWidgetActive(modelData.id) ? Theme.accentGlow : Theme.liquidGlassBorderSubtle
                            border.width: 1
                            scale: itemMouse.pressed ? 0.98 : 1.0

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 10

                                Text {
                                    text: modelData.icon
                                    font.family: Theme.fontMono
                                    font.pixelSize: 18
                                    color: root.isWidgetActive(modelData.id) ? Theme.accent : Theme.textMuted
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1

                                    Text {
                                        text: modelData.name
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                        color: Theme.textPrimary
                                    }

                                    Text {
                                        text: modelData.desc
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 9
                                        color: Theme.textMuted
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }

                                Rectangle {
                                    width: 38
                                    height: 22
                                    radius: 11
                                    color: root.isWidgetActive(modelData.id) ? Theme.accent : Theme.bgDark
                                    border.color: Theme.liquidGlassBorderSubtle
                                    border.width: 1

                                    Rectangle {
                                        width: 16
                                        height: 16
                                        radius: 8
                                        color: root.isWidgetActive(modelData.id) ? "#000000" : Theme.textMuted
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: root.isWidgetActive(modelData.id) ? 19 : 3
                                        Behavior on x { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                                    }
                                }
                            }

                            MouseArea {
                                id: itemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.toggleWidget(modelData.id)
                            }
                        }
                    }
                }

                // ── CATEGORY 3: THEMES & COLORS ──
                ColumnLayout {
                    visible: root.currentCategory === "themes"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    Text { text: "Select Color Palette"; font.family: Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Bold; color: Theme.textPrimary }

                    GridView {
                        id: themeGrid
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        cellWidth: 210
                        cellHeight: 70
                        clip: true

                        model: Theme.themes

                        delegate: Rectangle {
                            width: 200
                            height: 60
                            radius: Theme.pillRadius
                            color: Theme.activeThemeIndex === index ? Theme.accentBg : (thMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill)
                            border.color: Theme.activeThemeIndex === index ? Theme.accent : Theme.liquidGlassBorderSubtle
                            border.width: Theme.activeThemeIndex === index ? 2 : 1
                            scale: thMouse.pressed ? 0.96 : 1.0

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 10

                                Rectangle {
                                    width: 28
                                    height: 28
                                    radius: 14
                                    color: modelData.accent
                                    border.color: "#33ffffff"
                                    border.width: 1
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text { text: modelData.name; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Bold; color: Theme.textPrimary }
                                    Text { text: modelData.category; font.family: Theme.fontFamily; font.pixelSize: 9; color: Theme.textMuted }
                                }
                            }

                            MouseArea {
                                id: thMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Theme.setTheme(index)
                            }
                        }
                    }
                }

                // ── CATEGORY 4: THEME-SYNCED SQUARED WINDOW BORDERS ──
                ColumnLayout {
                    visible: root.currentCategory === "windows"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 12

                    Text { text: "Window Border Aesthetics"; font.family: Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Bold; color: Theme.textPrimary }

                    // Squared Window Borders Toggle Card
                    Rectangle {
                        Layout.fillWidth: true
                        height: 72
                        radius: Theme.pillRadius
                        color: Theme.liquidGlassPill
                        border.color: root.squaredBordersActive ? Theme.accentGlow : Theme.liquidGlassBorderSubtle
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12

                            Rectangle {
                                width: 36
                                height: 36
                                radius: root.squaredBordersActive ? 0 : 8
                                color: Theme.accentBg
                                border.color: Theme.accent
                                border.width: 2

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰖲"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 16
                                    color: Theme.accent
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: "Theme-Synced Squared Window Borders"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                    color: Theme.textPrimary
                                }

                                Text {
                                    text: "Sharp 90° rectangular geometry synced with active theme accent"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    color: Theme.textMuted
                                }
                            }

                            Rectangle {
                                width: 44
                                height: 24
                                radius: 12
                                color: root.squaredBordersActive ? Theme.accent : Theme.bgDark
                                border.color: Theme.liquidGlassBorderSubtle
                                border.width: 1

                                Rectangle {
                                    width: 18
                                    height: 18
                                    radius: root.squaredBordersActive ? 2 : 9
                                    color: root.squaredBordersActive ? "#000000" : Theme.textMuted
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: root.squaredBordersActive ? 23 : 3
                                    Behavior on x { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleSquaredBorders()
                        }
                    }

                    // Border Accent Color Preview
                    Rectangle {
                        Layout.fillWidth: true
                        height: 52
                        radius: Theme.pillRadius
                        color: Theme.liquidGlassPill
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 12

                            Text { text: "Active Border Color:"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.Medium; color: Theme.textSecondary }

                            Rectangle {
                                width: 22
                                height: 22
                                radius: root.squaredBordersActive ? 0 : 4
                                color: Theme.accent
                                border.color: "#ffffff"
                                border.width: 1
                            }

                            Text { text: Theme.accent.toString(); font.family: Theme.fontMono; font.pixelSize: 11; font.weight: Font.Bold; color: Theme.accent; Layout.fillWidth: true }
                        }
                    }
                }

                // ── CATEGORY 5: SYSTEM & POWER CONTROLS ──
                ColumnLayout {
                    visible: root.currentCategory === "system"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        height: 56
                        radius: Theme.pillRadius
                        color: Theme.liquidGlassPill
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 12

                            Text { text: "󰖔"; font.family: Theme.fontMono; font.pixelSize: 18; color: root.stats.nightLightActive ? Theme.accent : Theme.textMuted }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text { text: "Night Light Warm Filter"; font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.Bold; color: Theme.textPrimary }
                                Text { text: "Reduces blue light spectrum for late evening comfort"; font.family: Theme.fontFamily; font.pixelSize: 10; color: Theme.textMuted }
                            }

                            Rectangle {
                                width: 38
                                height: 22
                                radius: 11
                                color: root.stats.nightLightActive ? Theme.accent : Theme.bgDark
                                border.color: Theme.liquidGlassBorderSubtle
                                border.width: 1

                                Rectangle {
                                    width: 16
                                    height: 16
                                    radius: 8
                                    color: root.stats.nightLightActive ? "#000000" : Theme.textMuted
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: root.stats.nightLightActive ? 19 : 3
                                    Behavior on x { NumberAnimation { duration: Theme.animFast } }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.stats.toggleNightLight()
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 56
                        radius: Theme.pillRadius
                        color: Theme.liquidGlassPill
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 12

                            Text { text: root.stats.dndActive ? "󰂛" : "󰂚"; font.family: Theme.fontMono; font.pixelSize: 18; color: root.stats.dndActive ? Theme.accentRed : Theme.textMuted }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text { text: "Do Not Disturb (DND)"; font.family: Theme.fontFamily; font.pixelSize: 12; font.weight: Font.Bold; color: Theme.textPrimary }
                                Text { text: "Silences popups and notification banners"; font.family: Theme.fontFamily; font.pixelSize: 10; color: Theme.textMuted }
                            }

                            Rectangle {
                                width: 38
                                height: 22
                                radius: 11
                                color: root.stats.dndActive ? Theme.accentRed : Theme.bgDark
                                border.color: Theme.liquidGlassBorderSubtle
                                border.width: 1

                            Rectangle {
                                width: 16
                                height: 16
                                radius: 8
                                color: root.stats.dndActive ? "#ffffff" : Theme.textMuted
                                anchors.verticalCenter: parent.verticalCenter
                                x: root.stats.dndActive ? 19 : 3
                                Behavior on x { NumberAnimation { duration: Theme.animFast } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.stats.toggleDnd()
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        height: 42
                        radius: Theme.pillRadius
                        color: restartMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1
                        scale: restartMouse.pressed ? 0.96 : 1.0

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6
                            Text { text: "󰑐"; font.family: Theme.fontMono; font.pixelSize: 13; color: Theme.accent }
                            Text { text: "Restart Quickshell"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.DemiBold; color: Theme.textPrimary }
                        }

                        MouseArea {
                            id: restartMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["sh", "-c", "killall quickshell; sleep 0.2; quickshell &"])
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 42
                        radius: Theme.pillRadius
                        color: lockMouse.containsMouse ? Theme.accentRed : Theme.liquidGlassPill
                        border.color: Theme.liquidGlassBorderSubtle
                        border.width: 1
                        scale: lockMouse.pressed ? 0.96 : 1.0

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6
                            Text { text: "󰌾"; font.family: Theme.fontMono; font.pixelSize: 13; color: lockMouse.containsMouse ? "#ffffff" : Theme.accentRed }
                            Text { text: "Lock Screen"; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.DemiBold; color: lockMouse.containsMouse ? "#ffffff" : Theme.textPrimary }
                        }

                        MouseArea {
                            id: lockMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.stats.lockScreen()
                        }
                    }
                }
            }
        }
    }
}
}
