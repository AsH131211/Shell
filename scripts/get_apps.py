#!/usr/bin/env python3
import os
import configparser
import json

def get_installed_apps():
    apps = []
    paths = ['/usr/share/applications', os.path.expanduser('~/.local/share/applications')]
    seen = set()

    for p in paths:
        if not os.path.exists(p):
            continue
        for f in sorted(os.listdir(p)):
            if not f.endswith('.desktop'):
                continue
            fp = os.path.join(p, f)
            try:
                cfg = configparser.ConfigParser(interpolation=None)
                cfg.read(fp, encoding='utf-8')
                if 'Desktop Entry' not in cfg:
                    continue
                entry = cfg['Desktop Entry']
                if entry.getboolean('NoDisplay', fallback=False):
                    continue
                name = entry.get('Name', '').strip()
                exec_cmd = entry.get('Exec', '').strip()
                icon = entry.get('Icon', '').strip()
                comment = entry.get('Comment', '').strip()
                categories = entry.get('Categories', '').strip()
                if not name or not exec_cmd:
                    continue
                # Clean %f, %u, etc. arguments
                exec_cleaned = ' '.join([x for x in exec_cmd.split() if not x.startswith('%')])
                if name.lower() in seen:
                    continue
                seen.add(name.lower())
                apps.append({
                    'name': name,
                    'exec': exec_cleaned,
                    'icon': icon,
                    'comment': comment,
                    'categories': categories
                })
            except Exception:
                pass

    apps.sort(key=lambda x: x['name'].lower())
    return apps

if __name__ == '__main__':
    print(json.dumps(get_installed_apps()))
