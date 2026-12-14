#!/bin/bash
# /* ---- 💫 https://github.com/Acacio28 💫 ---- */
# Simple refresh script for waybar

# Kill waybar — digantikan Bar quickshell Bruteon (jangan dihidupkan lagi)
# Bar quickshell auto-reload via FileView watchChanges, tidak perlu restart
pkill -x waybar
sleep 1

# Notifikasi
notify-send "Bar Refreshed" "Warna diperbarui sesuai wallpaper"

exit 0
