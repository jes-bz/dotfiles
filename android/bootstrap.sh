#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
if [ "$(uname -m)" != aarch64 ]; then
    printf '%s\n' 'This setup requires an ARM64 Android phone.' >&2
    exit 1
fi

pkg install -y openssh proot-distro

install -m 755 "$repo/android/blackout.sh" "$PREFIX/bin/blackout"
install -d -m 700 "$HOME/.termux"
if [ ! -e "$HOME/.termux/termux.properties" ]; then
    install -m 600 "$repo/android/termux.properties" "$HOME/.termux/termux.properties"
fi
if ! proot-distro login debian --isolated -- /bin/true; then
    proot-distro install debian:13
fi

proot-distro login debian --isolated --bind "$repo:/mnt" -- /bin/bash /mnt/android/install-debian.sh
install -d -m 700 "$HOME/.termux/boot"
install -m 700 "$repo/android/start-host.sh" "$HOME/.termux/boot/10-android-host"
"$HOME/.termux/boot/10-android-host"
