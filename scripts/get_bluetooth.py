#!/usr/bin/env python3
import subprocess
import json
import re

def get_bluetooth_info():
    res = {
        "enabled": False,
        "connected_device": "",
        "devices": []
    }

    # Check power status
    try:
        show_out = subprocess.check_output(["bluetoothctl", "show"], text=True, stderr=subprocess.DEVNULL)
        res["enabled"] = ("Powered: yes" in show_out)
    except Exception:
        pass

    if not res["enabled"]:
        return res

    # Get list of devices
    try:
        dev_out = subprocess.check_output(["bluetoothctl", "devices"], text=True, stderr=subprocess.DEVNULL)
        paired_macs = set()
        for line in dev_out.splitlines():
            line = line.strip()
            # Device XX:XX:XX:XX:XX:XX Name
            m = re.match(r"^Device\s+([0-9A-Fa-f:]+)\s+(.+)$", line)
            if m:
                mac, name = m.group(1), m.group(2)
                paired_macs.add(mac)

        # For each device, check connection state and icon
        for mac in paired_macs:
            try:
                info_out = subprocess.check_output(["bluetoothctl", "info", mac], text=True, stderr=subprocess.DEVNULL)
                connected = ("Connected: yes" in info_out)
                name_match = re.search(r"Name:\s+(.+)", info_out)
                alias_match = re.search(r"Alias:\s+(.+)", info_out)
                icon_match = re.search(r"Icon:\s+(.+)", info_out)
                battery_match = re.search(r"Battery Percentage:\s+0x[0-9a-fA-F]+\s+\((\d+)\)", info_out)

                dev_name = alias_match.group(1) if alias_match else (name_match.group(1) if name_match else mac)
                dev_icon_type = icon_match.group(1).lower() if icon_match else ""
                battery_pct = int(battery_match.group(1)) if battery_match else -1

                if "audio" in dev_icon_type or "headset" in dev_icon_type or "headphone" in dev_icon_type:
                    icon = "󰋋"
                elif "phone" in dev_icon_type:
                    icon = "󰄜"
                elif "mouse" in dev_icon_type or "pointer" in dev_icon_type:
                    icon = "󰍽"
                elif "keyboard" in dev_icon_type:
                    icon = "󰌌"
                elif "computer" in dev_icon_type or "laptop" in dev_icon_type:
                    icon = "󰌢"
                else:
                    icon = "󰂯"

                dev_info = {
                    "mac": mac,
                    "name": dev_name,
                    "connected": connected,
                    "battery": battery_pct,
                    "icon": icon
                }

                if connected:
                    res["connected_device"] = dev_name
                    res["devices"].insert(0, dev_info)
                else:
                    res["devices"].append(dev_info)
            except Exception:
                pass

    except Exception:
        pass

    return res

if __name__ == "__main__":
    print(json.dumps(get_bluetooth_info(), indent=2))
