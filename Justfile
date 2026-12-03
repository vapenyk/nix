set positional-arguments

default:
    @just --list

# Build the current laptop's configuration.
build host="":
    @bash scripts/nixos.sh build "$1"

# Activate the current laptop's configuration.
switch host="":
    @bash scripts/nixos.sh switch "$1"

# Update the locked Nix inputs and global mise tools.
update:
    nix flake update nixpkgs home-manager nix-flatpak --flake path:.
    mise upgrade --global

# Stage the current laptop's configuration for the next boot.
boot host="":
    @bash scripts/nixos.sh boot "$1"

# Apply the current laptop's user packages.
home host="":
    @bash scripts/home.sh "$1"

# Test dotfiles and evaluate local NixOS and Home Manager profiles.
check: check-dots
    #!/usr/bin/env bash
    set -eu
    status=0
    for profile in hosts/*/default.nix; do
        dir=${profile%/default.nix}
        host=${dir##*/}
        if [[ ! -f $dir/hardware-configuration.nix ]]; then
            printf '%s NixOS: skipped (missing %s/hardware-configuration.nix)\n' "$host" "$dir"
        elif [[ ! -f $dir/local.nix ]]; then
            printf '%s NixOS: skipped (missing %s/local.nix)\n' "$host" "$dir"
        elif nix eval --no-update-lock-file --raw "path:.#nixosConfigurations.$host.config.system.build.toplevel.drvPath" >/dev/null; then
            printf '%s NixOS: OK\n' "$host"
        else
            printf '%s NixOS: FAILED\n' "$host" >&2
            status=1
        fi

        if [[ ! -f $dir/local.nix ]]; then
            printf '%s Home Manager: skipped (missing %s/local.nix)\n' "$host" "$dir"
        elif nix eval --no-update-lock-file --raw "path:.#homeConfigurations.$host.activationPackage.drvPath" >/dev/null; then
            printf '%s Home Manager: OK\n' "$host"
        else
            printf '%s Home Manager: FAILED\n' "$host" >&2
            status=1
        fi
    done
    exit "$status"

# Check dotfile handling in a temporary home directory.
check-dots:
    python3 -B -m unittest discover -s tests
