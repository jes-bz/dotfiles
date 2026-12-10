#!/data/data/com.termux/files/usr/bin/sh
set -eu
export PATH=/data/data/com.termux/files/usr/bin:/system/bin
state="$HOME/.local/state/android-host"
mkdir -p "$state"
exec >> "$state/boot.log" 2>&1
printf '\n%s Starting Android host\n' "$(date -Is)"
termux-wake-lock
sshd -t
if ! pgrep -u "$(id -u)" -x sshd >/dev/null; then
    sshd
fi

# Chromium's PCI probe exits its GPU process when /proc/bus/pci/devices is missing.
: > "$state/pci-devices"
proot-distro login debian --isolated --user jesbz --detach \
    --bind "$state/pci-devices:/proc/bus/pci/devices" \
    -- /usr/local/bin/android-host-start
