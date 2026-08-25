import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property var workspaces: []
    property int activeWorkspaceIdx: 1
    property string activeWindowTitle: ""
    property string activeWindowAppId: ""

    function focusWorkspace(idx) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", idx.toString()]);
        // Fast optimistic update
        activeWorkspaceIdx = idx;
    }

    function toggleOverview() {
        Quickshell.execDetached(["niri", "msg", "action", "toggle-overview"]);
    }

    function powerOffMonitors() {
        Quickshell.execDetached(["niri", "msg", "action", "power-off-monitors"]);
    }

    function quitSession() {
        Quickshell.execDetached(["niri", "msg", "action", "quit"]);
    }

    function toggleFloating() {
        Quickshell.execDetached(["niri", "msg", "action", "toggle-window-floating"]);
    }

    function refreshWorkspaces() {
        workspaceFetchProc.running = true;
        windowFetchProc.running = true;
    }

    // Direct fetch for initial state & fallback
    Process {
        id: workspaceFetchProc
        command: ["niri", "msg", "-j", "workspaces"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text || text.trim() === "") return;
                try {
                    var list = JSON.parse(text);
                    if (Array.isArray(list)) {
                        // Sort by idx
                        list.sort(function(a, b) { return a.idx - b.idx; });
                        root.workspaces = list;
                        for (var i = 0; i < list.length; i++) {
                            if (list[i].is_focused || list[i].is_active) {
                                root.activeWorkspaceIdx = list[i].idx;
                            }
                        }
                    }
                } catch (e) {}
            }
        }
    }

    Process {
        id: windowFetchProc
        command: ["niri", "msg", "-j", "focused-window"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text || text.trim() === "") return;
                try {
                    var win = JSON.parse(text);
                    if (win) {
                        root.activeWindowTitle = win.title || "";
                        root.activeWindowAppId = win.app_id || "";
                    } else {
                        root.activeWindowTitle = "";
                        root.activeWindowAppId = "";
                    }
                } catch (e) {
                    root.activeWindowTitle = "";
                    root.activeWindowAppId = "";
                }
            }
        }
    }

    // Continuous real-time event listener
    Process {
        id: eventStreamProc
        command: ["niri", "msg", "-j", "event-stream"]
        running: true

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: function(line) {
                if (!line || line.trim() === "") return;
                try {
                    var ev = JSON.parse(line);
                    if (ev.WorkspacesChanged && ev.WorkspacesChanged.workspaces) {
                        var list = ev.WorkspacesChanged.workspaces;
                        list.sort(function(a, b) { return a.idx - b.idx; });
                        root.workspaces = list;
                        for (var i = 0; i < list.length; i++) {
                            if (list[i].is_focused || list[i].is_active) {
                                root.activeWorkspaceIdx = list[i].idx;
                            }
                        }
                    } else if (ev.WorkspaceActivated) {
                        root.activeWorkspaceIdx = ev.WorkspaceActivated.id;
                        root.refreshWorkspaces();
                    } else if (ev.WindowFocusChanged || ev.WindowsChanged) {
                        windowFetchProc.running = true;
                    }
                } catch (e) {}
            }
        }

        onExited: {
            // Restart stream if disconnected
            restartTimer.start();
        }
    }

    Timer {
        id: restartTimer
        interval: 1000
        repeat: false
        onTriggered: {
            eventStreamProc.running = true;
            root.refreshWorkspaces();
        }
    }

    // Periodic heartbeat to stay in sync
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: root.refreshWorkspaces()
    }
}
