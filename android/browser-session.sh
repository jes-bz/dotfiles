#!/bin/sh
set -eu
export XDG_RUNTIME_DIR="$HOME/.local/state/android-host/runtime"
install -d -m 700 "$XDG_RUNTIME_DIR"

# Render through Turnip on the phone's Adreno GPU. The VNC X server lacks DRI3,
# so Mesa copies finished frames to the display in software.
profile="$HOME/.local/state/nix/profiles/agent-tools"
export VK_ICD_FILENAMES="$profile/share/vulkan/icd.d/freedreno_icd.aarch64.json"
export MESA_VK_WSI_DEBUG=sw

exec dbus-run-session -- sh -c '
    openbox &
    exec "$0" --no-sandbox --disable-dev-shm-usage --ozone-platform=x11 \
        --use-angle=vulkan --enable-features=Vulkan,VulkanFromANGLE,DefaultANGLEVulkan --ignore-gpu-blocklist \
        --start-maximized --no-first-run --no-default-browser-check \
        --user-data-dir="$HOME/.local/share/android-chromium"
' "$profile/bin/chromium"
