#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
host=${1:-}
state_version=${2:-}

if [[ ! $host =~ ^[a-z0-9-]+$ || ! -f $repo/hosts/$host/default.nix || $# -gt 2 ]]; then
  printf 'Usage: bash scripts/bootstrap.sh {lavender-mist|lavender} [stateVersion]\n' >&2
  exit 2
fi
if (( EUID == 0 )); then
  printf 'Run this script as the user created in the installer. It calls sudo for the system build.\n' >&2
  exit 1
fi

host_dir=$repo/hosts/$host
if [[ ! -f $host_dir/hardware-configuration.nix ]]; then
  if [[ ! -r /etc/nixos/hardware-configuration.nix ]]; then
    printf 'Missing /etc/nixos/hardware-configuration.nix. Prepare the hardware configuration on this laptop first.\n' >&2
    exit 1
  fi
  cp --update=none -- /etc/nixos/hardware-configuration.nix "$host_dir/"
fi

if [[ ! -f $host_dir/local.nix ]]; then
  if [[ -z $state_version && -r /etc/nixos/configuration.nix ]]; then
    state_version=$(sed -nE 's/^[[:space:]]*system\.stateVersion[[:space:]]*=[[:space:]]*"([0-9]{2}\.[0-9]{2})"[[:space:]]*;.*/\1/p' /etc/nixos/configuration.nix)
  fi
  if [[ ! $state_version =~ ^[0-9]{2}\.[0-9]{2}$ ]]; then
    printf 'Enter the exact system.stateVersion from the installed NixOS (for example 26.05): ' >&2
    read -r state_version
  fi
  if [[ ! $state_version =~ ^[0-9]{2}\.[0-9]{2}$ ]]; then
    printf 'Invalid stateVersion. Pass it as the second argument.\n' >&2
    exit 2
  fi

  username=$(id -un)
  uid=$(id -u)
  IFS=: read -r _ _ _ _ _ home_directory _ < <(getent passwd "$uid")
  if [[ $home_directory != /* || $home_directory == *[[:cntrl:]]* ]]; then
    printf 'Invalid home directory for %s. See hosts/local.example.nix.\n' "$username" >&2
    exit 1
  fi
  nix_string() {
    local value=$1
    value=${value//\\/\\\\}
    value=${value//\"/\\\"}
    value=${value//\${/\\\${}
    printf '"%s"' "$value"
  }
  (
    set -o noclobber
    printf '{\n  username = %s;\n  homeDirectory = %s;\n  uid = %s;\n  stateVersion = "%s";\n}\n' \
      "$(nix_string "$username")" "$(nix_string "$home_directory")" "$uid" "$state_version" \
      > "$host_dir/local.nix"
  )
fi

NIX_BOOTSTRAP_ACCEPT_FLAKE_CONFIG=1 bash "$repo/scripts/nixos.sh" boot "$host"
printf 'The %s generation is ready. Run sudo reboot to start it.\n' "$host"
