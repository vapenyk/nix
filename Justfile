set positional-arguments

default:
    @just --list

# Build the current laptop's configuration.
build host="":
    @bash scripts/nixos.sh build "$1"

# Activate the current laptop's configuration.
switch host="":
    @bash scripts/nixos.sh switch "$1"

# Update the locked Nixpkgs, Home Manager, and nix-flatpak revisions.
update:
    nix flake update nixpkgs home-manager nix-flatpak --flake path:.

# Stage the current laptop's configuration for the next boot.
boot host="":
    @bash scripts/nixos.sh boot "$1"

# Apply the current laptop's user packages.
home host="":
    @bash scripts/home.sh "$1"

# Check dotfile handling in a temporary home directory.
check-dots:
    python3 -B -m unittest discover -s tests
