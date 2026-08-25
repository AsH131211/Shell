#!/usr/bin/env python3
import sys
import os
import subprocess
import json
import re

def get_current_wallpaper():
    # 1. Check argument
    if len(sys.argv) > 1 and sys.argv[1] and os.path.exists(os.path.expanduser(sys.argv[1])):
        return os.path.expanduser(sys.argv[1])

    # 2. Query awww
    try:
        res = subprocess.run(["awww", "query"], capture_output=True, text=True, timeout=2)
        if res.returncode == 0:
            match = re.search(r'image:\s*([^\n\r]+)', res.stdout)
            if match:
                wp = match.group(1).strip()
                if os.path.exists(wp):
                    return wp
    except Exception:
        pass

    # 3. Query swww
    try:
        res = subprocess.run(["swww", "query"], capture_output=True, text=True, timeout=2)
        if res.returncode == 0:
            match = re.search(r'image:\s*([^\n\r]+)', res.stdout)
            if match:
                wp = match.group(1).strip()
                if os.path.exists(wp):
                    return wp
    except Exception:
        pass

    # 4. Check waypaper config.ini
    wp_cfg = os.path.expanduser("~/.config/waypaper/config.ini")
    if os.path.exists(wp_cfg):
        try:
            with open(wp_cfg, "r", encoding="utf-8") as f:
                for line in f:
                    if line.strip().startswith("wallpaper ="):
                        wp_path = os.path.expanduser(line.split("=", 1)[1].strip())
                        if os.path.exists(wp_path):
                            return wp_path
        except Exception:
            pass

    # 5. Default fallback wallpaper
    downloads_doom = os.path.expanduser("~/Downloads/doctor-doom-5120x2194-26922.jpg")
    if os.path.exists(downloads_doom):
        return downloads_doom

    return None

def run_matugen(wallpaper_path):
    if not wallpaper_path or not os.path.exists(wallpaper_path):
        print("No valid wallpaper found, skipping matugen extraction.", file=sys.stderr)
        return None

    cmd = [
        "matugen", "image", wallpaper_path,
        "--source-color-index", "0",
        "--dry-run",
        "-j", "hex"
    ]
    try:
        res = subprocess.run(cmd, capture_output=True, text=True, timeout=5)
        if res.returncode == 0 and res.stdout.strip():
            return json.loads(res.stdout)
        else:
            print(f"Matugen failed: {res.stderr}", file=sys.stderr)
            return None
    except Exception as e:
        print(f"Error running matugen: {e}", file=sys.stderr)
        return None

def build_theme_from_matugen(m_data, wallpaper_path):
    colors = m_data.get("colors", {})
    mode = "dark"

    def gc(key, fallback="#ffffff"):
        try:
            return colors[key][mode]["color"]
        except Exception:
            return fallback

    primary = gc("primary", "#91d5ad")
    primary_container = gc("primary_container", "#108859")
    secondary = gc("secondary", "#b4ccbb")
    secondary_container = gc("secondary_container", "#234c59")
    tertiary = gc("tertiary", "#a4cddd")
    tertiary_container = gc("tertiary_container", "#2f5865")
    surface = gc("surface", "#0f1511")
    surface_container_lowest = gc("surface_container_lowest", "#0a0f0c")
    surface_container_low = gc("surface_container_low", "#171d19")
    surface_container = gc("surface_container", "#1b211d")
    surface_container_high = gc("surface_container_high", "#262b27")
    surface_container_highest = gc("surface_container_highest", "#303632")
    on_surface = gc("on_surface", "#dfe4dd")
    on_surface_variant = gc("on_surface_variant", "#c0c9c0")
    outline = gc("outline", "#8a938b")
    error = gc("error", "#ffb4ab")

    p_hex = primary.lstrip("#")
    s_hex = secondary.lstrip("#")
    t_hex = tertiary.lstrip("#")
    out_hex = outline.lstrip("#")

    theme = {
        "id": "matugen",
        "name": "Matugen Dynamic",
        "category": "Matugen",
        "wallpaper": wallpaper_path or "",
        "accent": primary,
        "accentGradient": tertiary,
        "accentBg": f"#25{p_hex}",
        "accentGlow": f"#45{p_hex}",
        "bgDark": surface,
        "bgIsland": surface_container_low,
        "bgIslandHover": surface_container,
        "bgCard": surface_container,
        "bgCardHover": surface_container_high,
        "bgPill": surface_container_high,
        "bgPillHover": surface_container_highest,
        "borderLight": f"#25{p_hex}",
        "borderSubtle": f"#18{out_hex}",
        "borderHighlight": f"#60{p_hex}",
        "textPrimary": on_surface,
        "textSecondary": on_surface_variant,
        "textMuted": outline,
        "accentGreen": primary,
        "accentRed": error,
        "accentYellow": tertiary,
        "accentPurple": secondary,
        # Extended ANSI colors for terminal
        "ansi": {
            "bg": surface,
            "fg": on_surface,
            "cursor": primary,
            "sel_bg": surface_container_highest,
            "sel_fg": on_surface,
            "c0": surface_container_low,
            "c1": error,
            "c2": primary,
            "c3": tertiary,
            "c4": secondary,
            "c5": tertiary_container,
            "c6": primary_container,
            "c7": on_surface,
            "c8": outline,
            "c9": error,
            "c10": primary,
            "c11": tertiary,
            "c12": secondary,
            "c13": tertiary_container,
            "c14": primary_container,
            "c15": "#ffffff"
        }
    }
    return theme

def apply_ecosystem_theme(theme):
    # 1. Save matugen_theme.json for Quickshell
    qs_theme_path = os.path.expanduser("~/.config/quickshell/matugen_theme.json")
    try:
        with open(qs_theme_path, "w", encoding="utf-8") as f:
            json.dump(theme, f, indent=2)
    except Exception as e:
        print(f"Error saving matugen_theme.json: {e}", file=sys.stderr)

    ansi = theme["ansi"]

    # 2. Update Kitty Terminal Theme
    kitty_dir = os.path.expanduser("~/.config/kitty")
    os.makedirs(kitty_dir, exist_ok=True)
    kitty_theme_path = os.path.join(kitty_dir, "current-theme.conf")
    kitty_content = f"""# Automatically generated by Matugen Theme Engine
background            {ansi['bg']}
foreground            {ansi['fg']}
cursor                {ansi['cursor']}
selection_background  {ansi['sel_bg']}
selection_foreground  {ansi['sel_fg']}

# Normal Colors
color0  {ansi['c0']}
color1  {ansi['c1']}
color2  {ansi['c2']}
color3  {ansi['c3']}
color4  {ansi['c4']}
color5  {ansi['c5']}
color6  {ansi['c6']}
color7  {ansi['c7']}

# Bright Colors
color8  {ansi['c8']}
color9  {ansi['c9']}
color10 {ansi['c10']}
color11 {ansi['c11']}
color12 {ansi['c12']}
color13 {ansi['c13']}
color14 {ansi['c14']}
color15 {ansi['c15']}
"""
    try:
        with open(kitty_theme_path, "w", encoding="utf-8") as f:
            f.write(kitty_content)
        subprocess.run(["killall", "-SIGUSR1", "kitty"], stderr=subprocess.DEVNULL)
    except Exception:
        pass

    # 3. Update GTK 3.0 and GTK 4.0 Colors
    gtk_css_content = f"""/* Automatically generated by Matugen Theme Engine */
@define-color accent_color {theme['accent']};
@define-color accent_bg_color {theme['accent']};
@define-color accent_fg_color {theme['bgDark']};
@define-color window_bg_color {theme['bgDark']};
@define-color window_fg_color {theme['textPrimary']};
@define-color view_bg_color {theme['bgIsland']};
@define-color view_fg_color {theme['textPrimary']};
@define-color headerbar_bg_color {theme['bgDark']};
@define-color headerbar_fg_color {theme['textPrimary']};
@define-color headerbar_border_color {theme['borderLight']};
@define-color card_bg_color {theme['bgCard']};
@define-color card_fg_color {theme['textPrimary']};
@define-color popover_bg_color {theme['bgCard']};
@define-color popover_fg_color {theme['textPrimary']};
@define-color dialog_bg_color {theme['bgDark']};
@define-color dialog_fg_color {theme['textPrimary']};
"""
    for gtk_ver in ["gtk-3.0", "gtk-4.0"]:
        gtk_dir = os.path.expanduser(f"~/.config/{gtk_ver}")
        os.makedirs(gtk_dir, exist_ok=True)
        try:
            with open(os.path.join(gtk_dir, "gtk.css"), "w", encoding="utf-8") as f:
                f.write(gtk_css_content)
        except Exception:
            pass

    # 4. Update Rofi Theme Colors
    rofi_dir = os.path.expanduser("~/.config/rofi")
    if os.path.exists(rofi_dir):
        rofi_colors = f"""/* Automatically generated by Matugen Theme Engine */
* {{
    bg: {theme['bgDark']};
    bg-alt: {theme['bgIsland']};
    fg: {theme['textPrimary']};
    accent: {theme['accent']};
    accent-sec: {theme['accentGradient']};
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
        swaync_colors = f"""/* Automatically generated by Matugen Theme Engine */
@define-color cc-bg {theme['bgDark']};
@define-color noti-bg {theme['bgIsland']};
@define-color noti-bg-darker {theme['bgDark']};
@define-color noti-bg-hover {theme['bgCardHover']};
@define-color noti-bg-focus {theme['bgCard']};
@define-color noti-close-bg {theme['bgPill']};
@define-color noti-close-bg-hover {theme['accent']};
@define-color text-color {theme['textPrimary']};
@define-color text-color-disabled {theme['textMuted']};
@define-color bg-selected {theme['accent']};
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
                cava_text = re.sub(r"gradient_color_1\s*=\s*'[^']*'", f"gradient_color_1 = '{theme['accent']}'", cava_text)
                cava_text = re.sub(r"gradient_color_2\s*=\s*'[^']*'", f"gradient_color_2 = '{theme['accentGradient']}'", cava_text)
                with open(cava_cfg_path, "w", encoding="utf-8") as f:
                    f.write(cava_text)
                subprocess.run(["killall", "-SIGUSR1", "cava"], stderr=subprocess.DEVNULL)
        except Exception:
            pass

    # 7. Update Waypaper post_command hook if not set
    wp_cfg_path = os.path.expanduser("~/.config/waypaper/config.ini")
    if os.path.exists(wp_cfg_path):
        try:
            with open(wp_cfg_path, "r", encoding="utf-8") as f:
                wp_cfg_text = f.read()
            expected_cmd = "post_command = python3 /home/ash/.config/quickshell/scripts/matugen_sync.py $wallpaper"
            if "matugen_sync.py" not in wp_cfg_text:
                wp_cfg_text = re.sub(r"post_command\s*=\s*.*", expected_cmd, wp_cfg_text)
                with open(wp_cfg_path, "w", encoding="utf-8") as f:
                    f.write(wp_cfg_text)
        except Exception:
            pass

def main():
    wallpaper = get_current_wallpaper()
    print(f"[*] Processing wallpaper: {wallpaper}")
    m_data = run_matugen(wallpaper)
    if not m_data:
        print("[!] Failed to extract matugen palette", file=sys.stderr)
        return

    theme = build_theme_from_matugen(m_data, wallpaper)
    apply_ecosystem_theme(theme)

    # Persist as active theme
    state_path = os.path.expanduser("~/.config/quickshell/current_theme.json")
    try:
        with open(state_path, "w", encoding="utf-8") as f:
            json.dump({"active_theme": "matugen"}, f, indent=2)
    except Exception:
        pass

    # Notify Quickshell via IPC if running
    try:
        subprocess.run(["quickshell", "ipc", "call", "theme", "reload"], capture_output=True, timeout=1)
    except Exception:
        pass

    print("[✓] Matugen seamless Material You theme generated and applied successfully!")

if __name__ == "__main__":
    main()
