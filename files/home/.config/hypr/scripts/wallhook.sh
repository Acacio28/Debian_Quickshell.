#!/bin/bash
# wallhook.sh — deteksi perubahan wallpaper awww → regenerasi warna matugen
#
# awww menulis path wallpaper aktif ke ~/.cache/awww/<ver>/<output>
# setiap kali gambar diganti (termasuk live preview CardPaper).
# Script ini polling ringan (1s), debounce 1 siklus, lalu:
#   1. update ~/.cache/wal/wal (pipeline wallust login)
#   2. matugen image <path> (warna bar/starship/rofi/kitty ikut wallpaper)
#
# Dijalankan dari Startup_Apps.lua saat Hyprland start.

CACHE_DIR="$HOME/.cache/awww"
WAL_FILE="$HOME/.cache/wal/wal"
DEBOUNCE=1

# path awal = wallpaper yang sudah terpasang
read_wall() {
    # file cache format: "<crop><filter><path>" (bisa ada null byte)
    cat "$CACHE_DIR"/*/* 2>/dev/null | tr -d '\0' | grep -oE '/[^[:space:]]+\.(jpe?g|png|webp|gif|mp4|webm|mkv|mov)' | tail -1
}

last="$(read_wall)"
[ -n "$last" ] && printf '%s' "$last" > "$WAL_FILE"

pending=""
stable=0

while true; do
    cur="$(read_wall)"
    if [ -n "$cur" ] && [ "$cur" != "$last" ]; then
        if [ "$cur" = "$pending" ]; then
            stable=$((stable + 1))
            if [ "$stable" -ge "$DEBOUNCE" ]; then
                last="$cur"
                pending=""
                stable=0
                printf '%s' "$last" > "$WAL_FILE"
                matugen image "$last" -q >/dev/null 2>&1 || true
            fi
        else
            pending="$cur"
            stable=0
        fi
    else
        pending=""
        stable=0
    fi
    sleep 1
done
