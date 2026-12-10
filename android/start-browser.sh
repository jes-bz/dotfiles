#!/bin/sh
set -eu
umask 077
state="$HOME/.local/state/s23-host"
install -d -m 700 "$state" "$HOME/.config/tigervnc"
exec 9>"$state/launcher.lock"
flock -n 9 || exit 0
exec >>"$state/launcher.log" 2>&1
printf '\n%s Starting browser supervisor\n' "$(date -Is)"
if [ ! -s "$HOME/.config/tigervnc/passwd" ]; then
    if [ ! -s "$state/vnc-password" ]; then
        openssl rand -base64 6 > "$state/vnc-password"
    fi
    tigervncpasswd -f < "$state/vnc-password" > "$HOME/.config/tigervnc/passwd.new"
    mv "$HOME/.config/tigervnc/passwd.new" "$HOME/.config/tigervnc/passwd"
fi
exec supervisord -c /etc/s23-host/supervisord.conf
