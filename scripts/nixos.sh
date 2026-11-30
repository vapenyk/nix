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
args=(--no-update-lock-file --flake "path:$repo#$host")
if [[ $host == lavender-mist ]]; then
  # The installed Nix daemon handles builds before the new profile takes effect.
  args+=(--max-jobs 1 --cores 4)
fi

if [[ $action == build ]]; then
  exec env NIX_CONFIG='experimental-features = nix-command flakes' \
    nixos-rebuild "${args[@]}" "$action"
fi
nix_config='experimental-features = nix-command flakes'
if [[ ${NIX_BOOTSTRAP_CACHE:-0} == 1 ]]; then
  nix_config=$(nix --extra-experimental-features nix-command eval --raw \
    --file "$repo/modules/nix-settings.nix" --apply '
      settings: builtins.concatStringsSep "\n" (map
        (name: name + " = " + builtins.concatStringsSep " " settings.${name})
        (builtins.attrNames settings))
    ')
fi
exec sudo env NIX_CONFIG="$nix_config" \
  nixos-rebuild "${args[@]}" "$action"
