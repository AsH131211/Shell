#!/usr/bin/env python3
import sys
import os
import re
import json
import subprocess

def sync_niri_borders(enable_squared=None):
    niri_cfg = os.path.expanduser("~/.config/niri/config.kdl")
    theme_cfg = os.path.expanduser("~/.config/quickshell/current_theme.json")
    accent_color = "#00f5d4"

    # Get active theme accent
    if os.path.exists(theme_cfg):
        try:
            with open(theme_cfg, "r", encoding="utf-8") as f:
                th_data = json.load(f)
                active_t = th_data.get("active_theme", "cyber")
                from apply_theme import THEME_CONFIGS
                if active_t in THEME_CONFIGS:
                    accent_color = THEME_CONFIGS[active_t]["accent"]
        except Exception:
            pass

    state_file = os.path.expanduser("~/.config/quickshell/borders_config.json")
    current_enabled = True
    if os.path.exists(state_file):
        try:
            with open(state_file, "r") as f:
                st = json.load(f)
                current_enabled = st.get("squared_borders", True)
        except Exception:
            pass

    if enable_squared is None:
        target_state = not current_enabled
    else:
        target_state = bool(enable_squared)

    # Save state
    try:
        with open(state_file, "w") as f:
            json.dump({"squared_borders": target_state}, f, indent=2)
    except Exception:
        pass

    if not os.path.exists(niri_cfg):
        return target_state

    try:
        with open(niri_cfg, "r", encoding="utf-8") as f:
            content = f.read()

        # Update corner radius
        corner_val = "0" if target_state else "10"
        content = re.sub(r'geometry-corner-radius\s+\d+', f'geometry-corner-radius {corner_val}', content)

        # Update layout border
        border_block = f"""    border {{
        width 2
        active-color "{accent_color}"
        inactive-color "#151820"
    }}""" if target_state else """    border {
        off
    }"""

        if re.search(r'border\s*\{[^}]*\}', content):
            content = re.sub(r'border\s*\{[^}]*\}', border_block.strip(), content)
        else:
            content = content.replace("layout {", f"layout {{\n{border_block}")

        with open(niri_cfg, "w", encoding="utf-8") as f:
            f.write(content)

        # Notify Niri
        subprocess.run(["niri", "msg", "action", "load-config-file"], stderr=subprocess.DEVNULL)
    except Exception as e:
        print(f"Error updating niri config: {e}", file=sys.stderr)

    return target_state

if __name__ == '__main__':
    if len(sys.argv) > 1:
        arg = sys.argv[1].lower()
        if arg in ["on", "true", "1"]:
            sync_niri_borders(True)
        elif arg in ["off", "false", "0"]:
            sync_niri_borders(False)
        else:
            sync_niri_borders()
    else:
        sync_niri_borders()
