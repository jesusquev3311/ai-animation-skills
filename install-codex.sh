#!/usr/bin/env bash
# Links repository skills into Codex's skill directory and runs shared setup.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODEX_ROOT="${CODEX_HOME:-$HOME/.codex}"
DEST="${CODEX_SKILLS_DIR:-$CODEX_ROOT/skills}"

mkdir -p "$DEST"
for d in "$ROOT"/skills/*/; do
  name="$(basename "$d")"
  if [ -e "$DEST/$name" ] && [ ! -L "$DEST/$name" ]; then
    echo "skip $name: $DEST/$name already exists and is not a link"
    continue
  fi
  ln -sfn "${d%/}" "$DEST/$name"
  echo "linked $name"
done

bash "$ROOT/kit/setup.sh" "$@"
