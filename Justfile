set positional-arguments

default:
    @just --list

# Build the current laptop's configuration.
build host="":
    @bash scripts/nixos.sh build "$1"

# Activate the current laptop's configuration.
switch host="":
    @bash scripts/nixos.sh switch "$1"

# Update Nixpkgs and apply the current laptop's configuration.
update host="":
    nix flake update nixpkgs --flake path:.
    @just switch "$1"

# Stage the current laptop's configuration for the next boot.
boot host="":
    @bash scripts/nixos.sh boot "$1"

# Apply the current laptop's user packages.
home host="":
    @bash scripts/home.sh "$1"
