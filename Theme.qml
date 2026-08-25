pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property var matugenData: ({
        "name": "Matugen (Material You)",
        "id": "matugen",
        "category": "Matugen",
        "accent": "#91d5ad",
        "accentGradient": "#a4cddd",
        "accentBg": "#2591d5ad",
        "accentGlow": "#4591d5ad",
        "bgDark": "#0f1511",
        "bgIsland": "#171d19",
        "bgIslandHover": "#1b211d",
        "bgCard": "#1b211d",
        "bgCardHover": "#262b27",
        "bgPill": "#262b27",
        "bgPillHover": "#303632",
        "borderLight": "#2591d5ad",
        "borderSubtle": "#188a938b",
        "borderHighlight": "#6091d5ad",
        "textPrimary": "#dfe4dd",
        "textSecondary": "#c0c9c0",
        "textMuted": "#8a938b",
        "accentGreen": "#91d5ad",
        "accentRed": "#ffb4ab",
        "accentYellow": "#a4cddd",
        "accentPurple": "#b4ccbb"
    })

    // ════════════════ THEME CATALOG ════════════════
    readonly property var themes: [
        matugenData,
        {
            name: "Monochrome",
            id: "monochrome",
            category: "Minimal",
            accent: "#ffffff",
            accentGradient: "#a0a0a0",
            accentBg: "#22ffffff",
            accentGlow: "#40ffffff",
            bgDark: "#000000",
            bgIsland: "#0a0a0a",
            bgIslandHover: "#141414",
            bgCard: "#0d0d0d",
            bgCardHover: "#171717",
            bgPill: "#121212",
            bgPillHover: "#1f1f1f",
            borderLight: "#26ffffff",
            borderSubtle: "#12ffffff",
            borderHighlight: "#60ffffff",
            textPrimary: "#ffffff",
            textSecondary: "#909090",
            textMuted: "#505050",
            accentGreen: "#2ecc71",
            accentRed: "#e74c3c",
            accentYellow: "#f39c12",
            accentPurple: "#9b59b6"
        },
        {
            name: "Cyber Cyan",
            id: "cyber",
            category: "Modern",
            accent: "#00f5d4",
            accentGradient: "#00bbf9",
            accentBg: "#2500f5d4",
            accentGlow: "#5000f5d4",
            bgDark: "#050a0e",
            bgIsland: "#0a1218",
            bgIslandHover: "#101d27",
            bgCard: "#0c171f",
            bgCardHover: "#142431",
            bgPill: "#0f1c26",
            bgPillHover: "#182c3c",
            borderLight: "#2500f5d4",
            borderSubtle: "#12ffffff",
            borderHighlight: "#6000f5d4",
            textPrimary: "#f0fdf4",
            textSecondary: "#86a7b8",
            textMuted: "#4b6777",
            accentGreen: "#00f5d4",
            accentRed: "#ff5470",
            accentYellow: "#ffd166",
            accentPurple: "#9d4edd"
        },
        {
            name: "Emerald",
            id: "emerald",
            category: "Modern",
            accent: "#10b981",
            accentGradient: "#34d399",
            accentBg: "#2510b981",
            accentGlow: "#4510b981",
            bgDark: "#040d08",
            bgIsland: "#09170e",
            bgIslandHover: "#102417",
            bgCard: "#0c1d12",
            bgCardHover: "#132c1c",
            bgPill: "#0f2316",
            bgPillHover: "#173723",
            borderLight: "#2510b981",
            borderSubtle: "#12ffffff",
            borderHighlight: "#5510b981",
            textPrimary: "#ecfdf5",
            textSecondary: "#86b399",
            textMuted: "#496d57",
            accentGreen: "#10b981",
            accentRed: "#f43f5e",
            accentYellow: "#fbbf24",
            accentPurple: "#a855f7"
        },
        {
            name: "Solar Gold",
            id: "solar",
            category: "Modern",
            accent: "#f59e0b",
            accentGradient: "#fbbf24",
            accentBg: "#25f59e0b",
            accentGlow: "#45f59e0b",
            bgDark: "#0d0a04",
            bgIsland: "#171208",
            bgIslandHover: "#231c0e",
            bgCard: "#1b1509",
            bgCardHover: "#2a210f",
            bgPill: "#211a0c",
            bgPillHover: "#332813",
            borderLight: "#25f59e0b",
            borderSubtle: "#12ffffff",
            borderHighlight: "#55f59e0b",
            textPrimary: "#fffbeb",
            textSecondary: "#b8a686",
            textMuted: "#6f6146",
            accentGreen: "#10b981",
            accentRed: "#ef4444",
            accentYellow: "#f59e0b",
            accentPurple: "#8b5cf6"
        },
        {
            name: "Velvet",
            id: "velvet",
            category: "Modern",
            accent: "#c084fc",
            accentGradient: "#e879f9",
            accentBg: "#25c084fc",
            accentGlow: "#45c084fc",
            bgDark: "#090510",
            bgIsland: "#120b20",
            bgIslandHover: "#1b1130",
            bgCard: "#160e28",
            bgCardHover: "#22173d",
            bgPill: "#1c1233",
            bgPillHover: "#2b1c4e",
            borderLight: "#25c084fc",
            borderSubtle: "#12ffffff",
            borderHighlight: "#55c084fc",
            textPrimary: "#faf5ff",
            textSecondary: "#b39ebf",
            textMuted: "#6d5679",
            accentGreen: "#34d399",
            accentRed: "#f43f5e",
            accentYellow: "#fbbf24",
            accentPurple: "#c084fc"
        },
        {
            name: "Noctalia Obsidian",
            id: "noctalia",
            category: "Modern",
            accent: "#7aa2f7",
            accentGradient: "#bb9af7",
            accentBg: "#257aa2f7",
            accentGlow: "#457aa2f7",
            bgDark: "#090a0f",
            bgIsland: "#0d0f17",
            bgIslandHover: "#151824",
            bgCard: "#11131c",
            bgCardHover: "#191c2b",
            bgPill: "#161924",
            bgPillHover: "#212536",
            borderLight: "#20ffffff",
            borderSubtle: "#0fffffff",
            borderHighlight: "#507aa2f7",
            textPrimary: "#f0f2f8",
            textSecondary: "#8c96ab",
            textMuted: "#4e5668",
            accentGreen: "#9ece6a",
            accentRed: "#f7768e",
            accentYellow: "#e0af68",
            accentPurple: "#bb9af7"
        },
        {
            name: "Catppuccin Mocha",
            id: "catppuccin",
            category: "Modern",
            accent: "#89b4fa",
            accentGradient: "#cba6f7",
            accentBg: "#2589b4fa",
            accentGlow: "#4089b4fa",
            bgDark: "#11111b",
            bgIsland: "#181825",
            bgIslandHover: "#202030",
            bgCard: "#181825",
            bgCardHover: "#222234",
            bgPill: "#1e1e2e",
            bgPillHover: "#28283d",
            borderLight: "#25cba6f7",
            borderSubtle: "#12ffffff",
            borderHighlight: "#55cba6f7",
            textPrimary: "#cdd6f4",
            textSecondary: "#a6adc8",
            textMuted: "#6c7086",
            accentGreen: "#a6e3a1",
            accentRed: "#f38ba8",
            accentYellow: "#f9e2af",
            accentPurple: "#cba6f7"
        },
        {
            name: "Tokyo Night",
            id: "tokyo",
            category: "Modern",
            accent: "#7aa2f7",
            accentGradient: "#bb9af7",
            accentBg: "#257aa2f7",
            accentGlow: "#457aa2f7",
            bgDark: "#101118",
            bgIsland: "#161622",
            bgIslandHover: "#202132",
            bgCard: "#1a1b26",
            bgCardHover: "#24283b",
            bgPill: "#1f2335",
            bgPillHover: "#292e42",
            borderLight: "#257aa2f7",
            borderSubtle: "#12ffffff",
            borderHighlight: "#557aa2f7",
            textPrimary: "#c0caf5",
            textSecondary: "#9aa5ce",
            textMuted: "#565f89",
            accentGreen: "#9ece6a",
            accentRed: "#f7768e",
            accentYellow: "#e0af68",
            accentPurple: "#bb9af7"
        },
        {
            name: "Nordic Frost",
            id: "nordic",
            category: "Modern",
            accent: "#5eb7f8",
            accentGradient: "#88d0fc",
            accentBg: "#225eb7f8",
            accentGlow: "#405eb7f8",
            bgDark: "#0a0c10",
            bgIsland: "#10141d",
            bgIslandHover: "#181e2b",
            bgCard: "#131823",
            bgCardHover: "#1c2333",
            bgPill: "#181e2c",
            bgPillHover: "#232c40",
            borderLight: "#205eb7f8",
            borderSubtle: "#10ffffff",
            borderHighlight: "#505eb7f8",
            textPrimary: "#f4f6fa",
            textSecondary: "#8fa0b5",
            textMuted: "#4f5d6f",
            accentGreen: "#98c379",
            accentRed: "#e06c75",
            accentYellow: "#e5c07b",
            accentPurple: "#c678dd"
        },
        {
            name: "Dracula Classic",
            id: "dracula",
            category: "Classic",
            accent: "#bd93f9",
            accentGradient: "#ff79c6",
            accentBg: "#25bd93f9",
            accentGlow: "#45bd93f9",
            bgDark: "#181920",
            bgIsland: "#21222c",
            bgIslandHover: "#282a36",
            bgCard: "#242633",
            bgCardHover: "#2d3040",
            bgPill: "#282a36",
            bgPillHover: "#343746",
            borderLight: "#25bd93f9",
            borderSubtle: "#15ffffff",
            borderHighlight: "#55bd93f9",
            textPrimary: "#f8f8f2",
            textSecondary: "#bfbfd1",
            textMuted: "#6272a4",
            accentGreen: "#50fa7b",
            accentRed: "#ff5555",
            accentYellow: "#f1fa8c",
            accentPurple: "#bd93f9"
        },
        {
            name: "Rose Pine Moon",
            id: "rosepine",
            category: "Classic",
            accent: "#ea9a97",
            accentGradient: "#c4a7e7",
            accentBg: "#25ea9a97",
            accentGlow: "#45ea9a97",
            bgDark: "#171620",
            bgIsland: "#1f1d2e",
            bgIslandHover: "#26233a",
            bgCard: "#232136",
            bgCardHover: "#2a273f",
            bgPill: "#2a283e",
            bgPillHover: "#393552",
            borderLight: "#25ea9a97",
            borderSubtle: "#12ffffff",
            borderHighlight: "#55ea9a97",
            textPrimary: "#e0def4",
            textSecondary: "#908caa",
            textMuted: "#6e6a86",
            accentGreen: "#9ccfd8",
            accentRed: "#eb6f92",
            accentYellow: "#f6c177",
            accentPurple: "#c4a7e7"
        },
        {
            name: "Gruvbox Material",
            id: "gruvbox",
            category: "Classic",
            accent: "#d79921",
            accentGradient: "#8ec07c",
            accentBg: "#25d79921",
            accentGlow: "#40d79921",
            bgDark: "#141617",
            bgIsland: "#1d2021",
            bgIslandHover: "#282828",
            bgCard: "#202324",
            bgCardHover: "#2d3133",
            bgPill: "#282828",
            bgPillHover: "#32302f",
            borderLight: "#20d79921",
            borderSubtle: "#12ffffff",
            borderHighlight: "#50d79921",
            textPrimary: "#ebdbb2",
            textSecondary: "#a89984",
            textMuted: "#7c6f64",
            accentGreen: "#b8bb26",
            accentRed: "#fb4934",
            accentYellow: "#fabd2f",
            accentPurple: "#d3869b"
        }
    ]

    property int activeThemeIndex: 0
    readonly property var activeTheme: themes[activeThemeIndex]

    // Live Matugen Theme Loader & Watcher
    FileView {
        id: matugenWatcher
        path: "/home/ash/.config/quickshell/matugen_theme.json"
        watchChanges: true
        preload: true

        function reloadMatugen() {
            var raw = matugenWatcher.text();
            if (!raw) return;
            try {
                var d = JSON.parse(raw);
                if (d && d.accent) {
                    root.matugenData = d;
                }
            } catch(e) {}
        }

        onFileChanged: reloadMatugen()
        Component.onCompleted: reloadMatugen()
    }

    // Persistent State Loader
    Process {
        id: themeStateLoader
        command: ["cat", "/home/ash/.config/quickshell/current_theme.json"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                if (!text) return;
                try {
                    var parsed = JSON.parse(text);
                    if (parsed && parsed.active_theme) {
                        for (var i = 0; i < root.themes.length; i++) {
                            if (root.themes[i].id === parsed.active_theme) {
                                root.activeThemeIndex = i;
                                break;
                            }
                        }
                    }
                } catch(e) {}
            }
        }
    }

    function syncMatugen(wallpaperPath) {
        if (wallpaperPath) {
            Quickshell.execDetached(["python3", "/home/ash/.config/quickshell/scripts/matugen_sync.py", wallpaperPath]);
        } else {
            Quickshell.execDetached(["python3", "/home/ash/.config/quickshell/scripts/matugen_sync.py"]);
        }
        setTheme("matugen");
    }

    function setTheme(idxOrId) {
        var newIdx = -1;
        if (typeof idxOrId === "number") {
            if (idxOrId >= 0 && idxOrId < themes.length) {
                newIdx = idxOrId;
            }
        } else if (typeof idxOrId === "string") {
            for (var i = 0; i < themes.length; i++) {
                if (themes[i].id === idxOrId || themes[i].name.toLowerCase().indexOf(idxOrId.toLowerCase()) !== -1) {
                    newIdx = i;
                    break;
                }
            }
        }

        if (newIdx !== -1) {
            activeThemeIndex = newIdx;
            // Sync with Kitty terminal, GTK, SwayNC, Cava, and persistence
            Quickshell.execDetached(["python3", "/home/ash/.config/quickshell/scripts/apply_theme.py", themes[newIdx].id]);
        }
    }

    // Dynamic Colors
    readonly property color bgDark: activeTheme.bgDark
    readonly property color bgIsland: activeTheme.bgIsland
    readonly property color bgIslandHover: activeTheme.bgIslandHover
    readonly property color bgCard: activeTheme.bgCard
    readonly property color bgCardHover: activeTheme.bgCardHover
    readonly property color bgPill: activeTheme.bgPill
    readonly property color bgPillHover: activeTheme.bgPillHover

    readonly property color borderLight: activeTheme.borderLight
    readonly property color borderSubtle: activeTheme.borderSubtle
    readonly property color borderHover: "#35ffffff"
    readonly property color borderHighlight: activeTheme.borderHighlight

    // ── Liquid Glass & Neumorphic Precision Tokens ──
    readonly property color liquidGlassBg: Qt.rgba(bgIsland.r, bgIsland.g, bgIsland.b, 0.72)
    readonly property color liquidGlassBgElevated: Qt.rgba(bgCard.r, bgCard.g, bgCard.b, 0.82)
    readonly property color liquidGlassBgCard: Qt.rgba(bgCard.r, bgCard.g, bgCard.b, 0.65)
    readonly property color liquidGlassPill: Qt.rgba(bgPill.r, bgPill.g, bgPill.b, 0.70)
    readonly property color liquidGlassPillHover: Qt.rgba(bgPillHover.r, bgPillHover.g, bgPillHover.b, 0.90)

    readonly property color liquidGlassBorder: Qt.rgba(1.0, 1.0, 1.0, 0.12)
    readonly property color liquidGlassBorderSubtle: Qt.rgba(1.0, 1.0, 1.0, 0.06)
    readonly property color specularHighlight: Qt.rgba(1.0, 1.0, 1.0, 0.22)
    readonly property color innerShadow: Qt.rgba(0.0, 0.0, 0.0, 0.35)
    readonly property color neumorphicLight: Qt.rgba(1.0, 1.0, 1.0, 0.15)
    readonly property color neumorphicDark: Qt.rgba(0.0, 0.0, 0.0, 0.50)

    readonly property color accent: activeTheme.accent
    readonly property color accentGradient: activeTheme.accentGradient
    readonly property color accentBg: activeTheme.accentBg
    readonly property color accentGlow: activeTheme.accentGlow

    readonly property color accentGreen: activeTheme.accentGreen
    readonly property color accentRed: activeTheme.accentRed
    readonly property color accentYellow: activeTheme.accentYellow
    readonly property color accentPurple: activeTheme.accentPurple

    readonly property color textPrimary: activeTheme.textPrimary
    readonly property color textSecondary: activeTheme.textSecondary
    readonly property color textMuted: activeTheme.textMuted

    // Typography
    readonly property string fontFamily: "SF Pro Display"
    readonly property string fontText: "SF Pro Text"
    readonly property string fontMono: "MesloLGS Nerd Font"

    // Sleek Stadium Metrics (Waybar 32px standard)
    readonly property int barHeight: 32
    readonly property int barMarginTop: 4
    readonly property int barMarginHorizontal: 16
    readonly property int islandRadius: 16

    readonly property int pillRadius: 12
    readonly property int cardRadius: 18
    readonly property int cardRadiusInner: 12
    readonly property int popupRadius: 20

    // Physics Animation Curves
    readonly property int animFast: 180
    readonly property int animNormal: 280
    readonly property int animSlow: 420
    readonly property var easingType: Easing.OutCubic
    readonly property var easingSpring: Easing.OutBack
}
