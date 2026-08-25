import QtQuick
import QtQuick.Layouts
import ".."

Rectangle {
    id: root

    property string selectedCategory: "All"
    readonly property var filteredThemes: {
        var res = [];
        for (var i = 0; i < Theme.themes.length; i++) {
            var t = Theme.themes[i];
            if (selectedCategory === "All" || (t.category && t.category.toLowerCase() === selectedCategory.toLowerCase())) {
                res.push({
                    originalIndex: i,
                    theme: t
                });
            }
        }
        return res;
    }

    width: 430
    height: 530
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
        anchors.margins: 18
        spacing: 14

        // Header: Title, Sync Wallpaper Button & Active Theme Pill
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "󰏘 Theme Studio"
                font.family: Theme.fontFamily
                font.pixelSize: 15
                font.weight: Font.Bold
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            // Sync with Wallpaper (Matugen) Button
            Rectangle {
                height: 26
                implicitWidth: syncBtnText.implicitWidth + 20
                radius: 13
                color: syncMouse.containsMouse ? Theme.accent : Theme.liquidGlassPill
                border.color: syncMouse.containsMouse ? Theme.accent : Theme.liquidGlassBorder
                border.width: 1
                scale: syncMouse.pressed ? 0.94 : 1.0

                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 5

                    Text {
                        text: "󰸉"
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        color: syncMouse.containsMouse ? "#000000" : Theme.accent
                    }

                    Text {
                        id: syncBtnText
                        text: "Sync Wallpaper"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: syncMouse.containsMouse ? "#000000" : Theme.textPrimary
                    }
                }

                MouseArea {
                    id: syncMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Theme.syncMatugen()
                }
            }

            Rectangle {
                height: 26
                implicitWidth: themeNameBadge.implicitWidth + 16
                radius: 13
                color: Theme.accentBg
                border.color: Theme.borderHighlight
                border.width: 1

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        text: "󰄬"
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        color: Theme.accent
                    }

                    Text {
                        id: themeNameBadge
                        text: Theme.activeTheme.name
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: Theme.accent
                    }
                }
            }
        }

        // ── Category Filter Tabs ──
        Rectangle {
            Layout.fillWidth: true
            height: 38
            radius: Theme.pillRadius
            color: Theme.liquidGlassPill
            border.color: Theme.liquidGlassBorderSubtle
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                Repeater {
                    model: ["All", "Matugen", "Minimal", "Modern", "Classic"]

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.pillRadius - 2
                        color: root.selectedCategory === modelData ? Theme.accent : (catMouse.containsMouse ? Theme.liquidGlassPillHover : "transparent")
                        scale: catMouse.pressed ? 0.95 : 1.0

                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                        Text {
                            anchors.centerIn: parent
                            text: modelData === "Matugen" ? "󰸉 Matugen" : modelData
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: root.selectedCategory === modelData ? Font.Bold : Font.Medium
                            color: root.selectedCategory === modelData ? "#000000" : (catMouse.containsMouse ? Theme.textPrimary : Theme.textSecondary)
                        }

                        MouseArea {
                            id: catMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectedCategory = modelData
                        }
                    }
                }
            }
        }

        // ── 2-Column Grid of Theme Cards ──
        GridView {
            id: themeGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            cellWidth: width / 2
            cellHeight: 94
            clip: true
            model: root.filteredThemes

            delegate: Item {
                width: themeGrid.cellWidth
                height: themeGrid.cellHeight

                readonly property var itemData: modelData.theme
                readonly property int origIdx: modelData.originalIndex
                readonly property bool isActive: Theme.activeThemeIndex === origIdx

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.pillRadius
                    color: isActive ? Theme.accentBg : (cardMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill)
                    border.color: isActive ? Theme.borderHighlight : (cardMouse.containsMouse ? Theme.liquidGlassBorder : "transparent")
                    border.width: 1
                    scale: cardMouse.pressed ? 0.95 : (cardMouse.containsMouse ? 1.02 : 1.0)

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingType } }
                    Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                    // Accent Gradient Top Strip
                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 6
                        height: 3
                        radius: 1.5
                        color: itemData.accent
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.topMargin: 12
                        anchors.bottomMargin: 8
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 4

                        // Theme Name & Checkmark
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Text {
                                text: itemData.name
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: isActive ? Font.Bold : Font.DemiBold
                                color: isActive ? Theme.accent : Theme.textPrimary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: isActive
                                text: "󰄬"
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                color: Theme.accent
                            }
                        }

                        // Category Tag
                        Text {
                            text: itemData.category || "Style"
                            font.family: Theme.fontFamily
                            font.pixelSize: 9
                            color: Theme.textMuted
                        }

                        // 4-Color Swatch Circles
                        Row {
                            spacing: 4
                            Layout.alignment: Qt.AlignLeft

                            Rectangle { width: 12; height: 12; radius: 6; color: itemData.bgDark; border.color: "#30ffffff"; border.width: 1 }
                            Rectangle { width: 12; height: 12; radius: 6; color: itemData.accent }
                            Rectangle { width: 12; height: 12; radius: 6; color: itemData.accentGreen }
                            Rectangle { width: 12; height: 12; radius: 6; color: itemData.accentPurple || itemData.accentGradient }
                        }
                    }

                    MouseArea {
                        id: cardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.setTheme(origIdx)
                    }
                }
            }
        }

        // ── Footer: Quick Tip ──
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
                text: "Press Mod+T to cycle through themes"
                font.family: Theme.fontFamily
                font.pixelSize: 10
                color: Theme.textMuted
                Layout.fillWidth: true
            }
        }
    }
}
