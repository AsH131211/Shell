#!/usr/bin/env python3
import subprocess
import json
import re

def get_wifi_info():
    res = {
        "enabled": False,
        "connected": False,
        "active_ssid": "",
        "networks": []
    }

    # Check if radio is enabled
    try:
        radio_out = subprocess.check_output(["nmcli", "radio", "wifi"], text=True).strip()
        res["enabled"] = (radio_out.lower() == "enabled")
    except Exception:
        pass

    if not res["enabled"]:
        return res

    # Get Wi-Fi list
    try:
        out = subprocess.check_output([
            "nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list"
        ], text=True)

        seen_ssids = set()
        for line in out.splitlines():
            line = line.strip()
            if not line:
                continue
            
            # nmcli -t escapes colons with backslashes
            parts = re.split(r'(?<!\\):', line)
            if len(parts) >= 4:
                in_use = parts[0].strip() == "*"
                ssid = parts[1].replace(r'\:', ':').strip()
                signal_str = parts[2].strip()
                security = parts[3].replace(r'\:', ':').strip()

                if not ssid or ssid == "--":
                    continue
                if ssid in seen_ssids:
                    continue
                seen_ssids.add(ssid)

                signal = int(signal_str) if signal_str.isdigit() else 50
                
                # Choose signal icon
                if signal >= 75:
                    icon = "󰤨"
                elif signal >= 50:
                    icon = "󰤥"
                elif signal >= 25:
                    icon = "󰤢"
                else:
                    icon = "󰤟"

                is_secure = bool(security and security.lower() != "--" and "open" not in security.lower())

                net_info = {
                    "ssid": ssid,
                    "in_use": in_use,
                    "signal": signal,
                    "security": security if security and security != "--" else "Open",
                    "is_secure": is_secure,
                    "icon": icon
                }

                if in_use:
                    res["connected"] = True
                    res["active_ssid"] = ssid
                    # Insert active network first
                    res["networks"].insert(0, net_info)
                else:
                    res["networks"].append(net_info)

    except Exception:
        pass

    return res

if __name__ == "__main__":
    print(json.dumps(get_wifi_info(), indent=2))
