#!/usr/bin/env bash
# Bruteon on Debian 13 (trixie) — installer
# Adapted from https://github.com/Darkkal44/Bruteon (Arch installer) for Debian.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
FILES="$ROOT/files"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$HOME/.bruteon-backup/$STAMP"

yes=0 dry=0 packages=1 system=1 login=1

usage() {
    cat <<'TXT'
Usage: ./install.sh [options]
  --yes            no questions, take the defaults
  --dry-run        show what would happen, change nothing
  --no-packages    only copy files and build the theme (skip apt)
  --no-system      skip services and login screen changes
  --no-sddm-theme  keep the current login screen theme
TXT
}

for arg in "$@"; do
    case "$arg" in
        --yes) yes=1 ;;
        --dry-run) dry=1 ;;
        --no-packages) packages=0 ;;
        --no-system) system=0 ;;
        --no-sddm-theme) login=0 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $arg"; usage; exit 1 ;;
    esac
done

step() { printf '\n\033[1m:: %s\033[0m\n' "$1"; }
warn() { printf '\033[33m!! %s\033[0m\n' "$1"; }
die() { printf '\033[31mxx %s\033[0m\n' "$1"; exit 1; }
run() { if [[ $dry == 1 ]]; then echo "would run: $*"; else "$@"; fi; }
ask() {
    [[ $yes == 1 || $dry == 1 ]] && { [[ "$2" == y ]]; return; }
    local reply
    read -rp "$1 [$([[ $2 == y ]] && echo Y/n || echo y/N)] " reply
    reply="${reply:-$2}"
    [[ "$reply" =~ ^[Yy] ]]
}

[[ $EUID -ne 0 ]] || die "run this as your normal user, not root"
[[ -d "$FILES/home" ]] || die "no files/home folder, clone the whole repository first"

# ---------------------------------------------------------------- checks
check() { command -v "$1" >/dev/null 2>&1; }
missing=()
for c in matugen awww awww-daemon magick quickshell hypridle hyprpicker python3; do
    check "$c" || missing+=("$c")
done
if [[ ${#missing[@]} -gt 0 ]]; then
    warn "missing tools: ${missing[*]}"
    warn "install them first — see packages/debian.txt and the README"
    ask "continue anyway?" n || exit 1
fi

# ---------------------------------------------------------------- packages
if [[ $packages == 1 ]]; then
    step "Installing apt packages"
    pkgs="$(grep -vE '^\s*(#|$)' "$ROOT/packages/debian.txt" | grep -v '^sudo apt' | tr '\n' ' ')"
    # shellcheck disable=SC2086
    run sudo apt-get install -y -t trixie-backports quickshell hyprpicker hypridle xdg-desktop-portal-hyprland
    # shellcheck disable=SC2086
    run sudo apt-get install -y $pkgs
fi

# ---------------------------------------------------------------- backup + copy
step "Copying the configs (old ones go to $BACKUP)"
keep() {
    [[ -e "$1" || -L "$1" ]] || return 0
    local rel="${1#"$HOME"/}"
    run mkdir -p "$BACKUP/$(dirname "$rel")"
    run cp -a "$1" "$BACKUP/$rel"
}
while IFS= read -r -d '' file; do
    rel="${file#"$FILES/home/"}"
    [[ "$rel" == .config/quickshell/assets/avatar.png && -e "$HOME/$rel" ]] && continue
    keep "$HOME/$rel"
    run mkdir -p "$(dirname "$HOME/$rel")"
    run cp -a "$file" "$HOME/$rel"
done < <(find "$FILES/home" \( -type f -o -type l \) -not -path "$FILES/home/Pictures/*" -print0)

seed() {
    local file="$HOME/.config/quickshell/data/$1"
    [[ -e "$file" ]] && return 0
    if [[ $dry == 1 ]]; then echo "would create: $file"; else echo "$2" > "$file"; fi
}
seed state.json '{}'
seed tasks.json '{"items": []}'
seed events.json '{"events": {}}'
seed notification_history.json '{"notifications": []}'
seed launch_history.json '{"launches": []}'

# ---------------------------------------------------------------- screens
screens() {
    local dir name w h best_w=0 best_h=0 mode scale line m
    local out="$HOME/.local/share/bruteon/monitor"
    local -a lines=() modes
    for dir in /sys/class/drm/card*-*; do
        [[ -r "$dir/status" && "$(cat "$dir/status")" == connected && -r "$dir/modes" ]] || continue
        name="${dir#/sys/class/drm/card*-}"
        mapfile -t modes < "$dir/modes"
        [[ ${#modes[@]} -gt 0 && -n "${modes[0]}" ]] || continue
        IFS=x read -r w h <<< "${modes[0]}"
        mode=preferred
        if (( w >= 3000 )); then scale=2; else scale=1; fi
        lines+=("$name $mode $scale")
    done
    if [[ ${#lines[@]} -gt 0 ]]; then
        if [[ $dry == 1 ]]; then printf 'would detect screens: %s\n' "${lines[*]}"
        else
            mkdir -p "$(dirname "$out")"
            printf '%s\n' "${lines[@]}" > "$out"
        fi
    else
        warn "no connected screen found, Hyprland will pick its own settings"
        run rm -f "$out"
    fi
}
step "Detecting screens"
screens

# ---------------------------------------------------------------- wallpapers
default="$(cat "$FILES/wallpaper")"
run mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Videos" "$HOME/Downloads" "$HOME/Music" "$HOME/.config/mpd/playlists"
run cp -rn "$FILES/home/Pictures/Wallpapers/." "$HOME/Pictures/Wallpapers/" || true
[[ -e "$HOME/Pictures/Wallpapers/$default" ]] || run cp "$FILES/home/Pictures/Wallpapers/$default" "$HOME/Pictures/Wallpapers/"
run chmod +x "$HOME"/.local/bin/fetch "$HOME"/.local/bin/hypr-record.sh "$HOME"/.local/bin/hypr-record-region.sh "$HOME"/.local/bin/screenshot.sh "$HOME"/.config/quickshell/scripts/*.sh

# ---------------------------------------------------------------- theme
theme() {
    local wall="$HOME/Pictures/Wallpapers/$default" index mode=light q="$HOME/.config/quickshell"
    index="$(cat "$FILES/color_index")"
    grep -q '"themeMode": *1' "$q/data/settings.json" 2>/dev/null && mode=dark
    mkdir -p "$HOME/.cache/quickshell" "$HOME/.config/alacritty" "$HOME/.config/fish/conf.d" "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
    cp -f "$wall" "$HOME/.cache/current_wallpaper"
    matugen image "$wall" --mode dark --type scheme-tonal-spot --source-color-index "$index" </dev/null ||
        { index=0; matugen image "$wall" --mode dark --type scheme-tonal-spot --source-color-index 0 </dev/null; }
    echo "$index" > "$HOME/.cache/quickshell/color_index"
    python3 "$q/scripts/wall_accents.py" "$wall" "$q/data/colors.json" || warn "wallpaper accents failed"
    magick "$wall" -resize 25% -blur 0x16 "$HOME/.cache/current_wallpaper_blur.png" || true
    env -u HYPRLAND_INSTANCE_SIGNATURE -u WAYLAND_DISPLAY dbus-run-session -- "$q/scripts/apply_mode.sh" "$mode" force || warn "apply_mode failed (normal if no session bus)"
}

step "Building the colour theme from the wallpaper"
if [[ $dry == 1 ]]; then
    echo "would generate colours from $default"
else
    theme
    command -v fc-cache >/dev/null && fc-cache -f >/dev/null
fi

# ---------------------------------------------------------------- plugins
step "Window title bars (hyprbars via hyprpm)"
if check hyprpm; then
    if [[ ! -e "$HOME/.local/share/bruteon/hyprbars.done" ]]; then
        run sudo apt-get install -y liblua5.4-dev || warn "liblua5.4-dev failed"
        if [[ $dry == 1 ]]; then echo "would enable hyprbars"
        else
            hyprpm add https://github.com/hyprwm/hyprland-plugins >/dev/null 2>&1 || true
            hyprpm enable hyprbars >/dev/null 2>&1 && touch "$HOME/.local/share/bruteon/hyprbars.done" || warn "hyprbars enable failed — run: hyprpm enable hyprbars"
        fi
    fi
else
    warn "hyprpm not found — title bars skipped"
fi

# ---------------------------------------------------------------- services + login
enable() { run sudo systemctl enable "$1" || warn "could not enable $1"; }

if [[ $system == 1 ]]; then
    step "Enabling services"
    enable NetworkManager.service
    enable bluetooth.service
    enable fstrim.timer
    run systemctl --user enable mpd.service 2>/dev/null || warn "enable mpd later: systemctl --user enable mpd"
    if ! pgrep -x mpd-mpris >/dev/null 2>&1; then
        run setsid -f "$HOME/.local/bin/mpd-mpris" -no-instance >/dev/null 2>&1 || true
    fi

    step "Setting up the login screen"
    if [[ -e /etc/systemd/system/display-manager.service ]] && ! systemctl is-enabled --quiet sddm.service 2>/dev/null; then
        warn "another login manager is already enabled, leaving it alone"
    else
        enable sddm.service
    fi
    if [[ $login == 1 && -f "$FILES/sddm_theme" ]]; then
        name="$(cat "$FILES/sddm_theme")"
        if [[ "$name" == bruteon ]]; then
            run sudo bash "$FILES/sddm/bruteon/setup.sh" || warn "login theme setup failed"
        fi
    fi
fi

step "Done"
echo "Log out and choose Hyprland on the login screen."
echo "Old configs are safe in: $BACKUP"
