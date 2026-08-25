import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import ".."

PanelWindow {
    id: root

    property bool isOpen: false
    property var allApps: []
    property var filteredApps: []
    property string searchQuery: ""
    property string selectedCategory: "All"
    property int selectedIndex: 0

    function toggle() {
        if (isOpen) {
            close();
        } else {
            open();
        }
    }

    function open() {
        isOpen = true;
        searchQuery = "";
        selectedCategory = "All";
        selectedIndex = 0;
        filterApps();
        searchInput.forceActiveFocus();
    }

    function close() {
        isOpen = false;
        searchQuery = "";
    }

    function launchApp(exec) {
        if (!exec || exec.trim() === "") return;
        Quickshell.execDetached(["sh", "-c", exec + " &"]);
        close();
    }

    function filterApps() {
        var query = searchQuery.trim().toLowerCase();
        var cat = selectedCategory.toLowerCase();
        var res = [];

        for (var i = 0; i < allApps.length; i++) {
            var app = allApps[i];
            var matchQuery = query === "" || app.name.toLowerCase().indexOf(query) !== -1 || (app.comment && app.comment.toLowerCase().indexOf(query) !== -1) || app.exec.toLowerCase().indexOf(query) !== -1;
            var matchCat = cat === "all" || (app.categories && app.categories.toLowerCase().indexOf(cat) !== -1);

            if (matchQuery && matchCat) {
                res.push(app);
            }
        }
        filteredApps = res;
        selectedIndex = 0;
    }

    visible: isOpen
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Load installed applications from get_apps.py
    Process {
        id: appScanner
        command: ["python3", "/home/ash/.config/quickshell/scripts/get_apps.py"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var data = JSON.parse(text);
                    if (Array.isArray(data)) {
                        root.allApps = data;
                        root.filterApps();
                    }
                } catch (e) {}
            }
        }
    }

    // Dimmed background backdrop with smooth fade
    Rectangle {
        anchors.fill: parent
        color: "#85000000"

        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }
    }

    // Centered Spotlight Modal Card
    Rectangle {
        id: modal
        anchors.centerIn: parent
        width: 640
        height: 530
        radius: Theme.cardRadius
        color: Theme.liquidGlassBgElevated
        opacity: root.isOpen ? 1.0 : 0.0
        scale: root.isOpen ? 1.0 : 0.94

        Behavior on opacity { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }
        Behavior on scale { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingSpring } }

        border.color: searchInput.activeFocus ? Theme.borderHighlight : Theme.liquidGlassBorder
        border.width: 1
        clip: true

        Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

        // Top specular reflection edge
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            height: 1
            radius: Theme.cardRadius
            color: Theme.specularHighlight
        }

        // Catch clicks inside card
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            // ── Search Input Box ──
            Rectangle {
                Layout.fillWidth: true
                height: 48
                radius: Theme.pillRadius
                color: Theme.liquidGlassPill
                border.color: searchInput.activeFocus ? Theme.accent : Theme.liquidGlassBorderSubtle
                border.width: 1

                Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Text {
                        text: "󰍉"
                        font.family: Theme.fontMono
                        font.pixelSize: 18
                        color: searchInput.activeFocus ? Theme.accent : Theme.textMuted
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        color: Theme.textPrimary
                        clip: true
                        focus: root.isOpen

                        onTextChanged: {
                            root.searchQuery = text;
                            root.filterApps();
                        }

                        Keys.onEscapePressed: root.close()

                        Keys.onDownPressed: {
                            if (root.selectedIndex < root.filteredApps.length - 1) {
                                root.selectedIndex++;
                                appList.positionViewAtIndex(root.selectedIndex, ListView.Contain);
                            }
                        }

                        Keys.onUpPressed: {
                            if (root.selectedIndex > 0) {
                                root.selectedIndex--;
                                appList.positionViewAtIndex(root.selectedIndex, ListView.Contain);
                            }
                        }

                        Keys.onReturnPressed: {
                            if (root.filteredApps.length > 0 && root.selectedIndex < root.filteredApps.length) {
                                root.launchApp(root.filteredApps[root.selectedIndex].exec);
                            }
                        }

                        Text {
                            anchors.fill: parent
                            visible: !searchInput.text && !searchInput.activeFocus
                            text: "Search apps & tools..."
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                            color: Theme.textMuted
                        }
                    }

                    // Clear button
                    Rectangle {
                        visible: searchInput.text.length > 0
                        width: 22
                        height: 22
                        radius: 11
                        color: clearMouse.containsMouse ? Theme.bgCardHover : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "󰅖"
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            color: Theme.textMuted
                        }

                        MouseArea {
                            id: clearMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: searchInput.text = ""
                        }
                    }
                }
            }

            // ── Pinned Quick Launch Strip ──
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        { name: "Terminal", icon: "󰞷", cmd: "kitty" },
                        { name: "Browser", icon: "󰇧", cmd: "brave" },
                        { name: "Files", icon: "󰉋", cmd: "nautilus" },
                        { name: "Code", icon: "󰅨", cmd: "code || antigravity" },
                        { name: "Settings", icon: "󰒓", cmd: "gnome-control-center || xfce4-settings-manager" }
                    ]

                    Rectangle {
                        Layout.fillWidth: true
                        height: 32
                        radius: 8
                        color: quickMouse.containsMouse ? Theme.accentBg : Theme.bgPill
                        border.color: quickMouse.containsMouse ? Theme.borderHighlight : Theme.borderSubtle
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                text: modelData.icon
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                                color: Theme.accent
                            }

                            Text {
                                text: modelData.name
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                color: quickMouse.containsMouse ? Theme.accent : Theme.textSecondary
                            }
                        }

                        MouseArea {
                            id: quickMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.launchApp(modelData.cmd)
                        }
                    }
                }
            }

            // ── Category Filter Chips ──
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: ["All", "Development", "Network", "AudioVideo", "System", "Utility"]

                    Rectangle {
                        id: chipRect
                        readonly property string catName: {
                            if (modelData === "AudioVideo") return "Media";
                            if (modelData === "Network") return "Internet";
                            if (modelData === "Utility") return "Utilities";
                            return modelData;
                        }
                        readonly property bool isSelected: root.selectedCategory === modelData

                        height: 26
                        implicitWidth: catLabel.implicitWidth + 18
                        radius: 6
                        color: isSelected ? Theme.accent : (chipMouse.containsMouse ? Theme.bgCardHover : Theme.bgPill)
                        border.color: isSelected ? "transparent" : (chipMouse.containsMouse ? Theme.borderLight : Theme.borderSubtle)
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        Text {
                            id: catLabel
                            anchors.centerIn: parent
                            text: chipRect.catName
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.weight: chipRect.isSelected ? Font.Bold : Font.Normal
                            color: chipRect.isSelected ? "#000000" : (chipMouse.containsMouse ? Theme.textPrimary : Theme.textSecondary)
                        }

                        MouseArea {
                            id: chipMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.selectedCategory = modelData;
                                root.filterApps();
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Theme.borderSubtle
            }

            // ── Applications List ──
            ListView {
                id: appList
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: root.filteredApps
                spacing: 3
                clip: true

                delegate: Rectangle {
                    id: appRow
                    width: ListView.view.width
                    height: 48
                    radius: Theme.pillRadius
                    color: (root.selectedIndex === index) ? Theme.accentBg : (appMouse.containsMouse ? Theme.bgCardHover : "transparent")
                    border.color: (root.selectedIndex === index) ? Theme.borderHighlight : "transparent"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12

                        // App Icon Badge
                        Rectangle {
                            width: 34
                            height: 34
                            radius: 8
                            color: Theme.bgPill
                            border.color: Theme.borderSubtle
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: modelData.name.charAt(0).toUpperCase()
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                color: (root.selectedIndex === index) ? Theme.accent : Theme.textPrimary
                            }
                        }

                        // App Details
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: modelData.name
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                font.weight: (root.selectedIndex === index) ? Font.DemiBold : Font.Normal
                                color: (root.selectedIndex === index) ? Theme.accent : Theme.textPrimary
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: modelData.comment !== ""
                                text: modelData.comment
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                color: Theme.textMuted
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        // Launch badge
                        Rectangle {
                            visible: root.selectedIndex === index || appMouse.containsMouse
                            height: 20
                            implicitWidth: 56
                            radius: 5
                            color: Theme.bgPill
                            border.color: Theme.borderSubtle
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: "󰌑 Launch"
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                color: Theme.accent
                            }
                        }
                    }

                    MouseArea {
                        id: appMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selectedIndex = index
                        onClicked: root.launchApp(modelData.exec)
                    }
                }

                // Empty State
                Item {
                    visible: root.filteredApps.length === 0
                    anchors.fill: parent

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        Text {
                            text: "󰍉"
                            font.family: Theme.fontMono
                            font.pixelSize: 32
                            color: Theme.textMuted
                            Layout.alignment: Qt.AlignHCenter
                        }

                        Text {
                            text: "No applications found"
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                            color: Theme.textMuted
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }
            }

            // ── Footer: Navigation Shortcuts ──
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: root.filteredApps.length + " apps found"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    color: Theme.textMuted
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "↑↓ Navigate  ·  ↵ Open  ·  Esc Dismiss"
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.textMuted
                }
            }
        }
    }
}
