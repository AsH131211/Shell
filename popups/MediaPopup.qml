import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import ".."

Rectangle {
    id: root

    readonly property MprisPlayer activePlayer: {
        if (!Mpris.players || Mpris.players.values.length === 0) return null;
        for (var i = 0; i < Mpris.players.values.length; i++) {
            var p = Mpris.players.values[i];
            if (p.playbackState === MprisPlaybackState.Playing) return p;
        }
        return Mpris.players.values[0];
    }

    function formatTime(seconds) {
        if (!seconds || isNaN(seconds) || seconds < 0) return "0:00";
        var m = Math.floor(seconds / 60);
        var s = Math.floor(seconds % 60);
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    width: 360
    height: activePlayer ? 190 : 86
    color: Theme.liquidGlassBgElevated
    radius: Theme.popupRadius
    border.color: Theme.liquidGlassBorder
    border.width: 1
    clip: true

    Behavior on height { NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingType } }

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
        spacing: 10

        // If no active player
        Item {
            visible: !root.activePlayer
            Layout.fillWidth: true
            Layout.fillHeight: true

            Text {
                anchors.centerIn: parent
                text: "No Media Playing"
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: Theme.textMuted
            }
        }

        // If active player
        RowLayout {
            visible: !!root.activePlayer
            Layout.fillWidth: true
            spacing: 12

            // Artwork
            Rectangle {
                width: 62
                height: 62
                radius: 12
                color: Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorder
                border.width: 1
                clip: true

                Image {
                    anchors.fill: parent
                    source: root.activePlayer ? (root.activePlayer.artUrl || "") : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }

                Text {
                    anchors.centerIn: parent
                    visible: !parent.children[0].visible
                    text: "󰝚"
                    font.family: Theme.fontMono
                    font.pixelSize: 26
                    color: Theme.accent
                }
            }

            // Track info
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                Text {
                    text: root.activePlayer ? (root.activePlayer.trackTitle || "Unknown Track") : ""
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: root.activePlayer ? ((Array.isArray(root.activePlayer.trackArtists) ? root.activePlayer.trackArtists.join(", ") : (root.activePlayer.trackArtists || "")) || root.activePlayer.identity || "") : ""
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: Theme.textSecondary
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: root.activePlayer ? (root.activePlayer.trackAlbum || root.activePlayer.identity || "") : ""
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.textMuted
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }

        // Interactive Progress Bar with Time Labels
        ColumnLayout {
            visible: !!root.activePlayer && root.activePlayer.length > 0
            Layout.fillWidth: true
            spacing: 4

            Rectangle {
                id: trackBar
                Layout.fillWidth: true
                height: 5
                radius: 2.5
                color: Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorderSubtle
                border.width: 1
                clip: true

                Rectangle {
                    height: parent.height
                    width: parent.width * (root.activePlayer && root.activePlayer.length > 0 ? Math.min(1.0, root.activePlayer.position / root.activePlayer.length) : 0)
                    radius: 2.5
                    color: Theme.accent
                    Behavior on width { NumberAnimation { duration: 160 } }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function(mouse) {
                        if (root.activePlayer && root.activePlayer.length > 0) {
                            var targetFraction = mouse.x / scrubTrack.width;
                            var targetPos = targetFraction * root.activePlayer.length;
                            root.activePlayer.position = targetPos;
                            Quickshell.execDetached(["playerctl", "position", Math.round(targetPos).toString()]);
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: root.activePlayer ? root.formatTime(root.activePlayer.position) : "0:00"
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    color: Theme.textMuted
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: root.activePlayer ? root.formatTime(root.activePlayer.length) : "0:00"
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    color: Theme.textMuted
                }
            }
        }

        // Playback Controls
        RowLayout {
            visible: !!root.activePlayer
            Layout.alignment: Qt.AlignHCenter
            spacing: 14

            // Previous
            Rectangle {
                width: 34
                height: 34
                radius: 17
                color: prevBtnMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorder
                border.width: 1
                scale: prevBtnMouse.pressed ? 0.90 : (prevBtnMouse.containsMouse ? 1.08 : 1.0)
                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                Text {
                    anchors.centerIn: parent
                    text: "󰒮"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: prevBtnMouse.containsMouse ? Theme.accent : Theme.textPrimary
                }

                MouseArea {
                    id: prevBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.activePlayer && root.activePlayer.canGoPrevious) {
                            try { root.activePlayer.previous(); } catch(e) {}
                        }
                        Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv previous || playerctl previous"]);
                    }
                }
            }

            // Play / Pause
            Rectangle {
                width: 40
                height: 40
                radius: 20
                color: Theme.accent
                scale: playBtnMouse.pressed ? 0.90 : (playBtnMouse.containsMouse ? 1.08 : 1.0)
                Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Theme.easingSpring } }

                Text {
                    anchors.centerIn: parent
                    text: (root.activePlayer && root.activePlayer.playbackState === MprisPlaybackState.Playing) ? "󰏤" : "󰐊"
                    font.family: Theme.fontMono
                    font.pixelSize: 17
                    color: "#000000"
                }

                MouseArea {
                    id: playBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.activePlayer && root.activePlayer.canControl) {
                            try { root.activePlayer.playPause(); } catch(e) {}
                        }
                        Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv play-pause || playerctl play-pause"]);
                    }
                }
            }

            // Next
            Rectangle {
                width: 34
                height: 34
                radius: 17
                color: nextBtnMouse.containsMouse ? Theme.liquidGlassPillHover : Theme.liquidGlassPill
                border.color: Theme.liquidGlassBorder
                border.width: 1
                scale: nextBtnMouse.pressed ? 0.90 : (nextBtnMouse.containsMouse ? 1.08 : 1.0)
                Behavior on scale { NumberAnimation { duration: Theme.animFast } }

                Text {
                    anchors.centerIn: parent
                    text: "󰒭"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: nextBtnMouse.containsMouse ? Theme.accent : Theme.textPrimary
                }

                MouseArea {
                    id: nextBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.activePlayer && root.activePlayer.canGoNext) {
                            try { root.activePlayer.next(); } catch(e) {}
                        }
                        Quickshell.execDetached(["sh", "-c", "playerctl --player=%any,spotify,firefox,chromium,brave,mpv next || playerctl next"]);
                    }
                }
            }
        }
    }
}
