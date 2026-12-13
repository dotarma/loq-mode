# loq-mode

Dual-mode Linux power, thermal, scheduler, and GPU offload toolkit for **Lenovo LOQ 15ARP10E** (**AMD Ryzen 7 7735HS + NVIDIA GeForce RTX 4050 Mobile 65W + 144Hz eDP**, tested on Nobara 44 / Fedora 44 with KDE Plasma 6 Wayland and Linux 7.3+).

- **Plugged In (`AC`)**: Unleashes full gaming hardware ceilings (**59W/70W CPU TDP**, **65W RTX 4050 TGP**, **4.83 GHz Boost**, **144Hz**, **`scx_lavd` Gaming**, low-latency PCIe/WiFi/Audio, BBR + CAKE).
- **Unplugged (`Battery`)**: Transforms into a cool, quiet ultrabook (**Lenovo `low-power` WMI**, **EPP `power`**, **Boost OFF -> 3.20 GHz cap / 407 MHz idle**, **60Hz + AMD ABM**, **`scx_lavd` PowerSave**, PCIe ASPM **`powersupersave`**, WiFi/Audio/NVMe Runtime PM, RTX 4050 D3cold).
- **Extras**:
  - **Post-sleep brightness recovery** (`loq-mode resume` / `loq-mode fix-brightness` + `POWERDEVIL_NO_DDCUTIL=1`)
  - **Keep Monitor Awake** (`loq-mode awake on|off|toggle`) — blocks screen lock, monitor off, and auto-sleep persistently across reboots
  - **Boost Memory `[experimental]`** (`loq-mode boost-memory`) — dedicates ~50% physical RAM via cgroup v2 (`memory.low`, `swap.max=0`, `io.weight=1000`) + large dirty page cache (`dirty_ratio=60%`) + 128 MiB TCP receive buffers to 1 high-speed download process
  - **Battery Conservation Mode** (`loq-mode conserve on|off`, default **OFF / charge to 100%**)
  - **`nvrun`** — strict RTX 4050 offload wrapper (`MESA_VK_DEVICE_SELECT=10de:28a1!`, `DXVK/VKD3D`, `PROTON_ENABLE_NVAPI=1`, `gamemoderun`), with automatic Steam Flatpak support

## Repository Layout

```text
bin/
  loq-mode                                # Main CLI & dual-mode manager
  loq-custom-profile.sh                   # Compatibility wrapper -> loq-mode ac
  nvrun                                   # Strict RTX 4050 + GameMode launcher
etc/
  loq-mode.conf                           # Persistent default config (CONSERVE=0)
  scx_loader.toml                         # sched_ext scx_lavd loader config
  modules-load.d/loq-net.conf             # Boot-load tcp_bbr & sch_cake
  sysctl.d/99-loq-tweaks.conf             # NMI watchdog off, BBR+CAKE, ZRAM tuning
  udev/rules.d/99-lenovo-power.rules      # Auto-switch on AC plug/unplug (ADP0)
  systemd/system/loq-power-switch.service # Triggered by udev on AC change
  systemd/system/loq-custom-resume.service# Re-apply mode + brightness fix on boot/wake
user-systemd/
  loq-awake.service                       # Keep Monitor Awake user service
  loq-display-sync.service                # KDE Wayland login 144Hz/60Hz sync
  plasma-powerdevil.service.d/no-ddcutil.conf # Prevents PowerDevil i2c EACCES sleep stall
install.sh                                # One-command installer
uninstall.sh                              # Clean uninstaller
```

## Installation

```bash
git clone https://github.com/dotarma/loq-mode.git
cd loq-mode
./install.sh
```

## Usage

```bash
# Dashboard
loq-mode status

# Power Modes
loq-mode auto                 # Auto-detect AC Gaming vs Battery Ultrabook
loq-mode ac                   # Force AC Max Gaming (65W GPU, 59/70W CPU, 144Hz, lavd gaming)
loq-mode battery              # Force Battery Ultrabook (low-power, 3.2GHz cap, 60Hz, lavd powersave)
loq-mode balanced             # Balanced profile

# Battery Conservation Mode (default: OFF / 100%)
loq-mode conserve on          # Cap charge ~80% (persisted in /etc/loq-mode.conf)
loq-mode conserve off         # Charge to 100%

# Keep Monitor Awake (no sudo needed; persists across reboots until turned off)
loq-mode awake on
loq-mode awake off
loq-mode awake toggle
loq-mode awake status

# Post-Sleep Brightness Recovery
loq-mode fix-brightness

# [EXPERIMENTAL] Boost Memory for High-Speed Downloads (higher RAM usage for max speed)
loq-mode boost-memory run aria2c -x 16 -s 16 "https://example.com/file.iso"
loq-mode boost-memory on steam
loq-mode boost-memory status
loq-mode boost-memory off

# Force RTX 4050 + GameMode (Steam Launch Options)
nvrun %command%
```

## Notes

- Built specifically for **Lenovo LOQ 15ARP10E** (`lenovo-wmi-gamezone`, `lenovo-wmi-other`, `ideapad_acpi`, `amd-pstate-epp`, RTX 4050 PCI ID `10de:28a1`). If adapting to another Lenovo model, verify your WMI limits in `/sys/class/firmware-attributes/lenovo-wmi-other-0/attributes/` and GPU PCI ID in `bin/nvrun`.
- Requires: `power-profiles-daemon`, `scx-scheds`, `scx-tools` (`scxctl` + `scx_loader`), `kscreen-doctor` (KDE Plasma 6), `iw`, `kde-inhibit`.
