#!/usr/bin/env python3
import os
import sys
import json

def get_wallpapers():
    dirs = [
        os.path.expanduser("~/Downloads/wallpapers"),
        os.path.expanduser("~/Downloads/wallpaper"),
        os.path.expanduser("~/Downloads"),
        os.path.expanduser("~/Pictures/Wallpapers"),
        os.path.expanduser("~/Pictures/wallpapers")
    ]
    exts = {".jpg", ".jpeg", ".png", ".webp"}
    found = []
    seen = set()

    for d in dirs:
        if os.path.exists(d):
            try:
                for f in sorted(os.listdir(d)):
                    if f.lower().startswith("screenshot"):
                        continue
                    full = os.path.join(d, f)
                    if os.path.isfile(full) and os.path.splitext(f)[1].lower() in exts:
                        if full not in seen:
                            seen.add(full)
                            clean_name = os.path.splitext(f)[0].replace("-", " ").replace("_", " ").title()
                            if len(clean_name) > 28:
                                clean_name = clean_name[:26] + "…"
                            found.append({
                                "name": clean_name,
                                "filename": f,
                                "path": full,
                                "folder": os.path.basename(d)
                            })
            except Exception:
                pass
    return found

if __name__ == '__main__':
    print(json.dumps(get_wallpapers()))
