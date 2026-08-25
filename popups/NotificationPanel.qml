import QtQuick
import QtQuick.Layouts
import Quickshell
import ".."
import "../components"

Rectangle {
    id: root

    required property SystemStatsService stats

    width: 380
    height: 460
    color: Theme.liquidGlassBgElevated
    radius: Theme.popupRadius
    border.color: Theme.liquidGlassBorder
    border.width: 1
    clip: true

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
        anchors.margins: 16
        spacing: 12

        // Header: Notifications Title + DND & SwayNC button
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
                    text: root.stats.dndActive ? "󰂛" : "󰂚"
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    color: Theme.accent
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: "Notifications"
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                }

                Text {
                    text: root.stats.dndActive ? "Do Not Disturb Active" : "All notifications allowed"
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: root.stats.dndActive ? Theme.accentRed : Theme.textMuted
                }
            }

            // DND Toggle Pill
            Rectangle {
                height: 26
                implicitWidth: dndText.implicitWidth + 16
                radius: 13
                color: root.stats.dndActive ? Theme.accentRed : (dndMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill)
                border.color: root.stats.dndActive ? Theme.accentRed : Theme.liquidGlassBorder
                border.width: 1
                scale: dndMouse.pressed ? 0.94 : 1.0

                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        text: root.stats.dndActive ? "󰂛" : "󰂚"
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        color: root.stats.dndActive ? "#ffffff" : Theme.textPrimary
                    }

                    Text {
                        id: dndText
                        text: root.stats.dndActive ? "Silent" : "DND"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        color: root.stats.dndActive ? "#ffffff" : Theme.textPrimary
                    }
                }

                MouseArea {
                    id: dndMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.stats.toggleDnd()
                }
            }

            // Full SwayNC Center Trigger
            Rectangle {
                width: 26
                height: 26
                radius: 13
                color: ncMouse.containsMouse ? Theme.accent : Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorder
                border.width: 1
                scale: ncMouse.pressed ? 0.94 : 1.0

                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                Text {
                    anchors.centerIn: parent
                    text: "󰅂"
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    color: ncMouse.containsMouse ? "#000000" : Theme.textSecondary
                }

                MouseArea {
                    id: ncMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["swaync-client", "-t", "-sw"])
                }
            }
        }

        // Notification List / Empty State
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.pillRadius
            color: Theme.liquidGlassPill
            border.color: Theme.liquidGlassBorderSubtle
            border.width: 1

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    width: 48
                    height: 48
                    radius: 24
                    color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.12)
                    Layout.alignment: Qt.AlignHCenter

                    Text {
                        anchors.centerIn: parent
                        text: "󱅫"
                        font.family: Theme.fontMono
                        font.pixelSize: 22
                        color: Theme.accent
                    }
                }

                Text {
                    text: "No New Notifications"
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: Theme.textPrimary
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "You're all caught up for today"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    color: Theme.textMuted
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // Footer Actions
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                height: 32
                radius: 16
                color: clearMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorderSubtle
                border.width: 1
                scale: clearMouse.pressed ? 0.96 : 1.0

                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        text: "󰎟"
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        color: Theme.textSecondary
                    }
                    Text {
                        text: "Clear All Notifications"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: Theme.textSecondary
                    }
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["swaync-client", "-C"])
                }
            }
        }
    }
}
