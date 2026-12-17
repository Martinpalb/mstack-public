#!/usr/bin/env bash
# Symlinks the skills in this repo into Claude Code and Codex.
# Run again after adding a skill. Never overwrites a real folder.
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
for dest in "$HOME/.claude/skills" "$HOME/.codex/skills"; do
  mkdir -p "$dest"
  for skill in "$repo"/skills/*/; do
    name="$(basename "$skill")"
    target="$dest/$name"
    if [ -L "$target" ]; then
      ln -sfn "${skill%/}" "$target"
    elif [ -e "$target" ]; then
      echo "Skipping $target: a real folder already exists. Move it away and run again." >&2
      continue
    else
      ln -s "${skill%/}" "$target"
    fi
    echo "$target -> ${skill%/}"
  done
done
