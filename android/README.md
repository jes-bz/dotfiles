# Android agent host

This branch targets stock ARM64 Android with Termux and Debian 13 under PRoot. Supervisor runs TigerVNC, Openbox, and Chromium as `jesbz` in Debian. The Android app keeps its assigned UID.

## Bootstrap

1. Install Termux and Termux:Boot from the same source. Open Termux:Boot once. Set up the phone's mesh access in Android.
2. Get this checkout onto the phone and run `bash android/bootstrap.sh` from Termux. The script installs the Debian browser stack, copies the locked Nix config, and starts the same script Termux:Boot will run.
3. Add your SSH public key to Termux's `~/.ssh/authorized_keys` and verify login on port 8022. Once key login works, disable password and keyboard-interactive authentication in Termux's sshd configuration.
4. Reboot and check SSH and VNC remotely. If the phone has a PIN, pattern, or password, unlock it once after reboot before testing.

## Blackout

Android runs background apps on the slower cores. Keeping Termux in the foreground lets the host use the faster ones. Run `blackout` in Termux for a black, cursorless full-screen terminal; any key exits. Pair it with Developer options > Stay awake, minimum brightness, and app pinning. Bootstrap installs `blackout` into Termux's `bin` and, if none exists, a `termux.properties` that hides the extra-keys row.

## Agent tools

Enter Debian from Termux:

```sh
proot-distro login debian --isolated --user jesbz
```

For a new single-user Nix installation, run these commands as `jesbz`:

```sh
mkdir -p ~/.config/nix
printf '%s\n' 'sandbox = false' 'experimental-features = nix-command flakes' > ~/.config/nix/nix.conf
installer=$(mktemp)
curl -fsSL https://nixos.org/nix/install -o "$installer"
sh "$installer" --no-daemon --no-channel-add
rm "$installer"
. ~/.nix-profile/etc/profile.d/nix.sh
profile="$HOME/.local/state/nix/profiles/agent-tools"
mkdir -p "$(dirname "$profile")"
nix profile add --max-jobs 1 --cores 2 --profile "$profile" "path:$HOME/.config/android-host/nix#android-agent"
export PATH="$profile/bin:$PATH"
```

If you already use Nix in this Debian container, merge the two settings into your config before installing the profile. The profile uses the repo's lockfile for the terminal tools, Antigravity CLI (`agy`), Claude Code, Codex, Chromium, and Mesa. The browser service starts once this profile exists. The flake pins the T3 CLI release and archive hash separately. Sign in to providers separately on each phone.

Add the profile's `bin` directory to your shell startup file to keep it on `PATH` in new sessions.

Run `nix-rebuild` as `jesbz` to update the profile. It updates the flake lock, upgrades the profile, keeps only the current and previous profile versions, collects the store, and restarts T3. Restart the browser separately to load a new Chromium.

## T3 Code

After installing the Nix profile, enable T3 in the `jesbz` shell:

```sh
mkdir -p ~/.config/android-host/supervisor.d
install -m 600 /etc/android-host/t3.conf ~/.config/android-host/supervisor.d/t3.conf
```

For direct Meshnet access, edit the copied file and replace `--host 127.0.0.1` with `--host PHONE_MESH_IP`, using the phone's actual Meshnet IPv4 address. Then load the service:

```sh
supervisorctl -c /etc/android-host/supervisord.conf reread
supervisorctl -c /etc/android-host/supervisord.conf update t3
```

With the Meshnet bind, also install the watchdog. NordVPN rebuilds its tunnel when it reconnects or changes servers, and T3's listener does not recover on its own. The watchdog restarts T3 after 90 seconds without a response:

```sh
sed 's/PHONE_MESH_IP/<mesh ip>/' /etc/android-host/t3-mesh-watchdog.conf > ~/.config/android-host/supervisor.d/t3-mesh-watchdog.conf
supervisorctl -c /etc/android-host/supervisord.conf reread
supervisorctl -c /etc/android-host/supervisord.conf update t3-mesh-watchdog
```

Supervisor starts T3 on port 3000 at boot. Use `t3 pair` in the Debian shell to get a one-time pairing URL. With the Meshnet bind, use the URL directly from a permitted Meshnet peer. With the loopback bind, first run `ssh -NT -L 3000:127.0.0.1:3000 -p 8022 jesbz@PHONE_HOST` on your workstation.

## Browser

Open an SSH tunnel from your workstation:

```sh
ssh -NT -L 5901:127.0.0.1:5901 -p 8022 jesbz@PHONE_HOST
```

Connect a VNC client to `127.0.0.1:5901`. View the generated VNC password directly inside the `jesbz` shell with `cat ~/.local/state/android-host/vnc-password`. The bootstrap configures Chromium to install Muse from Meta and Claude from the Chrome Web Store. You can disable either extension and sign in separately. The profile is stored at `~/.local/share/android-chromium`. Chromium runs with its sandbox disabled under PRoot.

Chromium renders on the phone's Adreno GPU through Mesa's Turnip driver, which reaches the GPU through Android's KGSL device. The VNC X server lacks DRI3, so `MESA_VK_WSI_DEBUG=sw` copies finished frames to the display in software. The Termux:Boot script binds an empty file over `/proc/bus/pci/devices`, because Chromium's PCI probe otherwise exits the GPU process. Check `chrome://gpu` for `ANGLE (Qualcomm, Vulkan ... Turnip Adreno ...)`.

Check or restart the browser from that same shell:

```sh
supervisorctl -c /etc/android-host/supervisord.conf status
supervisorctl -c /etc/android-host/supervisord.conf restart browser
```
