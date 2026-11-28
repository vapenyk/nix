#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
action=${1:-}
host=${2:-$(hostname -s)}

case "$action" in
  build|switch|boot) ;;
  *) printf 'Usage: bash scripts/nixos.sh {build|switch|boot} [host]\n' >&2; exit 2 ;;
esac

if [[ ! $host =~ ^[a-z0-9-]+$ || ! -f $repo/hosts/$host/default.nix ]]; then
  printf 'Unknown host: %s. Use lavender-mist or lavender.\n' "$host" >&2
  exit 2
fi

if [[ ! -f $repo/hosts/$host/local.nix || ! -f $repo/hosts/$host/hardware-configuration.nix ]]; then
  printf 'Host %s is missing local.nix or hardware-configuration.nix. Run bash scripts/bootstrap.sh %s on that laptop.\n' "$host" "$host" >&2
  exit 1
fi

cd -- "$repo"
args=(--flake "path:$repo#$host")
if [[ ${NIX_BOOTSTRAP_ACCEPT_FLAKE_CONFIG:-0} == 1 ]]; then
  args+=(--accept-flake-config)
fi
if [[ $host == lavender-mist ]]; then
  args+=(--max-jobs 1 --cores 4)
fi

if [[ $action == build ]]; then
  exec env NIX_CONFIG='experimental-features = nix-command flakes' \
    nixos-rebuild "${args[@]}" "$action"
fi
exec sudo env NIX_CONFIG='experimental-features = nix-command flakes' \
  nixos-rebuild "${args[@]}" "$action"
