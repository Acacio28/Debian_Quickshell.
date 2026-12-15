-- /* ---- 💫 https://github.com/Acacio28 ---- */
local scriptsDir = os.getenv("HOME") .. "/.config/hypr/scripts"
local UserScripts = os.getenv("HOME") .. "/.config/hypr/UserScripts"
local wallDIR = os.getenv("HOME") .. "/Pictures/wallpapers"
local lock = scriptsDir .. "/LockScreen.sh"
local SwwwRandom = UserScripts .. "/WallpaperAutoChange.sh"
local livewallpaper = ""

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/xdg-desktop-portal")
    hl.exec_cmd("[ -x $HOME/.local/bin/hyprpm-plugins-setup.sh ] && $HOME/.local/bin/hyprpm-plugins-setup.sh")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("awww restore || true")
    hl.exec_cmd("if [ -f ~/.cache/wal/wal ]; then wallust run \"$(cat ~/.cache/wal/wal)\"; fi")
    hl.exec_cmd(scriptsDir .. "/wallhook.sh")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd(scriptsDir .. "/Dropterminal.sh kitty &")
    hl.exec_cmd(scriptsDir .. "/Polkit.sh")
    hl.exec_cmd("nm-applet --indicator")
    -- swaync dimatikan: daemon notifikasi dipegang quickshell Bruteon
    -- (pop-up + panel bell di bar). Kembalikan baris ini + matikan qs
    -- bila ingin notifikasi swaync lagi.
    -- hl.exec_cmd("swaync")
    hl.exec_cmd("blueman-applet")
    -- waybar digantikan Bar quickshell Bruteon (bar-only shell.qml)
    -- hl.exec_cmd("waybar")
    hl.exec_cmd("qs")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("/usr/lib/xdg-desktop-portal-kde")
    hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/NotifySound.sh")
    -- On-screen keyboard daemon: shows wvkbd when the 2-in-1 is flipped to tablet mode
    hl.exec_cmd(scriptsDir .. "/TabletMode.sh")
end)
