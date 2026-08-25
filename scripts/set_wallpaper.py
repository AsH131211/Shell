#!/usr/bin/env python3
import sys
import os
import subprocess

def set_wallpaper(wp_path):
    wp_path = os.path.expanduser(wp_path)
    if not os.path.exists(wp_path):
        print(f"Error: Wallpaper not found at {wp_path}", file=sys.stderr)
        return False

    # 1. Apply via awww
    try:
        subprocess.run(["awww", "img", wp_path], stderr=subprocess.DEVNULL)
    except Exception:
        pass

    # 2. Extract Matugen colors
    sync_script = os.path.expanduser("~/.config/quickshell/scripts/matugen_sync.py")
    if os.path.exists(sync_script):
        try:
            subprocess.run(["python3", sync_script, wp_path], stderr=subprocess.DEVNULL)
        except Exception:
            pass

    # 3. Save current wallpaper record
    try:
        rec_path = os.path.expanduser("~/.config/quickshell/current_wallpaper.txt")
        with open(rec_path, "w", encoding="utf-8") as f:
            f.write(wp_path)
    except Exception:
        pass

    print(f"Wallpaper successfully applied: {wp_path}")
    return True

if __name__ == '__main__':
    if len(sys.argv) > 1:
        set_wallpaper(sys.argv[1])
    else:
        print("Usage: set_wallpaper.py <image_path>")
