#!/usr/bin/env bash
# ============================================================================
# Claude Code Setup - One-click Installer (Bash)
# Target: ~/.claude/
# Supports: macOS, Linux, WSL
# ============================================================================

set -euo pipefail

REPO="https://github.com/dive2pro/claude-code-setup.git"
CLONE_DIR="/tmp/claude-code-setup-$$"
CLAUDE_DIR="${HOME}/.claude"
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# --- Pre-flight checks ---
if ! command -v git &>/dev/null; then
  error "git is required but not installed."
  exit 1
fi

if ! command -v claude &>/dev/null; then
  warn "claude command not found in PATH. Install Claude Code first: https://docs.anthropic.com/en/docs/claude-code/overview"
fi

# --- Clone ---
info "Downloading claude-code-setup..."
git clone --depth=1 "$REPO" "$CLONE_DIR" 2>/dev/null || {
  error "Failed to clone repository."
  exit 1
}

# --- Backup existing config ---
if [ -d "$CLAUDE_DIR" ]; then
  BACKUP_DIR="${CLAUDE_DIR}.backup-$(date +%Y%m%d_%H%M%S)"
  info "Backing up existing config → $BACKUP_DIR"
  mkdir -p "$BACKUP_DIR"
  [ -f "$CLAUDE_DIR/CLAUDE.md" ] && cp "$CLAUDE_DIR/CLAUDE.md" "$BACKUP_DIR/"
  [ -d "$CLAUDE_DIR/hooks" ]     && cp -r "$CLAUDE_DIR/hooks" "$BACKUP_DIR/"
  [ -d "$CLAUDE_DIR/commands" ]  && cp -r "$CLAUDE_DIR/commands" "$BACKUP_DIR/"
fi

# --- Install CLAUDE.md ---
info "Installing global CLAUDE.md..."
mkdir -p "$CLAUDE_DIR"
cp "$CLONE_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"

# --- Install hooks ---
info "Installing hooks..."
mkdir -p "$CLAUDE_DIR/hooks"
cp -r "$CLONE_DIR/.claude/hooks/"* "$CLAUDE_DIR/hooks/" 2>/dev/null || true
chmod +x "$CLAUDE_DIR/hooks/"*.sh 2>/dev/null || true

# --- Install commands ---
info "Installing commands..."
mkdir -p "$CLAUDE_DIR/commands"
cp -r "$CLONE_DIR/.claude/commands/"* "$CLAUDE_DIR/commands/" 2>/dev/null || true

# --- Merge settings.json (don't overwrite local settings) ---
if [ -f "$CLAUDE_DIR/settings.json" ]; then
  warn "Existing settings.json found — NOT overwriting."
  warn "  → See $CLONE_DIR/.claude/settings.json for the template."
  warn "  → Manually merge any new sections."
else
  info "Installing settings.json template..."
  cp "$CLONE_DIR/.claude/settings.json" "$CLAUDE_DIR/settings.json"
  warn "  ⚠️  Edit $CLAUDE_DIR/settings.json and fill in your API keys!"
fi

# --- Cleanup ---
rm -rf "$CLONE_DIR"

# --- Summary ---
echo ""
info "============================================"
info "  Claude Code Setup 安装完成!"
info "============================================"
echo ""
echo "  已安装:"
echo "    • CLAUDE.md (全局指令)"
echo "    • Hooks ($(ls -1 "$CLAUDE_DIR/hooks" 2>/dev/null | wc -l) 个)"
echo "    • Commands ($(ls -1 "$CLAUDE_DIR/commands" 2>/dev/null | wc -l) 个)"
echo ""
echo "  接下来:"
echo "    1. 编辑 ~/.claude/settings.json 填入 API keys"
echo "    2. 安装 MCP 服务器 → 见 docs/MCPS.md"
echo "    3. 安装 Skills → 见 docs/SKILLS.md"
echo "    4. 启动 claude 开始使用!"
echo ""
echo "  更多说明: https://github.com/dive2pro/claude-code-setup"
echo ""
