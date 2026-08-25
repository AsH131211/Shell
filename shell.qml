import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "."
import "./components"

ShellRoot {
    id: root

    SystemStatsService {
        id: globalStats
    }

    // Fullscreen App Launcher Overlay
    AppLauncher {
        id: globalLauncher
    }

    // On-Screen Display for Volume / Brightness
    OSD {
        id: globalOsd
        stats: globalStats
    }

    // Universal Night Light Overlay (Warm 4500K filter)
    Variants {
        model: Quickshell.screens

        delegate: Component {
            PanelWindow {
                id: nightLightWindow
                property var modelData: null
                screen: modelData
                visible: globalStats.nightLightActive
                color: "#15ff8800"

                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }

                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                exclusionMode: ExclusionMode.Ignore
                mask: Region {}
            }
        }
    }

    // Desktop Widgets per Screen (macOS Background Canvas)
    Variants {
        model: Quickshell.screens

        delegate: Component {
            DesktopWidgets {
                id: screenWidgets
                stats: globalStats
                launcher: globalLauncher
            }
        }
    }

    // Top Bar per Screen
    Variants {
        model: Quickshell.screens

        delegate: Component {
            Bar {
                id: screenBar
                stats: globalStats
                launcher: globalLauncher
            }
        }
    }

    // ── IPC Handlers for Niri Keybindings ──

    // App Launcher (Super / Super+Space) -> quickshell ipc call launcher toggle
    IpcHandler {
        target: "launcher"

        function toggle() {
            globalLauncher.toggle();
        }

        function open() {
            globalLauncher.open();
        }

        function close() {
            globalLauncher.close();
        }
    }

    // Theme Switcher (Mod+T) -> quickshell ipc call theme next / prev / set <name> / matugen
    IpcHandler {
        target: "theme"

        function next() {
            var nextIdx = (Theme.activeThemeIndex + 1) % Theme.themes.length;
            Theme.setTheme(nextIdx);
        }

        function prev() {
            var prevIdx = (Theme.activeThemeIndex - 1 + Theme.themes.length) % Theme.themes.length;
            Theme.setTheme(prevIdx);
        }

        function set(name: string) {
            Theme.setTheme(name);
        }

        function matugen(path: string) {
            Theme.syncMatugen(path || "");
        }

        function wallpaper(path: string) {
            Theme.syncMatugen(path || "");
        }
    }

    // OSD Trigger (Volume / Brightness Keys) -> quickshell ipc call osd volume / brightness
    IpcHandler {
        target: "osd"

        function volume() {
            globalOsd.showOsd("volume");
        }

        function brightness() {
            globalOsd.showOsd("brightness");
        }
    }

    // Wallpaper Handler -> quickshell ipc call wallpaper set <path>
    IpcHandler {
        target: "wallpaper"

        function set(path: string) {
            if (path) {
                Quickshell.execDetached(["python3", "/home/ash/.config/quickshell/scripts/set_wallpaper.py", path]);
            }
        }
    }
}
