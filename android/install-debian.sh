#!/bin/bash
set -euo pipefail

if [ "$(dpkg --print-architecture)" != arm64 ]; then
    printf '%s\n' 'This setup requires an ARM64 Debian container.' >&2
    exit 1
fi

if ! getent passwd jesbz >/dev/null; then
    useradd --create-home --shell /bin/bash jesbz
fi
home=$(getent passwd jesbz | cut -d: -f6)
group=$(id -gn jesbz)
install -d -m 700 -o jesbz -g "$group" "$home/workspace" "$home/.config" "$home/.config/android-host" "$home/.config/android-host/nix"
install -m 644 -o jesbz -g "$group" /mnt/nix/*.nix /mnt/nix/flake.lock "$home/.config/android-host/nix/"
if [ ! -e /nix ]; then
    install -d -m 755 -o jesbz -g "$group" /nix
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y --no-install-recommends ca-certificates curl dbus-x11 fonts-liberation \
    openbox supervisor tigervnc-standalone-server tigervnc-tools x11-utils xauth xz-utils

if ! command -v google-chrome-stable >/dev/null; then
    package=$(mktemp /tmp/google-chrome.XXXXXX.deb)
    trap 'rm -f "$package"' EXIT
    chmod 644 "$package"
    curl --fail --silent --show-error --location --retry 3 \
        https://dl.google.com/linux/direct/google-chrome-stable_current_arm64.deb -o "$package"
    test "$(dpkg-deb -f "$package" Architecture)" = arm64
    apt-get install -y "$package"
fi

install -d -m 755 /etc/android-host
install -d -m 755 /etc/opt/chrome/policies/managed
install -m 644 /mnt/android/chrome-extensions.json /etc/opt/chrome/policies/managed/android-agent-extensions.json
install -m 644 /mnt/android/supervisord.conf /etc/android-host/supervisord.conf
install -m 644 /mnt/android/t3.conf /etc/android-host/t3.conf
install -m 755 /mnt/android/start-browser.sh /usr/local/bin/android-host-start
install -m 755 /mnt/android/chrome-session.sh /usr/local/bin/android-chrome-session
install -m 755 /mnt/android/t3-mesh-watchdog.sh /usr/local/bin/t3-mesh-watchdog
install -m 644 /mnt/android/t3-mesh-watchdog.conf /etc/android-host/t3-mesh-watchdog.conf
