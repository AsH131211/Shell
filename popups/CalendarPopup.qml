import QtQuick
import QtQuick.Layouts
import ".."

Rectangle {
    id: root

    property var currentDate: new Date()
    property int displayYear: currentDate.getFullYear()
    property int displayMonth: currentDate.getMonth()

    width: 326
    height: 346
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

        // Header: Month, Year & Nav buttons
        RowLayout {
            Layout.fillWidth: true

            Text {
                text: Qt.formatDateTime(new Date(root.displayYear, root.displayMonth, 1), "MMMM yyyy")
                font.family: Theme.fontFamily
                font.pixelSize: 15
                font.weight: Font.Bold
                color: Theme.textPrimary
                Layout.fillWidth: true
            }

            Rectangle {
                width: 28
                height: 28
                radius: 14
                color: prevMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorderSubtle
                border.width: 1
                scale: prevMouse.pressed ? 0.92 : 1.0

                Behavior on scale { NumberAnimation { duration: Theme.animFast } }
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                Text {
                    anchors.centerIn: parent
                    text: "❮"
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.textSecondary
                }

                MouseArea {
                    id: prevMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.displayMonth === 0) {
                            root.displayMonth = 11;
                            root.displayYear--;
                        } else {
                            root.displayMonth--;
                        }
                    }
                }
            }

            Rectangle {
                width: 28
                height: 28
                radius: 14
                color: nextMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorderSubtle
                border.width: 1
                scale: nextMouse.pressed ? 0.92 : 1.0

                Behavior on scale { NumberAnimation { duration: Theme.animFast } }
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                Text {
                    anchors.centerIn: parent
                    text: "❯"
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.textSecondary
                }

                MouseArea {
                    id: nextMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.displayMonth === 11) {
                            root.displayMonth = 0;
                            root.displayYear++;
                        } else {
                            root.displayMonth++;
                        }
                    }
                }
            }
        }

        // Days of week header
        Row {
            Layout.fillWidth: true
            spacing: 0

            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                Item {
                    width: (root.width - 32) / 7
                    height: 24

                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: Theme.textMuted
                    }
                }
            }
        }

        // Days Grid
        Grid {
            id: daysGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 7
            rows: 6
            spacing: 0

            readonly property int firstDayIndex: {
                var firstDay = new Date(root.displayYear, root.displayMonth, 1).getDay();
                return (firstDay + 6) % 7;
            }

            readonly property int daysInMonth: new Date(root.displayYear, root.displayMonth + 1, 0).getDate()
            readonly property int daysInPrevMonth: new Date(root.displayYear, root.displayMonth, 0).getDate()

            Repeater {
                model: 42

                Item {
                    width: (root.width - 32) / 7
                    height: 36

                    readonly property int cellIndex: index
                    readonly property int dayNumber: {
                        if (cellIndex < daysGrid.firstDayIndex) {
                            return daysGrid.daysInPrevMonth - daysGrid.firstDayIndex + cellIndex + 1;
                        } else if (cellIndex < daysGrid.firstDayIndex + daysGrid.daysInMonth) {
                            return cellIndex - daysGrid.firstDayIndex + 1;
                        } else {
                            return cellIndex - (daysGrid.firstDayIndex + daysGrid.daysInMonth) + 1;
                        }
                    }

                    readonly property bool isCurrentMonth: cellIndex >= daysGrid.firstDayIndex && cellIndex < (daysGrid.firstDayIndex + daysGrid.daysInMonth)
                    readonly property bool isToday: isCurrentMonth &&
                                                   dayNumber === root.currentDate.getDate() &&
                                                   root.displayMonth === root.currentDate.getMonth() &&
                                                   root.displayYear === root.currentDate.getFullYear()

                    Rectangle {
                        anchors.centerIn: parent
                        width: 28
                        height: 28
                        radius: 14
                        color: parent.isToday ? Theme.accent : (dayMouse.containsMouse && parent.isCurrentMonth ? Theme.liquidGlassPillHover : "transparent")
                        border.color: parent.isToday ? Theme.accentGlow : "transparent"
                        border.width: parent.isToday ? 1 : 0
                        scale: dayMouse.pressed ? 0.92 : (dayMouse.containsMouse && parent.isCurrentMonth ? 1.08 : 1.0)

                        Behavior on scale { NumberAnimation { duration: Theme.animFast } }
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        Text {
                            anchors.centerIn: parent
                            text: parent.parent.dayNumber
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.weight: parent.parent.isToday ? Font.Bold : Font.Normal
                            color: parent.parent.isToday ? "#000000" : (parent.parent.isCurrentMonth ? Theme.textPrimary : Theme.textMuted)
                        }
                    }

                    MouseArea {
                        id: dayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                    }
                }
            }
        }
    }
}
