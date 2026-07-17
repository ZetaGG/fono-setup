#!/usr/bin/env bash
# F8: Toggle voice assistant press/release
# Requires: fono

STATE_FILE="/tmp/fono-assistant-state"

if [ -f "$STATE_FILE" ]; then
    rm -f "$STATE_FILE"
    fono assistant release
else
    touch "$STATE_FILE"
    fono assistant press
fi
