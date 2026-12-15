#!/usr/bin/env bash
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST=/usr/share/sddm/themes/acacio
LIVE=/var/lib/acacio

if [[ $EUID -ne 0 || -z "${SUDO_USER:-}" || "$SUDO_USER" == root ]]; then
    echo "run with: sudo bash $0"
    exit 1
fi

install -d -m 755 "$DEST"
for file in Main.qml Cap.qml Key.qml metadata.desktop theme.conf preview.jpg setup.sh; do
    [[ -f "$SRC/$file" ]] && install -m 644 "$SRC/$file" "$DEST/$file"
done

install -d -m 755 -o "$SUDO_USER" -g "$(id -gn "$SUDO_USER")" "$LIVE"
sudo -u "$SUDO_USER" -H sh -c 'python3 "$HOME/.config/quickshell/scripts/sddm_sync.py" /var/lib/acacio'

for file in theme.conf.user bg.jpg avatar.png; do
    ln -sfn "$LIVE/$file" "$DEST/$file"
done

install -d -m 755 /etc/sddm.conf.d
printf '[Theme]\nCurrent=acacio\n' > /etc/sddm.conf.d/theme.conf
# Keyboard virtual: hanya muncul saat field password diklik (guard di Main.qml)
install -m 644 "$SRC/virtualkbd.conf" /etc/sddm.conf.d/virtualkbd.conf
if [[ -f /etc/sddm.conf ]] && grep -q '^Current=' /etc/sddm.conf; then
    sed -i.bruteon-backup 's/^Current=.*/Current=acacio/' /etc/sddm.conf
fi
echo "acacio installed, it now follows your wallpaper and avatar"
