#!/usr/bin/env bash
# Install adversarial-skills into Claude Code
set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_DIR="${HOME}/.claude/skills"

echo "Installing adversarial-skills..."

mkdir -p "$SKILLS_DIR"

# Symlink each skill
for skill in tenth-man red-blue; do
  if [ -L "$SKILLS_DIR/$skill" ]; then
    rm "$SKILLS_DIR/$skill"
  fi
  if [ -d "$SKILLS_DIR/$skill" ] && [ ! -L "$SKILLS_DIR/$skill" ]; then
    echo "  Warning: $SKILLS_DIR/$skill already exists (not a symlink). Skipping."
    echo "  Remove it manually if you want to use the symlinked version."
    continue
  fi
  ln -sf "$SCRIPT_DIR/$skill" "$SKILLS_DIR/$skill"
  echo "  Linked: $skill"
done

echo ""
echo "Done. Restart Claude Code or run /reload-plugins."
echo ""
echo "Available skills:"
echo "  /tenth-man      — Structured devil's advocacy (10 personas + 10th Man)"
echo "  /tenth-man-exec — Condensed panel review (standalone subskill)"
echo "  /red-blue       — Adversarial security engagement (Red Team / Blue Team)"
