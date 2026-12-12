#!/usr/bin/env bash
# Screenshot
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
out="$dir/shot-$(date +%Y%m%d-%H%M%S).png"
if [[ "${1:-}" == "region" ]]; then
    hyprpicker -r -z &
    pid=$!
    sleep 0.2
    geo="$(slurp)" || { kill "$pid" 2>/dev/null; exit 0; }
    grim -g "$geo" "$out"
    kill "$pid" 2>/dev/null
else
    grim "$out"
fi
wl-copy --type image/png < "$out"

# Show the Copy / Save / Delete popup (Quickshell)
qs ipc -p "$HOME/.config/quickshell/shell.qml" call shot popup "$out" >/dev/null 2>&1 || true
