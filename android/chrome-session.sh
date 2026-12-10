#!/bin/sh
set -eu
export XDG_RUNTIME_DIR="$HOME/.local/state/android-host/runtime"
install -d -m 700 "$XDG_RUNTIME_DIR"
exec dbus-run-session -- sh -c '
    openbox &
    exec google-chrome-stable --no-sandbox --disable-dev-shm-usage --disable-gpu --ozone-platform=x11 --start-maximized --no-first-run --no-default-browser-check --user-data-dir="$HOME/.local/share/android-chrome"
'
