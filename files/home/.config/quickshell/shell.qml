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

    // ── GlobalShortcut: jembatan keybind Hyprland ─────
    //  Hyprland: hl.dsp.global("quickshell:<name>")
    //  men-toggle flag AppState yang sama seperti klik
    //  tombol di bar (AppState.panelFlags hanya satu yang
    //  boleh terbuka pada satu waktu via closeOthers).
    Instantiator {
        model: [
            { name: "power",        description: "Toggle Power Menu",      flag: "powerOpen" },
            { name: "wifi",         description: "Toggle Wifi Applet",     flag: "wifiOpen" },
            { name: "bluetooth",    description: "Toggle Bluetooth Applet",flag: "bluetoothOpen" },
            { name: "tasks",        description: "Toggle Tasks",           flag: "tasksOpen" },
            { name: "notifications",description: "Toggle Notifications",   flag: "notificationsOpen" },
            { name: "clock",        description: "Toggle Calendar Clock",  flag: "clockOpen" }
        ]

        delegate: GlobalShortcut {
            required property var modelData
            name: modelData.name
            description: modelData.description
            onPressed: AppState[modelData.flag] = !AppState[modelData.flag]
        }
    }
}
