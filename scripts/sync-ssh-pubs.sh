#!/usr/bin/env bash
# Export public keys from the Bitwarden SSH agent into ~/.ssh/keys/<name>.pub
# Run after unlocking Bitwarden on a new machine, or when keys change.
set -euo pipefail

keys_dir="$HOME/.ssh/keys"
mkdir -p "$keys_dir"
chmod 700 "$HOME/.ssh" "$keys_dir"

keys="$(ssh-add -L)"
while read -r type key name; do
  [ -z "$key" ] && continue
  file="$keys_dir/${name// /-}.pub"
  printf '%s %s %s\n' "$type" "$key" "$name" > "$file"
  echo "wrote $file"
done <<< "$keys"
