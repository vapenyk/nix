#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
host=${1:-$(hostname -s)}

if (( EUID == 0 )); then
  printf 'Run Home Manager as your regular user.\n' >&2
  exit 1
fi
if [[ ! $host =~ ^[a-z0-9-]+$ || ! -f $repo/hosts/$host/local.nix ]]; then
  printf 'No local user settings for host %s. Check hosts/%s/local.nix.\n' "$host" "$host" >&2
  exit 1
fi

profile="path:$repo#homeConfigurations.$host"
username=$(nix eval --no-update-lock-file --raw "$profile.config.home.username")
if [[ $(id -un) != "$username" ]]; then
  printf 'Home Manager for %s belongs to %s. Run this command as that user.\n' "$host" "$username" >&2
  exit 1
fi
activation=$(nix build --no-update-lock-file --no-link --print-out-paths "$profile.activationPackage")
exec "$activation/activate"
