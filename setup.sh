#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"

echo "[INFO] Claude Code Setup Installer"
echo "[INFO] Source: $REPO_DIR"
echo ""

# Install global CLAUDE.md
if [ -f "$REPO_DIR/CLAUDE.md" ]; then
  mkdir -p "$CLAUDE_DIR"
  cp "$REPO_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
  echo "[OK] CLAUDE.md installed"
fi

# Install hooks
if [ -d "$REPO_DIR/config/hooks" ]; then
  mkdir -p "$CLAUDE_DIR/hooks"
  cp -r "$REPO_DIR/config/hooks/"* "$CLAUDE_DIR/hooks/" 2>/dev/null || true
  chmod +x "$CLAUDE_DIR/hooks/"*.sh 2>/dev/null || true
  echo "[OK] Hooks installed ($(ls -1 "$CLAUDE_DIR/hooks" | wc -l) files)"
fi

# Install commands
if [ -d "$REPO_DIR/config/commands" ]; then
  mkdir -p "$CLAUDE_DIR/commands"
  cp -r "$REPO_DIR/config/commands/"* "$CLAUDE_DIR/commands/" 2>/dev/null || true
  echo "[OK] Commands installed ($(ls -1 "$CLAUDE_DIR/commands" | wc -l) files)"
fi

# Merge settings.json (don't overwrite)
if [ -f "$CLAUDE_DIR/settings.json" ]; then
  echo "[WARN] ~/.claude/settings.json exists — not overwriting"
  echo "       See $REPO_DIR/config/settings.json for template"
else
  cp "$REPO_DIR/config/settings.json" "$CLAUDE_DIR/settings.json"
  echo "[OK] settings.json template installed (edit to add API keys!)"
fi

# Install skills (prompt user)
echo ""
echo "Skills available in $REPO_DIR/skills/:"
for skill in "$REPO_DIR/skills/"*/; do
  name=$(basename "$skill")
  echo "  - $name"
done

echo ""
echo "To install a skill:  ln -s \"$REPO_DIR/skills/<name>\" \"$CLAUDE_DIR/skills/\""
echo "Or copy:            cp -r \"$REPO_DIR/skills/<name>\" \"$CLAUDE_DIR/skills/\""
echo ""

# Summary
echo "============================================"
echo "  Install complete!"
echo "============================================"
echo ""
echo "  Next steps:"
echo "  1. Edit ~/.claude/settings.json → add API keys"
echo "  2. Symlink or copy skills you want"
echo "  3. Start Claude: claude"
echo ""
echo "  Repo: https://github.com/ana52070/claude-code-setup"
