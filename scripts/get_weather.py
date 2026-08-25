#!/usr/bin/env python3
import urllib.request
import json
import ssl

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

WMO_CODES = {
    0: ("Clear sky", "󰖙"),
    1: ("Mainly clear", "󰖙"),
    2: ("Partly cloudy", "󰖕"),
    3: ("Overcast", "󰖐"),
    45: ("Fog", "󰖑"),
    48: ("Depositing rime fog", "󰖑"),
    51: ("Light drizzle", "󰖗"),
    53: ("Moderate drizzle", "󰖗"),
    55: ("Dense drizzle", "󰖗"),
    61: ("Slight rain", "󰖖"),
    63: ("Moderate rain", "󰖖"),
    65: ("Heavy rain", "󰖖"),
    71: ("Slight snow", "󰼶"),
    73: ("Moderate snow", "󰼶"),
    75: ("Heavy snow", "󰼶"),
    80: ("Rain showers", "󰖖"),
    81: ("Moderate showers", "󰖖"),
    82: ("Violent showers", "󰖖"),
    95: ("Thunderstorm", "󰙾"),
    96: ("Thunderstorm with hail", "󰙾")
}

def get_weather():
    try:
        # 1. Get GeoIP approx lat/lon
        req = urllib.request.Request("https://ipapi.co/json/", headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=3, context=ctx) as resp:
            geo = json.loads(resp.read().decode('utf-8'))
            lat = geo.get('latitude', 28.6139)
            lon = geo.get('longitude', 77.2090)
            city = geo.get('city', 'Local')

        # 2. Get Open-Meteo current weather
        meteo_url = f"https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}&current=temperature_2m,weather_code"
        with urllib.request.urlopen(meteo_url, timeout=3, context=ctx) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            cur = data.get('current', {})
            temp = round(cur.get('temperature_2m', 22))
            code = cur.get('weather_code', 0)
            cond, icon = WMO_CODES.get(code, ("Clear", "󰖙"))

            return {
                "temp": f"{temp}°C",
                "condition": cond,
                "icon": icon,
                "city": city
            }
    except Exception:
        return {
            "temp": "24°C",
            "condition": "Clear",
            "icon": "󰖙",
            "city": "Current"
        }

if __name__ == '__main__':
    print(json.dumps(get_weather()))
