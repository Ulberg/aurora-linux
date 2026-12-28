#!/usr/bin/env bash
# First run on a Mac with Aurora NixOS installed. Safe to run again.
#   AURORA_HOST=<name> bash bootstrap.sh     <name> is a folder in hosts/: neo, mini
# Reads /etc/nixos but never changes it, so it stays as a fallback.
set -euo pipefail
repo="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
etc="${ETC_NIXOS:-/etc/nixos}"; host="${AURORA_HOST:-}"
stop() { echo "$1"; echo "Nothing was changed."; exit 1; }
[ "$(id -u)" != 0 ] || stop "Run this as yourself, without sudo."
[ -n "$host" ] && [ -f "$repo/hosts/$host/default.nix" ] ||
  stop "Say which Mac this is: AURORA_HOST=<name> bash bootstrap.sh (<name>: $(cd "$repo/hosts" && echo *))"
[ "$repo" = "$HOME/aurora-linux" ] || stop "This folder has to be $HOME/aurora-linux."
grep -q "user = \"$(id -un)\"" "$repo/flake.nix" || stop "flake.nix is set up for another user than $(id -un)."
[ -r "$etc/machine.nix" ] || stop "$etc/machine.nix is missing. Is this Aurora NixOS?"

# Anything in owner.nix that this repo does not know about?
extra="$(grep -vE '^[[:space:]]*(#.*)?$|^\{ \.\.\. \}: ?\{|imports = \[ \./desktop\.nix \];|allowUnfree = true;|passwordHooks = false;|programs\.firefox\.enable = true;|programs\._1password-gui = \{|^[[:space:]]*enable = true;|polkitPolicyOwners = |^[[:space:]]*\};?[[:space:]]*$' "$etc/owner.nix" || true)"
if [ -n "$extra" ] && [ -z "${IGNORE_EXTRA:-}" ]; then
  echo "$etc/owner.nix has settings that are not in this repo:"; sed 's/^/    /' <<<"$extra"
  stop "Add them to hosts/$host/default.nix, then run: IGNORE_EXTRA=1 bash bootstrap.sh"
fi

cp "$etc/machine.nix" "$repo/hosts/$host/machine.nix"
chmod u+w "$repo/hosts/$host/machine.nix"

# Start from exactly the Aurora version that is installed now.
if grep -q 'nixos-aurora/0\{40\}' "$repo/flake.nix"; then
  rev="$(tr -d ' \n' < "$etc/flake.lock" | grep -oE '"owner":"aurora-silicon","repo":"nixos-aurora","rev":"[0-9a-f]{40}"' | head -1 | grep -oE '[0-9a-f]{40}' || true)"
  [ -n "$rev" ] || stop "Could not read the installed Aurora version from $etc/flake.lock."
  sed -i "s/0000000000000000000000000000000000000000/$rev/" "$repo/flake.nix"
fi
[ -d "$repo/.git" ] || git -C "$repo" init -q -b main
git -C "$repo" add -A
nix --extra-experimental-features 'nix-command flakes' flake lock "$repo"
AURORA_HOST="$host" "$repo/bin/rebuild"
