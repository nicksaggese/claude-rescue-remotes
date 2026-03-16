#!/usr/bin/env bash
set -euo pipefail

# Install rescue-remotes for Claude Code
# Usage: curl -fsSL https://raw.githubusercontent.com/nicksaggese/claude-rescue-remotes/main/install.sh | bash

REPO_URL="https://github.com/nicksaggese/claude-rescue-remotes"
SCRIPT_DIR="$HOME/.claude/scripts"
SKILL_DIR="$HOME/.claude/skills/rescue-remotes"

echo "Installing claude-rescue-remotes..."

# Create directories
mkdir -p "$SCRIPT_DIR"
mkdir -p "$SKILL_DIR"

# Download files
if command -v curl &>/dev/null; then
  FETCH="curl -fsSL"
elif command -v wget &>/dev/null; then
  FETCH="wget -qO-"
else
  echo "ERROR: curl or wget required"
  exit 1
fi

BASE_RAW="https://raw.githubusercontent.com/nicksaggese/claude-rescue-remotes/main"

$FETCH "$BASE_RAW/bin/rescue-remote" > "$SCRIPT_DIR/rescue-remote"
chmod +x "$SCRIPT_DIR/rescue-remote"
echo "  Installed $SCRIPT_DIR/rescue-remote"

$FETCH "$BASE_RAW/skill/SKILL.md" > "$SKILL_DIR/SKILL.md"
echo "  Installed $SKILL_DIR/SKILL.md"

# Add to PATH if not already there
SHELL_RC=""
if [ -f "$HOME/.zshrc" ]; then
  SHELL_RC="$HOME/.zshrc"
elif [ -f "$HOME/.bashrc" ]; then
  SHELL_RC="$HOME/.bashrc"
fi

if [ -n "$SHELL_RC" ]; then
  if ! grep -q '.claude/scripts' "$SHELL_RC" 2>/dev/null; then
    echo "" >> "$SHELL_RC"
    echo '# Claude Code scripts' >> "$SHELL_RC"
    echo 'export PATH="$HOME/.claude/scripts:$PATH"' >> "$SHELL_RC"
    echo "  Added ~/.claude/scripts to PATH in $(basename "$SHELL_RC")"
  fi
fi

echo ""
echo "Done! You now have:"
echo "  - rescue-remote command (run in a terminal to recover dead remotes)"
echo "  - /rescue-remotes skill (run inside Claude Code to diagnose + get commands)"
echo ""
echo "Restart your shell or run: export PATH=\"\$HOME/.claude/scripts:\$PATH\""
