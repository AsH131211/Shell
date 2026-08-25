import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."

Rectangle {
    id: root

    property var desktopWidgetsRef: null

    width: 380
    height: 480
    color: Theme.liquidGlassBgElevated
    radius: Theme.popupRadius
    border.color: Theme.liquidGlassBorder
    border.width: 1
    clip: true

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
        if (root.desktopWidgetsRef && root.desktopWidgetsRef.isWidgetActive) {
            return root.desktopWidgetsRef.isWidgetActive(wId);
        }
        return !!localEnabledWidgets[wId];
    }

    function toggleWidget(wId) {
        if (root.desktopWidgetsRef && root.desktopWidgetsRef.toggleWidget) {
            root.desktopWidgetsRef.toggleWidget(wId);
        }
        var copy = Object.assign({}, localEnabledWidgets);
        copy[wId] = !copy[wId];
        localEnabledWidgets = copy;
        var jsonStr = JSON.stringify(localEnabledWidgets);
        Quickshell.execDetached(["sh", "-c", "echo '" + jsonStr + "' > ~/.config/quickshell/widgets_config.json"]);
    }

    Process {
        id: cfgLoader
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

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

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
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: "Widget Studio"
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                }

                Text {
                    text: "Toggle and arrange desktop widgets"
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.textMuted
                }
            }
        }

        // Widget List
        ListView {
            id: widgetList
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 6
            clip: true

            model: [
                { id: "clock_weather", name: "Clock & Weather", icon: "󰥔", desc: "Fluid time, date, greeting & ambient weather" },
                { id: "live_beat", name: "Live Audio Beat", icon: "󰎈", desc: "Pure real-time 28-band single-color spectrum" },
                { id: "media_player", name: "Liquid Media Player", icon: "󰝚", desc: "Spinning vinyl, track details & playback controls" },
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

                Behavior on scale { NumberAnimation { duration: Theme.animFast } }
                Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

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

                    // Toggle Switch Pill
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

        // Footer
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Text {
                text: "󰌌"
                font.family: Theme.fontMono
                font.pixelSize: 12
                color: Theme.textMuted
            }

            Text {
                text: "Drag widgets on desktop to rearrange"
                font.family: Theme.fontFamily
                font.pixelSize: 10
                color: Theme.textMuted
                Layout.fillWidth: true
            }
        }
    }
}
