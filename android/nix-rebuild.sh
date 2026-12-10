#!/bin/sh
# Update the agent-tools profile, keep only the current and previous versions,
# and collect the rest of the store.

set -eu
flake="$HOME/.config/android-host/nix"
profile="$HOME/.local/state/nix/profiles/agent-tools"
supervisor="supervisorctl -c /etc/android-host/supervisord.conf"

nix flake update --flake "$flake"
nix profile upgrade --max-jobs 1 --cores 2 --profile "$profile" android-agent
nix-env --profile "$profile" --delete-generations +2
nix store gc

$supervisor restart t3
echo "Chromium picks up the new version on its next restart: $supervisor restart browser"
