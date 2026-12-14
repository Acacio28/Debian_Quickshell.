import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "./bar"
import "./applets"
import "./services"
import "./components"

// ══════════════════════════════════════════════════════
//  Bruteon BAR ONLY — tanpa shell penuh
//  Hanya Bar + applet yang dirujuk langsung dari bar.
//  Sisanya (lockscreen, dashboard, wallpaper switcher,
//  search, clipboard, screenshot, nowplaying, settings,
//  window switcher, WallReveal) TIDAK dimuat — pakai
//  Hyprland/rofi/swaync untuk itu.
//  Full version: shell-full.qml
// ══════════════════════════════════════════════════════
ShellRoot {
    id: root

    // ── Bar ───────────────────────────────────────────
    Bar { id: bar }

    // ── Applet yang dibuka dari tombol bar ────────────
    Powermenu { id: powermenuApplet }
    Bluetooth { id: bluetoothApplet }
    Wifi { id: wifiApplet }
    Tasks { id: tasksApplet }
    Notifications { id: notifsApplet }
    ExpandedClock { id: expandedClockApplet }
}
