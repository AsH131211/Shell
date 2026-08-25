#!/usr/bin/env bash
# Quickshell Toggle Script for Niri

if pgrep -x "quickshell" > /dev/null; then
    pkill -x "quickshell"
else
    quickshell -d -p "$HOME/.config/quickshell/shell.qml"
fi
