# Maintenance notes

[English README](../README.md) · [Українська інструкція](../README.uk.md)

## Display settings

Edit `~/.config/umbriel/outputs.toml` for this laptop. Open Umbriel Displays with **Super+Shift+M** or add its widget to the Noctalia bar.

The plugin is enabled on both laptops. To change the enabled plugins, edit the list in [home/noctalia-plugins.nix](../home/noctalia-plugins.nix), run `just home`, and reload Noctalia with `noctalia msg config-reload`. Noctalia fetches the official and community sources from Git. After switching a plugin source, restart Noctalia with `systemctl --user restart noctalia.service` if the panel is still unavailable.

## Chromium flags

Chromium is installed by Home Manager. Edit `commandLineArgs` in [home/default.nix](../home/default.nix) and run `just home` to apply changes. If you migrate flags from `~/.config/chromium-flags.conf`, merge any additional features into the existing `--enable-features` list.

## Ollama and graphics

Both profiles import the [AI module](../modules/ai.nix), which starts `ollama-vulkan` on `127.0.0.1:11434` once the primary Intel GPU is ready. The default context length is 32560 tokens. Download models separately with `ollama pull <model>`. The [Vivobook profile](../hosts/lavender/default.nix) selects the `xe` driver for the Intel GPU with PCI ID `7d55`.

## Games and virtual machines

The `lavender` profile imports [gaming](../modules/gaming.nix) for Steam, Gamescope, and MangoHud and [virtualization](../modules/virtualization.nix) for vm-curator and QEMU. Choose User/SLIRP or Passt in the VM wizard. The Windows 11 profile enables UEFI and uses swtpm for TPM 2.0. Use virt-viewer for the SPICE-app display mode.

## Helium AppImage

For Helium, download the x86_64 AppImage from the [official Helium Linux releases](https://github.com/imputnet/helium-linux/releases). Make it executable with `chmod +x ./helium-*-x86_64.AppImage` and open it in Luciole. Both profiles enable AppImage execution. Replacing the downloaded file with a new release updates Helium.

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

## Desktop diagnostics

Both profiles use the Umbriel portal for screen sharing and Luciole for file dialogs, with GTK as a fallback. The session runs `xdg-user-dirs-update` at startup. See [desktop.nix](../modules/desktop.nix).

Check the desktop stack from your terminal:

```sh
systemctl --user status noctalia pipewire wireplumber
wpctl status
podman info
```

## Updating desktop inputs

Noctalia, Umbriel, and Luciole track their upstream `cachix` branches. The exact revisions are pinned in `flake.lock`. To update just those three inputs, run `nix flake update noctalia umbriel luciole --flake path:.`, then run `just check` and `just build` before staging a new boot generation. Greeter comes from the pinned Nixpkgs. Keep the lock file when copying the stack between laptops.

## Changing the Cachix URL or signing key

Routine builds use the cache URL and public key from the installed system. If Noctalia changes its Cachix URL or signing key, update the corresponding values in [modules/nix-settings.nix](../modules/nix-settings.nix). Then run this once on each laptop:

```sh
NIX_BOOTSTRAP_CACHE=1 just switch
```

This passes the updated cache settings to the privileged rebuild. After the switch, the Nix daemon uses the updated system settings and you can return to plain `just switch`.
