#!/usr/bin/env bash

set -e

BASEDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

# ~/.ssh/config is not symlinked (other tools append to it: coder, roo, ...);
# instead it Includes this folder's config.d, one host per file.
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
CONFIG="$HOME/.ssh/config"
LINE="Include $BASEDIR/config.d/*.conf"
[ -f "$CONFIG" ] || { touch "$CONFIG"; chmod 600 "$CONFIG"; }

if grep -qxF "$LINE" "$CONFIG"; then
  echo "ssh config already includes $BASEDIR/config.d"
else
  # Include must come before the first Host block to apply globally
  echo "Adding to $CONFIG:"
  echo "  $LINE"
  { echo "# dotfiles: per-host ssh configs"; echo "$LINE"; echo; cat "$CONFIG"; } > "$CONFIG.tmp"
  mv "$CONFIG.tmp" "$CONFIG"
  chmod 600 "$CONFIG"
fi
echo "Hosts: $(grep -h '^Host ' "$BASEDIR"/config.d/*.conf | sed 's/^Host //' | tr '\n' ' ')"
