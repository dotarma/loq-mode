#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
    echo "Please run ./uninstall.sh as your normal user (it will use sudo for system files)." >&2
    exit 1
fi

echo "==> Disabling user services..."
systemctl --user disable --now loq-awake.service loq-display-sync.service 2>/dev/null || true
rm -f \
    "$HOME/.config/systemd/user/loq-awake.service" \
    "$HOME/.config/systemd/user/loq-display-sync.service" \
    "$HOME/.config/systemd/user/plasma-powerdevil.service.d/no-ddcutil.conf"
systemctl --user daemon-reload
systemctl --user restart plasma-powerdevil.service 2>/dev/null || true

echo "==> Removing system services and configs..."
sudo /usr/local/bin/loq-mode boost-memory off 2>/dev/null || true
sudo systemctl disable --now loq-custom-resume.service loq-power-switch.service 2>/dev/null || true
sudo rm -f \
    /usr/local/bin/loq-mode \
    /usr/local/bin/loq-custom-profile.sh \
    /usr/local/bin/nvrun \
    /etc/loq-mode.conf \
    /etc/scx_loader.toml \
    /etc/modules-load.d/loq-net.conf \
    /etc/sysctl.d/99-loq-tweaks.conf \
    /etc/udev/rules.d/99-lenovo-power.rules \
    /etc/systemd/system/loq-power-switch.service \
    /etc/systemd/system/loq-custom-resume.service

sudo systemctl daemon-reload
sudo udevadm control --reload-rules
sudo sysctl --system >/dev/null

echo "Uninstalled loq-mode cleanly."
