#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(id -u)" -eq 0 ]; then
    echo "Please run ./install.sh as your normal user (it will use sudo for system files)." >&2
    exit 1
fi

echo "==> Installing system binaries and configs (sudo required)..."
sudo install -m 755 "$REPO_DIR/bin/loq-mode" /usr/local/bin/loq-mode
sudo install -m 755 "$REPO_DIR/bin/loq-custom-profile.sh" /usr/local/bin/loq-custom-profile.sh
sudo install -m 755 "$REPO_DIR/bin/nvrun" /usr/local/bin/nvrun

sudo install -m 644 "$REPO_DIR/etc/loq-mode.conf" /etc/loq-mode.conf
sudo install -m 644 "$REPO_DIR/etc/scx_loader.toml" /etc/scx_loader.toml
sudo install -m 644 "$REPO_DIR/etc/modules-load.d/loq-net.conf" /etc/modules-load.d/loq-net.conf
sudo install -m 644 "$REPO_DIR/etc/sysctl.d/99-loq-tweaks.conf" /etc/sysctl.d/99-loq-tweaks.conf
sudo install -m 644 "$REPO_DIR/etc/udev/rules.d/99-lenovo-power.rules" /etc/udev/rules.d/99-lenovo-power.rules
sudo install -m 644 "$REPO_DIR/etc/systemd/system/loq-power-switch.service" /etc/systemd/system/loq-power-switch.service
sudo install -m 644 "$REPO_DIR/etc/systemd/system/loq-custom-resume.service" /etc/systemd/system/loq-custom-resume.service

echo "==> Loading network modules and applying sysctl..."
sudo modprobe tcp_bbr 2>/dev/null || true
sudo modprobe sch_cake 2>/dev/null || true
sudo sysctl --system >/dev/null

echo "==> Enabling system services and reloading udev..."
sudo systemctl daemon-reload
sudo systemctl enable scx_loader.service loq-custom-resume.service
sudo systemctl restart scx_loader.service || true
sudo udevadm control --reload-rules

echo "==> Installing user systemd units..."
mkdir -p "$HOME/.config/systemd/user/plasma-powerdevil.service.d"
install -m 644 "$REPO_DIR/user-systemd/loq-awake.service" "$HOME/.config/systemd/user/loq-awake.service"
install -m 644 "$REPO_DIR/user-systemd/loq-display-sync.service" "$HOME/.config/systemd/user/loq-display-sync.service"
install -m 644 "$REPO_DIR/user-systemd/plasma-powerdevil.service.d/no-ddcutil.conf" \
    "$HOME/.config/systemd/user/plasma-powerdevil.service.d/no-ddcutil.conf"

systemctl --user daemon-reload
systemctl --user enable loq-display-sync.service
systemctl --user restart plasma-powerdevil.service 2>/dev/null || true

if command -v flatpak >/dev/null 2>&1 && flatpak info com.valvesoftware.Steam >/dev/null 2>&1; then
    echo "==> Detected Steam Flatpak; installing nvrun inside sandbox..."
    STEAM_BIN="$HOME/.var/app/com.valvesoftware.Steam/.local/bin"
    mkdir -p "$STEAM_BIN"
    install -m 755 "$REPO_DIR/bin/nvrun" "$STEAM_BIN/nvrun"
    flatpak override --user \
        --env="PATH=${STEAM_BIN}:/app/bin:/app/utils/bin:/usr/bin" \
        com.valvesoftware.Steam
fi

echo "==> Applying current AC/Battery profile..."
sudo /usr/local/bin/loq-mode auto
/usr/local/bin/loq-mode status
echo "Done! Run 'loq-mode help' to see all commands."
