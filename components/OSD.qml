import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: root

    required property var stats

    property bool isVisible: false
    property string osdType: "volume"

    property int lastVolume: stats.volume
    property int lastBrightness: stats.brightness
    property bool lastMute: stats.isMuted
    property bool isInitialized: false

    function showOsd(type) {
        if (!isInitialized) return;
        osdType = type;
        isVisible = true;
        hideTimer.restart();
    }

    Timer {
        id: initTimer
        interval: 1000
        running: true
        repeat: false
        onTriggered: isInitialized = true
    }

    Connections {
        target: stats
        function onVolumeChanged() {
            if (isInitialized && stats.volume !== lastVolume) {
                lastVolume = stats.volume;
                root.showOsd("volume");
            }
        }
        function onIsMutedChanged() {
            if (isInitialized && stats.isMuted !== lastMute) {
                lastMute = stats.isMuted;
                root.showOsd("volume");
            }
        }
        function onBrightnessChanged() {
            if (isInitialized && stats.brightness !== lastBrightness) {
                lastBrightness = stats.brightness;
                root.showOsd("brightness");
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 1800
        onTriggered: root.isVisible = false
    }

    visible: isVisible
    color: "transparent"

    anchors {
        bottom: true
    }

    margins {
        bottom: 60
    }

    implicitWidth: 280
    implicitHeight: 56

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // Outer Liquid Glass Container
    Rectangle {
        anchors.centerIn: parent
        width: 270
        height: 48
        radius: Theme.islandRadius
        color: Theme.liquidGlassBgElevated
        opacity: root.isVisible ? 1.0 : 0.0
        scale: root.isVisible ? 1.0 : 0.92
        border.color: Theme.liquidGlassBorder
        border.width: 1

        Behavior on opacity { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingSpring } }

        // Top Specular Highlight Edge
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            height: 1
            radius: Theme.islandRadius
            color: Theme.specularHighlight
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            // Icon
            Text {
                text: {
                    if (root.osdType === "brightness") return "󰃠";
                    if (root.stats.isMuted) return "󰝟";
                    if (root.stats.volume > 50) return "󰕾";
                    return "󰖀";
                }
                font.family: Theme.fontMono
                font.pixelSize: 18
                color: root.osdType === "brightness" ? Theme.accentYellow : (root.stats.isMuted ? Theme.accentRed : Theme.accent)
            }

            // Progress Bar
            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color: Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorderSubtle
                border.width: 1
                clip: true

                Rectangle {
                    height: parent.height
                    width: parent.width * ((root.osdType === "brightness" ? root.stats.brightness : (root.stats.isMuted ? 0 : root.stats.volume)) / 100.0)
                    radius: 3
                    color: root.osdType === "brightness" ? Theme.accentYellow : (root.stats.isMuted ? Theme.accentRed : Theme.accent)
                    Behavior on width { NumberAnimation { duration: 90 } }
                }
            }

            // Percentage Text
            Text {
                text: root.stats.isMuted && root.osdType === "volume" ? "Muted" : (root.osdType === "brightness" ? root.stats.brightness + "%" : root.stats.volume + "%")
                font.family: Theme.fontFamily
                font.pixelSize: 11
                font.weight: Font.Bold
                color: Theme.textPrimary
            }
        }
    }
}
