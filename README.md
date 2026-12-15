# Debian_Quickshell.

Hyprland desktop dengan **Quickshell** panel neo-brutalism di **Debian 13 (trixie)** —
porting dari [Darkkal44/Bruteon](https://github.com/Darkkal44/Bruteon) yang aslinya ditujukan
untuk Arch Linux.

Warna tema otomatis di-generate dari wallpaper via **matugen**, wallpaper ditampilkan oleh
**awww**, login screen memakai theme **SDDM Bruteon** yang mengikuti wallpaper.

## Fitur

- Panel Quickshell neo-brutalism (bar atas, status island, Tasks, Pomodoro, lockscreen)
- Tema Material You otomatis dari wallpaper (matugen → quickshell, alacritty, fish, starship, nvim, GTK)
- Window title bars via plugin **hyprbars**
- Wallpaper daemon **awww** dengan transisi fade
- mpd + ncmpcpp + mpd-mpris untuk musik
- SDDM theme Bruteon (mengikuti wallpaper & avatar)

## Instalasi (Debian 13)

```bash
git clone "https://github.com/Acacio28/Debian_Quickshell." && cd Debian_Quickshell.
./install.sh
```

Installer akan: memasang paket apt, backup config lama ke `~/.bruteon-backup/<timestamp>`,
copy files, mendeteksi layar, dan membangun tema dari wallpaper.

### Dependensi yang tidak ada di apt

Beberapa tool harus dipasang manual (lihat juga komentar di `packages/debian.txt`):

| Tool | Cara install |
|---|---|
| `matugen` | [GitHub release](https://github.com/InioX/matugen/releases) → `sudo install -m755 matugen /usr/local/bin/` |
| `awww` + `awww-daemon` | `cargo install --git https://codeberg.org/LGFae/awww --locked awww` + patch daemon (lihat bawah) |
| `mpd-mpris` | `GOBIN=$HOME/.local/bin go install github.com/natsukagami/mpd-mpris/cmd/...@latest` |
| `gpu-screen-recorder` | `flatpak install -y flathub com.dec05eba.gpu_screen_recorder` (untuk Super+Z) |
| `hyprbars` | `sudo apt install liblua5.4-dev` lalu `hyprpm add https://github.com/hyprwm/hyprland-plugins && hyprpm enable hyprbars` |

#### Building awww-daemon (patch rustix)

Versi `awww` hanya memasang binary client. Daemon-nya gagal compile karena 3 pemanggilan
`rustix::stdio::stdout/stderr` yang jadi `unsafe` di rustix baru:

```bash
git clone https://codeberg.org/LGFae/awww && cd awww
# bungkus 3 lokasi ini dengan unsafe { ... }:
#   daemon/src/cli.rs  : let stdout = rustix::stdio::stdout();   (2 tempat)
#   daemon/src/main.rs : let stderr = rustix::stdio::stderr();
cargo install --path daemon --locked
sudo ln -sf ~/.cargo/bin/awww{,-daemon} /usr/local/bin/
```

## Catatan Debian

- `quickshell`, `hyprpicker`, `hypridle`, `xdg-desktop-portal-hyprland` diambil dari
  **trixie-backports** (`apt install -t trixie-backports ...`)
- QML Bruteon asli memakai fungsi bernama `short` — ditolak oleh parser QML quickshell 0.3.0
  Debian. Sudah di-rename jadi `shorten` di `services/IslandService.qml` (patch ini ikut
  disertakan di repo ini)
- Installer asli Bruteon hanya mendukung Arch (`pacman`); installer di sini versi Debian
- Config Hyprland memakai format Lua native (Hyprland custom build), sama seperti Bruteon

## Keybinds utama

| Key | Aksi |
|---|---|
| `Super + Return` | Terminal (alacritty + fish) |
| `Super + E` | File manager (Thunar) |
| `Super + Shift + W` | Firefox |
| `Super + S` / `Super + Shift + S` | Screenshot region / layar penuh |
| `Super + Z` / `Super + Shift + Z` | Rekam layar / region |
| `Super + L` | Lock screen |

## Struktur repo

```
files/
  wallpaper              # wallpaper default
  color_index            # indeks warna sumber untuk matugen
  sddm/                  # theme login SDDM (bruteon lama + acacio; acacio: keyboard virtual hanya saat diklik)
  home/                  # dit-copy ke ~/
    .config/             # quickshell, hypr, matugen, alacritty, fish, mpd, nvim, ...
    .local/bin/          # fetch, screenshot.sh, hypr-record*.sh
    Pictures/Wallpapers/ # koleksi wallpaper
packages/debian.txt      # daftar paket apt + catatan tool non-apt
install.sh               # installer Debian
```

## Kredit

- [Darkkal44/Bruteon](https://github.com/Darkkal44/Bruteon) — tema, panel Quickshell, dan
  installer asli (GPL-3.0)
- [InioX/matugen](https://github.com/InioX/matugen), [LGFae/awww](https://codeberg.org/LGFae/awww),
  [natsukagami/mpd-mpris](https://github.com/natsukagami/mpd-mpris)
