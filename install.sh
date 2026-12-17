#!/usr/bin/env bash
# Install plugins from this repository into ~/.config/omarchy/plugins/<id>.
# Usage: ./install.sh [folder ...]   (no arguments installs every plugin)
set -euo pipefail

repo=$(cd "$(dirname "$0")" && pwd)
dest=${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins
mkdir -p "$dest"

if (($#)); then folders=("$@"); else
  folders=()
  for m in "$repo"/*/manifest.json; do folders+=("$(basename "$(dirname "$m")")"); done
fi

for folder in "${folders[@]}"; do
  src=$repo/${folder%/}
  [[ -f $src/manifest.json ]] || { echo "skip: $folder has no manifest.json" >&2; continue; }
  id=$(jq -r .id "$src/manifest.json")
  target=$dest/$id
  if [[ -e $target ]]; then
    backup=$target.bak.$(date +%s)
    mv "$target" "$backup"
    echo "backed up existing $id to $backup"
  fi
  cp -r "$src" "$target"
  rm -f "$target/README.md"
  omarchy plugin validate "$target"
  echo "installed $id"
done

omarchy-shell shell rescanPlugins 2>/dev/null || true
echo "Done. See each plugin's README for enabling it or binding a key."
