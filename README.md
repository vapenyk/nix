# Noctalia on NixOS

[Українська інструкція](README.uk.md)

| Flake profile | Laptop |
| --- | --- |
| `ice-lake` | Intel Core i5-1035G4 |
| `lavender` | ASUS Vivobook S 15 S5506MA, Intel Core Ultra 5 125H |

Both profiles use the standard Intel kernel drivers and Mesa, with Intel VA-API and CPU microcode. They share Umbriel, the Noctalia shell and greeter, Luciole, the Umbriel screen-sharing portal with GTK fallback, PipeWire and WirePlumber, Flatpak, and Distrobox on rootless Podman. The shared [Umbriel configuration](config/umbriel.toml) lives at `/etc/xdg/umbriel/config.toml`. It enables touchpad tapping and uses the upstream keybindings with Super+E for Luciole. Luciole is the default folder handler and provides Open and Save dialogs for portal-aware apps, with GTK as fallback. The flake needs internet access to fetch the upstream revisions and can be copied to another laptop without the source clones.

## Install on the i5 first

1. Install a minimal NixOS system in **UEFI mode**, with the EFI partition mounted at **`/boot`** and **systemd-boot**. Use a working user account with a password and enable NetworkManager during installation. Install to the intended disk and keep a backup of any existing OS and files. For this unsigned boot setup, disable Secure Boot. After booting into NixOS, confirm internet access and check the EFI mount with `findmnt /boot`.
2. Copy this whole folder to `~/nix` on the laptop. In the commands below use `host=ice-lake`. For the Vivobook, use `host=lavender`. Run on the **target NixOS laptop** so each profile gets its own hardware file.

   ```sh
   cd ~/nix
   host=ice-lake
   cp /etc/nixos/hardware-configuration.nix "hosts/$host/"
   cp hosts/local.example.nix "hosts/$host/local.nix"
   grep -n 'stateVersion\|users.users' /etc/nixos/configuration.nix
   nano "hosts/$host/local.nix"
   ```

   Replace `YOUR_USERNAME` and set `system.stateVersion` to the exact value from the installed configuration. Carry over any custom UID, encryption, filesystems, keyboard layout, or boot options from your installer config if applicable. The generated hardware file normally handles mounts. For any setup with the ESP mounted elsewhere, adapt the boot options before proceeding.

3. Build first. If it succeeds, stage the new generation for the next boot. The explicit `path:` includes the machine files even when the folder is tracked by Git.

   ```sh
   sudo nixos-rebuild build --flake "path:$PWD#$host"
   sudo nixos-rebuild boot --flake "path:$PWD#$host"
   sudo reboot
   ```

   If the base installation does not enable flakes, run each rebuild as `sudo nixos-rebuild --extra-experimental-features 'nix-command flakes' …`. If the greeter or desktop fails, select the previous generation in systemd-boot (hold **Space** at boot to show the menu). **Ctrl+Alt+F3** opens a text console for diagnosis.

## First login

Select **Umbriel** in Noctalia Greeter. **Super+Enter** opens Kitty with the default Umbriel bindings. Check the stack from the desktop terminal:

```sh
systemctl --user status noctalia pipewire wireplumber
wpctl status
podman info
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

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
