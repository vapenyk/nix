# Noctalia on NixOS

[Українська інструкція](README.uk.md)

My NixOS configuration for two Intel laptops. Both use Umbriel, Noctalia, Kitty, zsh, and Luciole. They share PipeWire, Flatpak, Distrobox on rootless Podman, Handy dictation, and Ollama with Vulkan.

| Profile | Laptop | Extras |
| --- | --- | --- |
| [`lavender-mist`](hosts/lavender-mist/default.nix) | Intel Core i5-1035G4 | Lower build parallelism |
| [`lavender`](hosts/lavender/default.nix) | ASUS Vivobook S 15 S5506MA, Core Ultra 5 125H | Steam, Gamescope, MangoHud, and QEMU |

## Memory tuning for local AI

To reduce desktop stutter while running local AI models, both laptops use zram with `lzo-rle` compression, sized to half of RAM and capped at 8 GiB. With `vm.swappiness = 1`, Linux favors reclaiming file cache over swapping out application memory.

[Shared NixOS settings](modules/base.nix) · [Omarchy's tuning and measurements](https://github.com/omacom/omarchy/pull/20033)

## Install

Back up your files before partitioning. Use the graphical NixOS installer in UEFI mode with Secure Boot off. Choose **No desktop**, create your user, and boot into the installed system. Before running bootstrap, check that the EFI partition is mounted at `/boot` with `findmnt /boot` and connect to the internet. For Wi-Fi on a NetworkManager setup, use `nmtui`.

Clone the repo as your regular user:

```sh
nix-shell -p git --run 'git clone https://github.com/vapenyk/nix.git ~/nix'
cd ~/nix
```

Run `bash scripts/bootstrap.sh lavender` on the Vivobook or `bash scripts/bootstrap.sh lavender-mist` on the i5. The script saves the laptop's hardware configuration and user details under `hosts/<profile>/` and calls `sudo` to prepare the system for the next boot. If it asks for `system.stateVersion`, use the value in `/etc/nixos/configuration.nix`. If the build fails, retry the same bootstrap command. Once it reports success, run `sudo reboot`.

If the installer system has custom encryption, mounts, account groups, or boot settings, carry those over before rebuilding. For another laptop model, adapt the host profile to its hardware first.

### First login

Open Kitty in Umbriel or use a text console. Run these as your regular user:

```sh
cd ~/nix
./dotfiles/dots apply
just home
```

Log out and back in to pick up the desktop settings. **Super+/** opens the keybinding guide. If Home Manager reports duplicate packages, use `nix profile list` to identify the entries it names before removing them and retrying.

Home Manager installs Handy, and Umbriel starts it at login. Open Handy from the launcher to download a speech recognition model. Tap **Right Alt** to start or stop dictation.

To install the development tools listed in the global mise config, run `mise install` from `~/nix` after applying the dotfiles.

## Daily commands

Run these from `~/nix`. Host-specific commands use the current hostname unless you pass a profile explicitly.

| Command | Action |
| --- | --- |
| `just` | List commands. |
| `just build` | Build without activating. |
| `just switch` | Apply system changes now. |
| `just boot` | Apply system changes on the next boot. |
| `just home` | Apply user packages and Flatpak apps without `sudo`. |
| `just update` | Update Nixpkgs, Home Manager, and nix-flatpak in `flake.lock` and upgrade global mise tools. |
| `just check` | Test dotfiles and evaluate local NixOS and Home Manager profiles. |

Rebuild and Home Manager commands use the revisions in `flake.lock`. After updating dependencies, run `just check` and `just build`, then `just switch` or `just boot`, and `just home`. The check skips profiles whose local files are missing. Keep the same lock file on both laptops to use the same revisions. A weekly user timer updates the managed Flatpak apps.

If the new desktop fails, hold **Space** at boot to open systemd-boot and select the previous generation. **Ctrl+Alt+F3** opens a text console if the system is running.

## Where to edit

| Path | What it controls |
| --- | --- |
| [`hosts/`](hosts/) | Laptop-specific settings and module imports. |
| [`modules/`](modules/) | Shared system tools in `base.nix`, desktop apps in `desktop-apps.nix`, desktop services in `desktop.nix`, and feature modules. |
| [`home/default.nix`](home/default.nix) | User packages, including Starship and Chromium, and the Flatpak app list. |
| [`dotfiles/link/.config/mise/config.toml`](dotfiles/link/.config/mise/config.toml) | Global development tools managed by mise. |
| [`dotfiles/`](dotfiles/) | App settings. `link/` stays linked to the repo. `copy/` seeds local files that apps and users can edit. |

Bootstrap creates `local.nix` and `hardware-configuration.nix` for each laptop. Git ignores both, and Nix copies them into the readable `/nix/store` during builds. Keep secrets outside the repository. Preview dotfile changes with `./dotfiles/dots check` and apply them with `./dotfiles/dots apply`. Per-laptop display settings live in `~/.config/umbriel/outputs.toml`.

See [maintenance notes](docs/notes.md) for display setup, desktop input updates, Cachix, and optional tools.
