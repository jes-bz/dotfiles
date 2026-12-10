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
proot-distro login debian --isolated --user jesbz --detach -- /usr/local/bin/android-host-start
