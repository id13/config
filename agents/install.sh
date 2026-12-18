#!/usr/bin/env bash
# Links the shared agents file and skills into every harness. Idempotent.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.agents/backup-$(date +%Y%m%d%H%M%S)"

link() {
  local target="$1" path="$2"
  mkdir -p "$(dirname "$path")"
  if [ -L "$path" ] && [ "$(realpath "$path")" = "$(realpath "$target")" ]; then return; fi
  if [ -e "$path" ] || [ -L "$path" ]; then
    mkdir -p "$BACKUP"
    mv "$path" "$BACKUP/$(echo "$path" | sed "s|$HOME/||; s|/|__|g")"
  fi
  ln -s "$target" "$path"
  echo "linked $path"
}

for f in "$HOME/.agents/AGENTS.md" "$HOME/.codex/AGENTS.md" "$HOME/.claude/CLAUDE.md" "$HOME/.config/opencode/AGENTS.md" "$HOME/.gemini/AGENTS.md"; do
  link "$SRC/AGENTS.md" "$f"
done

for dir in "$SRC"/skills/*/; do
  name="$(basename "$dir")"
  link "$SRC/skills/$name" "$HOME/.agents/skills/$name"   # Codex, OpenCode
  link "$SRC/skills/$name" "$HOME/.claude/skills/$name"   # Claude Code
  if [ -e "$HOME/.codex/skills/$name" ] || [ -L "$HOME/.codex/skills/$name" ]; then
    mkdir -p "$BACKUP"; mv "$HOME/.codex/skills/$name" "$BACKUP/codex-skills__$name"   # deprecated Codex path, avoid duplicates
    echo "moved deprecated ~/.codex/skills/$name to $BACKUP"
  fi
done

[ -d "$BACKUP" ] && echo "backups in $BACKUP" || true
