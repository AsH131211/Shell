#!/usr/bin/env bash
if pgrep -x "quickshell" > /dev/null; then
    "$HOME/.config/quickshell/ipc.sh" launcher toggle
else
    "$HOME/.config/rofi/toggle-rofi.sh"
fi
