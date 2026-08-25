#!/usr/bin/env bash
# Quickshell IPC Helper

TARGET="$1"
ACTION="$2"
PARAM="$3"

if [ -z "$TARGET" ]; then
    echo "Usage: $0 <target> <action> [param]"
    exit 1
fi

if [ -n "$PARAM" ]; then
    quickshell ipc -p "$HOME/.config/quickshell/shell.qml" call "$TARGET" "$ACTION" "$PARAM" 2>/dev/null || quickshell ipc call "$TARGET" "$ACTION" "$PARAM"
else
    quickshell ipc -p "$HOME/.config/quickshell/shell.qml" call "$TARGET" "$ACTION" 2>/dev/null || quickshell ipc call "$TARGET" "$ACTION"
fi
