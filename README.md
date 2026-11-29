# Noctalia on NixOS

[Українська інструкція](README.uk.md)

| Flake profile | Laptop |
| --- | --- |
| `lavender-mist` | Intel Core i5-1035G4 |
| `lavender` | ASUS Vivobook S 15 S5506MA, Intel Core Ultra 5 125H |

## Install on a fresh NixOS system

1. Boot the [graphical NixOS installer](https://nixos.org/download/) in **UEFI mode**. Choose **No desktop**, create your user, then reboot and sign in at the text console.
2. Run the command below on the Vivobook. For the i5, replace the last argument with `lavender-mist`.

   ```sh
   nix-shell -p git --run 'git clone https://github.com/vapenyk/nix.git ~/nix && bash ~/nix/scripts/bootstrap.sh lavender'
   ```

   The script copies this laptop’s hardware configuration, records your installer account in `hosts/<host>/local.nix`, and stages the new system. If it cannot read the installed `system.stateVersion`, it asks for the exact value. If the build fails after cloning, retry with `bash ~/nix/scripts/bootstrap.sh lavender`. Existing local files are kept.
3. When the script reports success, run `sudo reboot`.

## First login

Open Kitty from the application launcher after signing into **Umbriel**, or use a text console. Run these commands as your regular user:

```sh
cd ~/nix
./dotfiles/dots apply
just home
```

If Home Manager reports a conflict, check `nix profile list` and remove the explicitly listed duplicate packages before retrying. The two laptops can use different logins and share the list in [home.nix](home.nix). The desktop runs `xdg-user-dirs-update` at session startup.

The `link` group symlinks Umbriel’s config into `~/.config`. The `copy` group seeds settings for Umbriel displays, mpv, imv, and WirePlumber. To preview changes, run `./dotfiles/dots check`. Log out and back in to pick up the new session settings. The keyboard shortcut guide is hidden at login.

The system includes `rbw`. NixOS enables Flatpak support, and Home Manager uses `nix-flatpak` to manage the per-user apps listed in `home.nix`.

Chromium takes its flags from `commandLineArgs` in `modules/base.nix`. If you customized `~/.config/chromium-flags.conf`, move your custom flags there and merge any additional features into the existing `--enable-features` list.

Adjust each laptop’s display settings in `~/.config/umbriel/outputs.toml`. To edit them from Noctalia, set `home.umbrielDisplays = true;` in `hosts/<host>/default.nix`, run `just home`, then add the Umbriel Displays bar widget or open the panel with `noctalia msg panel-toggle prponkshe/umbriel-displays:panel`.

### Daily commands

Run these from `~/nix`. Commands select the profile by hostname.

| Command | Action |
| --- | --- |
| `just` | List available commands. |
| `just build` | Build the system configuration for a check. |
| `just switch` | Apply the system configuration. |
| `just update` | Update the Nixpkgs revision in `flake.lock`. |
| `just boot` | Stage the system for the next boot. |
| `just home` | Apply user packages without `sudo`. |

Check the desktop stack from your terminal:

```sh
systemctl --user status noctalia pipewire wireplumber
wpctl status
podman info
```

## Disk, network, and recovery

- Back up existing files and confirm the target disk before changing partitions. This configuration uses **systemd-boot** with the EFI partition mounted at `/boot` and Secure Boot disabled. After the first login, check the mount with `findmnt /boot`. If the EFI partition is mounted elsewhere, adapt the boot settings before rebuilding.
- Make sure the installed system has internet access before cloning and building. If you use Wi-Fi with NetworkManager, run `nmtui` from the text console.
- Carry over any custom account groups, encryption, mounts, keyboard layout, or boot settings from the installer configuration as needed.
- If the greeter or desktop fails, hold **Space** during boot and select the previous generation in systemd-boot. **Ctrl+Alt+F3** opens a text console.

## What both profiles install

Both profiles use the standard Intel kernel drivers and Mesa, with Intel VA-API and CPU microcode. They share Umbriel, the Noctalia shell and greeter, Luciole, the Umbriel screen-sharing portal with GTK fallback, PipeWire and WirePlumber, Flatpak, and Distrobox on rootless Podman. The [Umbriel configuration](dotfiles/link/.config/umbriel/config.toml) is linked into `~/.config/umbriel/config.toml` by `dots`. It enables touchpad tapping and uses the upstream keybindings with Super+E for Luciole. Luciole is the default folder handler and provides Open and Save dialogs for portal-aware apps, with GTK as fallback. The flake needs internet access to fetch the upstream revisions and can be copied to another laptop without the source clones.

## Vivobook graphics and Ollama

The `lavender` profile selects the `xe` driver for the Intel GPU with PCI ID `7d55`. It also runs `ollama-vulkan` at startup on `127.0.0.1:11434`, with integrated GPU support enabled and a default context length of 32560 tokens. Download models separately with `ollama pull <model>`. The [Vivobook profile](hosts/lavender/default.nix) imports the [Ollama module](modules/ai.nix).

## Games and virtual machines

The `lavender` profile imports [gaming](modules/gaming.nix) for Steam, Gamescope, and MangoHud and [virtualization](modules/virtualization.nix) for vm-curator and QEMU. Choose User/SLIRP or Passt in the VM wizard. The Windows 11 profile enables UEFI and uses swtpm for TPM 2.0. Use virt-viewer for the SPICE-app display mode.

## Browsers and command-line tools

Firefox, ripgrep (`rg`), and `jq` are installed system-wide on both laptops.

`just home` adds Flathub for your user and installs Zen, Vesktop, Bazaar, Gear Lever, Telegram Desktop, and Warehouse.

For Helium, download the x86_64 AppImage from the [official Helium Linux releases](https://github.com/imputnet/helium-linux/releases). Make it executable with `chmod +x ./helium-*-x86_64.AppImage` and open it in Luciole. Both profiles enable AppImage execution. Replacing the downloaded file with a new release updates Helium.

`wl-copy` and `wl-paste` come from `wl-clipboard`, already in `environment.systemPackages` in [modules/base.nix](modules/base.nix). Add shared packages to [modules/base.nix](modules/base.nix), per-laptop packages to `nixos.environment.systemPackages` in that laptop’s `default.nix`, or user packages to [home.nix](home.nix). Apply with `just switch` or `just home` as appropriate.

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

Noctalia, Umbriel, and Luciole track their upstream `cachix` branches. The exact revisions are pinned in `flake.lock`. To update just those three inputs, run `nix flake update noctalia umbriel luciole`, then build before staging a new boot generation. Greeter comes from the pinned Nixpkgs. Keep the lock file when copying the stack between laptops.

Run `just update && just switch` to update Nixpkgs from `nixos-26.11` and apply the new system generation immediately. Use `just update && just boot` to stage it for the next reboot. Run `just home` to update Home Manager packages from the same revision. To use that revision on the other laptop, commit and push `flake.lock`, then pull it there and run `just switch`.

### Changing the Cachix URL or signing key

Routine builds use the cache URL and public key from the installed system. If Noctalia changes its Cachix URL or signing key, update the corresponding values in [modules/nix-settings.nix](modules/nix-settings.nix). Then run this once on each laptop:

```sh
NIX_BOOTSTRAP_CACHE=1 just switch
```

This passes the updated cache settings to the privileged rebuild. After the switch, the Nix daemon uses the updated system settings and you can return to plain `just switch`.
