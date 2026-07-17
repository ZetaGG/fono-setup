#!/usr/bin/env bash
# F7: Toggle dictation + auto-paste via clipboard + Ctrl+V
# Requires: fono, wl-paste (wl-clipboard), ydotool

OLD_CLIP=$(wl-paste 2>/dev/null)

fono toggle

for i in $(seq 1 50); do
    sleep 0.1
    CLIP=$(wl-paste 2>/dev/null) || continue
    if [ "$CLIP" != "$OLD_CLIP" ] && [ -n "$CLIP" ]; then
        ydotool key 29:1 42:1 47:1 47:0 42:0 29:0
        break
    fi
done
