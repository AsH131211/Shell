#!/usr/bin/env python3
import sys
import os
import subprocess
import json

THEME_CONFIGS = {
    "monochrome": {
        "name": "Monochrome",
        "bg": "#000000",
        "fg": "#ffffff",
        "cursor": "#ffffff",
        "accent": "#ffffff",
        "accent_sec": "#888888",
        "sel_bg": "#333333",
        "sel_fg": "#ffffff",
        "c0": "#121212", "c1": "#e74c3c", "c2": "#2ecc71", "c3": "#f39c12",
        "c4": "#3498db", "c5": "#9b59b6", "c6": "#1abc9c", "c7": "#ecf0f1",
        "c8": "#505050", "c9": "#e74c3c", "c10": "#2ecc71", "c11": "#f39c12",
        "c12": "#3498db", "c13": "#9b59b6", "c14": "#1abc9c", "c15": "#ffffff"
    },
    "omarchy": {
        "name": "Monochrome",
        "bg": "#000000",
        "fg": "#ffffff",
        "cursor": "#ffffff",
        "accent": "#ffffff",
        "accent_sec": "#888888",
        "sel_bg": "#333333",
        "sel_fg": "#ffffff",
        "c0": "#121212", "c1": "#e74c3c", "c2": "#2ecc71", "c3": "#f39c12",
        "c4": "#3498db", "c5": "#9b59b6", "c6": "#1abc9c", "c7": "#ecf0f1",
        "c8": "#505050", "c9": "#e74c3c", "c10": "#2ecc71", "c11": "#f39c12",
        "c12": "#3498db", "c13": "#9b59b6", "c14": "#1abc9c", "c15": "#ffffff"
    },
    "cyber": {
        "name": "Cyber Cyan",
        "bg": "#050a0e",
        "fg": "#f0fdf4",
        "cursor": "#00f5d4",
        "accent": "#00f5d4",
        "accent_sec": "#00bbf9",
        "sel_bg": "#142431",
        "sel_fg": "#f0fdf4",
        "c0": "#0a1218", "c1": "#ff5470", "c2": "#00f5d4", "c3": "#ffd166",
        "c4": "#00bbf9", "c5": "#9d4edd", "c6": "#2dd4bf", "c7": "#e2e8f0",
        "c8": "#475569", "c9": "#ff5470", "c10": "#00f5d4", "c11": "#ffd166",
        "c12": "#00bbf9", "c13": "#9d4edd", "c14": "#2dd4bf", "c15": "#ffffff"
    },
    "emerald": {
        "name": "Emerald",
        "bg": "#040d08",
        "fg": "#ecfdf5",
        "cursor": "#10b981",
        "accent": "#10b981",
        "accent_sec": "#34d399",
        "sel_bg": "#132c1c",
        "sel_fg": "#ecfdf5",
        "c0": "#09170e", "c1": "#f43f5e", "c2": "#10b981", "c3": "#fbbf24",
        "c4": "#34d399", "c5": "#a855f7", "c6": "#2dd4bf", "c7": "#d1fae5",
        "c8": "#496d57", "c9": "#f43f5e", "c10": "#10b981", "c11": "#fbbf24",
        "c12": "#34d399", "c13": "#a855f7", "c14": "#2dd4bf", "c15": "#ffffff"
    },
    "solar": {
        "name": "Solar Gold",
        "bg": "#0d0a04",
        "fg": "#fffbeb",
        "cursor": "#f59e0b",
        "accent": "#f59e0b",
        "accent_sec": "#fbbf24",
        "sel_bg": "#2a210f",
        "sel_fg": "#fffbeb",
        "c0": "#171208", "c1": "#ef4444", "c2": "#10b981", "c3": "#f59e0b",
        "c4": "#fbbf24", "c5": "#8b5cf6", "c6": "#06b6d4", "c7": "#fef3c7",
        "c8": "#6f6146", "c9": "#ef4444", "c10": "#10b981", "c11": "#f59e0b",
        "c12": "#fbbf24", "c13": "#8b5cf6", "c14": "#06b6d4", "c15": "#ffffff"
    },
    "velvet": {
        "name": "Velvet",
        "bg": "#090510",
        "fg": "#faf5ff",
        "cursor": "#c084fc",
        "accent": "#c084fc",
        "accent_sec": "#e879f9",
        "sel_bg": "#22173d",
        "sel_fg": "#faf5ff",
        "c0": "#120b20", "c1": "#f43f5e", "c2": "#34d399", "c3": "#fbbf24",
        "c4": "#c084fc", "c5": "#e879f9", "c6": "#38bdf8", "c7": "#f3e8ff",
        "c8": "#6d5679", "c9": "#f43f5e", "c10": "#34d399", "c11": "#fbbf24",
        "c12": "#c084fc", "c13": "#e879f9", "c14": "#38bdf8", "c15": "#ffffff"
    },
    "noctalia": {
        "name": "Noctalia Obsidian",
        "bg": "#090a0f",
        "fg": "#f0f2f8",
        "cursor": "#7aa2f7",
        "accent": "#7aa2f7",
        "accent_sec": "#bb9af7",
        "sel_bg": "#257aa2f7",
        "sel_fg": "#f0f2f8",
        "c0": "#151824", "c1": "#f7768e", "c2": "#9ece6a", "c3": "#e0af68",
        "c4": "#7aa2f7", "c5": "#bb9af7", "c6": "#7dcfff", "c7": "#c0caf5",
        "c8": "#4e5668", "c9": "#f7768e", "c10": "#9ece6a", "c11": "#e0af68",
        "c12": "#7aa2f7", "c13": "#bb9af7", "c14": "#7dcfff", "c15": "#ffffff"
    },
    "catppuccin": {
        "name": "Catppuccin Mocha",
        "bg": "#11111b",
        "fg": "#cdd6f4",
        "cursor": "#f5e0dc",
        "accent": "#89b4fa",
        "accent_sec": "#cba6f7",
        "sel_bg": "#313244",
        "sel_fg": "#cdd6f4",
        "c0": "#1e1e2e", "c1": "#f38ba8", "c2": "#a6e3a1", "c3": "#f9e2af",
        "c4": "#89b4fa", "c5": "#cba6f7", "c6": "#94e2d5", "c7": "#bac2de",
        "c8": "#585b70", "c9": "#f38ba8", "c10": "#a6e3a1", "c11": "#f9e2af",
        "c12": "#89b4fa", "c13": "#cba6f7", "c14": "#94e2d5", "c15": "#a6adc8"
    },
    "tokyo": {
        "name": "Tokyo Night",
        "bg": "#101118",
        "fg": "#c0caf5",
        "cursor": "#7aa2f7",
        "accent": "#7aa2f7",
        "accent_sec": "#bb9af7",
        "sel_bg": "#1f2335",
        "sel_fg": "#c0caf5",
        "c0": "#1a1b26", "c1": "#f7768e", "c2": "#9ece6a", "c3": "#e0af68",
        "c4": "#7aa2f7", "c5": "#bb9af7", "c6": "#7dcfff", "c7": "#a9b1d6",
        "c8": "#414868", "c9": "#f7768e", "c10": "#9ece6a", "c11": "#e0af68",
        "c12": "#7aa2f7", "c13": "#bb9af7", "c14": "#7dcfff", "c15": "#c0caf5"
    },
    "dracula": {
        "name": "Dracula Classic",
        "bg": "#181920",
        "fg": "#f8f8f2",
        "cursor": "#f8f8f2",
        "accent": "#bd93f9",
        "accent_sec": "#ff79c6",
        "sel_bg": "#44475a",
        "sel_fg": "#f8f8f2",
        "c0": "#21222c", "c1": "#ff5555", "c2": "#50fa7b", "c3": "#f1fa8c",
        "c4": "#bd93f9", "c5": "#ff79c6", "c6": "#8be9fd", "c7": "#f8f8f2",
        "c8": "#6272a4", "c9": "#ff6e6e", "c10": "#69ff94", "c11": "#ffffa5",
        "c12": "#d6acff", "c13": "#ff92df", "c14": "#a4ffff", "c15": "#ffffff"
    },
    "rosepine": {
        "name": "Rose Pine Moon",
        "bg": "#1f1d2e",
        "fg": "#e0def4",
        "cursor": "#56526e",
        "accent": "#ea9a97",
        "accent_sec": "#c4a7e7",
        "sel_bg": "#2a283e",
        "sel_fg": "#e0def4",
        "c0": "#26233a", "c1": "#eb6f92", "c2": "#9ccfd8", "c3": "#f6c177",
        "c4": "#31748f", "c5": "#c4a7e7", "c6": "#ebbcba", "c7": "#e0def4",
        "c8": "#6e6a86", "c9": "#eb6f92", "c10": "#9ccfd8", "c11": "#f6c177",
        "c12": "#31748f", "c13": "#c4a7e7", "c14": "#ebbcba", "c15": "#e0def4"
    },
    "gruvbox": {
        "name": "Gruvbox Material",
        "bg": "#1d2021",
        "fg": "#ebdbb2",
        "cursor": "#ebdbb2",
        "accent": "#d79921",
        "accent_sec": "#8ec07c",
        "sel_bg": "#3c3836",
        "sel_fg": "#ebdbb2",
        "c0": "#282828", "c1": "#cc241d", "c2": "#98971a", "c3": "#d79921",
        "c4": "#458588", "c5": "#b16286", "c6": "#689d6a", "c7": "#a89984",
        "c8": "#928374", "c9": "#fb4934", "c10": "#b8bb26", "c11": "#fabd2f",
        "c12": "#83a598", "c13": "#d3869b", "c14": "#8ec07c", "c15": "#ebdbb2"
    },
    "nordic": {
        "name": "Nordic Frost",
        "bg": "#0a0c10",
        "fg": "#f4f6fa",
        "cursor": "#5eb7f8",
        "accent": "#5eb7f8",
        "accent_sec": "#88d0fc",
        "sel_bg": "#181e2c",
        "sel_fg": "#f4f6fa",
        "c0": "#10141d", "c1": "#e06c75", "c2": "#98c379", "c3": "#e5c07b",
        "c4": "#5eb7f8", "c5": "#c678dd", "c6": "#56b6c2", "c7": "#abb2bf",
        "c8": "#5c6370", "c9": "#e06c75", "c10": "#98c379", "c11": "#e5c07b",
        "c12": "#5eb7f8", "c13": "#c678dd", "c14": "#56b6c2", "c15": "#ffffff"
    }
}

def apply_theme(theme_id):
    if theme_id == "matugen":
        sync_script = os.path.expanduser("~/.config/quickshell/scripts/matugen_sync.py")
        subprocess.run(["python3", sync_script], stderr=subprocess.DEVNULL)
        return

    if theme_id not in THEME_CONFIGS:
        theme_id = "monochrome"
    
    cfg = THEME_CONFIGS[theme_id]

    # 1. Update Kitty Terminal Theme
    kitty_dir = os.path.expanduser("~/.config/kitty")
    os.makedirs(kitty_dir, exist_ok=True)
    kitty_theme_path = os.path.join(kitty_dir, "current-theme.conf")
    kitty_content = f"""# Automatically generated by Quickshell Theme Engine
background            {cfg['bg']}
foreground            {cfg['fg']}
cursor                {cfg['cursor']}
selection_background  {cfg['sel_bg']}
selection_foreground  {cfg['sel_fg']}

# Normal Colors
color0  {cfg['c0']}
color1  {cfg['c1']}
color2  {cfg['c2']}
color3  {cfg['c3']}
color4  {cfg['c4']}
color5  {cfg['c5']}
color6  {cfg['c6']}
color7  {cfg['c7']}

# Bright Colors
color8  {cfg['c8']}
color9  {cfg['c9']}
color10 {cfg['c10']}
color11 {cfg['c11']}
color12 {cfg['c12']}
color13 {cfg['c13']}
color14 {cfg['c14']}
color15 {cfg['c15']}
"""
    try:
        with open(kitty_theme_path, "w", encoding="utf-8") as f:
            f.write(kitty_content)
        subprocess.run(["killall", "-SIGUSR1", "kitty"], stderr=subprocess.DEVNULL)
    except Exception as e:
        print(f"Kitty update error: {e}", file=sys.stderr)

    # 2. Update GTK 3.0 and GTK 4.0 Colors
    gtk_css_content = f"""/* Automatically generated by Quickshell Theme Engine */
@define-color accent_color {cfg['accent']};
@define-color accent_bg_color {cfg['accent']};
@define-color accent_fg_color {cfg['bg']};
@define-color window_bg_color {cfg['bg']};
@define-color window_fg_color {cfg['fg']};
@define-color view_bg_color {cfg['c0']};
@define-color view_fg_color {cfg['fg']};
@define-color headerbar_bg_color {cfg['bg']};
@define-color headerbar_fg_color {cfg['fg']};
@define-color headerbar_border_color rgba(255, 255, 255, 0.1);
@define-color card_bg_color {cfg['c0']};
@define-color card_fg_color {cfg['fg']};
@define-color popover_bg_color {cfg['c0']};
@define-color popover_fg_color {cfg['fg']};
@define-color dialog_bg_color {cfg['bg']};
@define-color dialog_fg_color {cfg['fg']};
"""
    for gtk_ver in ["gtk-3.0", "gtk-4.0"]:
        gtk_dir = os.path.expanduser(f"~/.config/{gtk_ver}")
        os.makedirs(gtk_dir, exist_ok=True)
        gtk_css_path = os.path.join(gtk_dir, "gtk.css")
        try:
            with open(gtk_css_path, "w", encoding="utf-8") as f:
                f.write(gtk_css_content)
        except Exception:
            pass

    # 3. Update GNOME/GTK preference
    try:
        subprocess.run(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", "prefer-dark"], stderr=subprocess.DEVNULL)
    except Exception:
        pass

    # 4. Update Rofi Theme Colors
    rofi_dir = os.path.expanduser("~/.config/rofi")
    if os.path.exists(rofi_dir):
        rofi_colors = f"""/* Automatically generated by Quickshell Theme Engine */
* {{
    bg: {cfg['bg']};
    bg-alt: {cfg['c0']};
    fg: {cfg['fg']};
    accent: {cfg['accent']};
    accent-sec: {cfg['accent_sec']};
}}
"""
        try:
            with open(os.path.join(rofi_dir, "colors.rasi"), "w", encoding="utf-8") as f:
                f.write(rofi_colors)
        except Exception:
            pass

    # 5. Update SwayNC Theme Colors
    swaync_dir = os.path.expanduser("~/.config/swaync")
    if os.path.exists(swaync_dir):
        swaync_colors = f"""/* Automatically generated by Quickshell Theme Engine */
@define-color cc-bg {cfg['bg']};
@define-color noti-bg {cfg['c0']};
@define-color noti-bg-darker {cfg['bg']};
@define-color noti-bg-hover {cfg['c0']};
@define-color noti-bg-focus {cfg['c0']};
@define-color noti-close-bg {cfg['sel_bg']};
@define-color noti-close-bg-hover {cfg['accent']};
@define-color text-color {cfg['fg']};
@define-color text-color-disabled {cfg['c8']};
@define-color bg-selected {cfg['accent']};
"""
        try:
            with open(os.path.join(swaync_dir, "colors.css"), "w", encoding="utf-8") as f:
                f.write(swaync_colors)
            subprocess.run(["swaync-client", "-rs"], stderr=subprocess.DEVNULL)
        except Exception:
            pass

    # 6. Update Cava Visualizer Gradient
    cava_dir = os.path.expanduser("~/.config/cava")
    if os.path.exists(cava_dir):
        cava_cfg_path = os.path.join(cava_dir, "config")
        try:
            if os.path.exists(cava_cfg_path):
                with open(cava_cfg_path, "r", encoding="utf-8") as f:
                    cava_text = f.read()
                # Update gradient colors
                cava_text = cava_text.replace("gradient_color_1 = '#00f5d4'", f"gradient_color_1 = '{cfg['accent']}'")
                cava_text = cava_text.replace("gradient_color_2 = '#7b2cbf'", f"gradient_color_2 = '{cfg['accent_sec']}'")
                with open(cava_cfg_path, "w", encoding="utf-8") as f:
                    f.write(cava_text)
                subprocess.run(["killall", "-SIGUSR1", "cava"], stderr=subprocess.DEVNULL)
        except Exception:
            pass

    # 7. Persist chosen theme
    state_path = os.path.expanduser("~/.config/quickshell/current_theme.json")
    try:
        with open(state_path, "w", encoding="utf-8") as f:
            json.dump({"active_theme": theme_id}, f, indent=2)
    except Exception:
        pass

    print(f"Theme applied across ecosystem: {theme_id}")

if __name__ == '__main__':
    t_id = sys.argv[1] if len(sys.argv) > 1 else "monochrome"
    apply_theme(t_id)
