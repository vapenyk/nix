# Noctalia on NixOS

[Українська інструкція](README.uk.md)

| Flake profile | Laptop |
| --- | --- |
| `ice-lake` | Intel Core i5-1035G4 |
| `lavender` | ASUS Vivobook S 15 S5506MA, Intel Core Ultra 5 125H |

## Quick start on the i5

1. Download the [NixOS Graphical ISO for 64-bit Intel/AMD](https://nixos.org/download/). Boot the USB in **UEFI mode** and choose **No desktop** in the installer. Create a user with a password, then reboot into NixOS and sign in at the text console. See the disk and network notes below before installing.
2. On the target laptop, clone this repository and prepare its profile. Use `ice-lake` for the i5 or `lavender` for the Vivobook.

   ```sh
   nix-shell -p git --run 'git clone https://github.com/vapenyk/nix.git ~/nix'
   cd ~/nix
   host=ice-lake
   cp --update=none /etc/nixos/hardware-configuration.nix "hosts/$host/"
   cp --update=none hosts/local.example.nix "hosts/$host/local.nix"
   grep -n 'stateVersion\|users.users' /etc/nixos/configuration.nix
   nano "hosts/$host/local.nix"
   ```

   Replace `YOUR_USERNAME` with your login name and copy the exact `system.stateVersion` value from `/etc/nixos/configuration.nix`. Each laptop needs its own hardware file.

3. Build the configuration and stage it for the next boot. The second command runs only if the build succeeds.

   ```sh
   sudo env NIX_CONFIG='experimental-features = nix-command flakes' nixos-rebuild build --flake "path:$PWD#$host" &&
   sudo env NIX_CONFIG='experimental-features = nix-command flakes' nixos-rebuild boot --flake "path:$PWD#$host"
   ```

4. Reboot only after the previous step finishes successfully.

   ```sh
   sudo reboot
   ```

   `nix-shell` makes Git available for the clone on a fresh install. The `path:` prefix lets Nix read the two machine-specific files even though Git ignores them.

## First login

Select **Umbriel** in Noctalia Greeter. **Super+Enter** opens Kitty with the default Umbriel bindings. Check the stack from the desktop terminal:

```sh
systemctl --user status noctalia pipewire wireplumber
wpctl status
podman info
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

## Disk, network, and recovery

- Back up existing files and confirm the target disk before changing partitions. This configuration uses **systemd-boot** with the EFI partition mounted at `/boot` and Secure Boot disabled. After the first login, check the mount with `findmnt /boot`. If the EFI partition is mounted elsewhere, adapt the boot settings before rebuilding.
- Make sure the installed system has internet access before cloning and building. If you use Wi-Fi with NetworkManager, run `nmtui` from the text console.
- Carry over any custom UID, encryption, mounts, keyboard layout, or boot settings from the installer configuration as needed.
- If the greeter or desktop fails, hold **Space** during boot and select the previous generation in systemd-boot. **Ctrl+Alt+F3** opens a text console.

## What both profiles install

Both profiles use the standard Intel kernel drivers and Mesa, with Intel VA-API and CPU microcode. They share Umbriel, the Noctalia shell and greeter, Luciole, the Umbriel screen-sharing portal with GTK fallback, PipeWire and WirePlumber, Flatpak, and Distrobox on rootless Podman. The shared [Umbriel configuration](config/umbriel.toml) lives at `/etc/xdg/umbriel/config.toml`. It enables touchpad tapping and uses the upstream keybindings with Super+E for Luciole. Luciole is the default folder handler and provides Open and Save dialogs for portal-aware apps, with GTK as fallback. The flake needs internet access to fetch the upstream revisions and can be copied to another laptop without the source clones.

## Browsers and command-line tools

Firefox, ripgrep (`rg`), and `jq` are installed system-wide on both laptops.

Install Zen from Flathub after adding the remote above:

```sh
flatpak install --user flathub app.zen_browser.zen
```

For Helium, download the x86_64 AppImage from the [official Helium Linux releases](https://github.com/imputnet/helium-linux/releases). Make it executable with `chmod +x ./helium-*-x86_64.AppImage` and open it in Luciole. Both profiles enable AppImage execution. Replacing the downloaded file with a new release updates Helium.

`wl-copy` and `wl-paste` come from `wl-clipboard`, already in `environment.systemPackages` in [modules/base.nix](modules/base.nix). Add other Nixpkgs tools to that list for both laptops, or use `environment.systemPackages = [ pkgs.<package> ];` in a host's `local.nix` for that laptop alone. Apply changes with `sudo nixos-rebuild switch --flake "path:$PWD#$host"` from the project directory with `host` set as above.

## Homebrew in Distrobox

Run Linuxbrew inside Ubuntu so it can use its standard Linux prefix and the Ubuntu runtime. Run the following as your regular user after login. The setup is per laptop and the container keeps its installed tools between sessions.

```sh
distrobox create --name brewbox --image docker.io/library/ubuntu:24.04
distrobox enter brewbox
sudo apt-get update
sudo apt-get install -y build-essential procps curl file git ca-certificates
curl -fsSLo /tmp/homebrew-install.sh https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
bash /tmp/homebrew-install.sh
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
brew --version
exit
```

From the host you can use it with:

```sh
distrobox enter brewbox -- /home/linuxbrew/.linuxbrew/bin/brew list
```

See [Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux) for details. Use `distrobox enter brewbox` and evaluate `brew shellenv` again when you want to run installed tools interactively.

## Updating

The upstream revisions are pinned in `flake.nix`. Change those pins deliberately, regenerate `flake.lock`, build, and then stage a new boot generation. Keep the lock file when copying the stack between laptops.
