#!/bin/bash

# =============================================================================
# Secret Push Block - Installer
# https://github.com/Muminur/secret-push-block-github
# =============================================================================

set -e

echo "🔒 Secret Push Block - Installer"
echo "================================="
echo ""

# -----------------------------------------------------------------------------
# Detect OS and set paths
# -----------------------------------------------------------------------------
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" || "$OSTYPE" == "cygwin" ]]; then
  CLAUDE_DIR="$USERPROFILE/.claude"
  if [ -z "$USERPROFILE" ]; then
    CLAUDE_DIR="$HOME/.claude"
  fi
else
  CLAUDE_DIR="$HOME/.claude"
fi

COMMANDS_DIR="$CLAUDE_DIR/commands"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# -----------------------------------------------------------------------------
# Install Claude Code Skill
# -----------------------------------------------------------------------------
echo "📁 Installing Claude Code skill..."

mkdir -p "$COMMANDS_DIR"

if [ -f "$SCRIPT_DIR/claude-skill/github-guardrails.md" ]; then
  cp "$SCRIPT_DIR/claude-skill/github-guardrails.md" "$COMMANDS_DIR/"
  echo "   ✅ Installed: $COMMANDS_DIR/github-guardrails.md"
else
  echo "   ❌ Error: github-guardrails.md not found"
  exit 1
fi

echo ""

# -----------------------------------------------------------------------------
# Install Git Hooks (if in a git repository)
# -----------------------------------------------------------------------------
if [ -d ".git" ]; then
  echo "📁 Installing Git hooks to current repository..."

  # Check for Husky
  if [ -d ".husky" ]; then
    HOOKS_DIR=".husky"
    echo "   📦 Husky detected, installing to .husky/"
  else
    HOOKS_DIR=".git/hooks"
    echo "   📦 Installing to .git/hooks/"
  fi

  cp "$SCRIPT_DIR/hooks/pre-commit" "$HOOKS_DIR/"
  cp "$SCRIPT_DIR/hooks/commit-msg" "$HOOKS_DIR/"
  chmod +x "$HOOKS_DIR/pre-commit" "$HOOKS_DIR/commit-msg"

  echo "   ✅ Installed: pre-commit hook"
  echo "   ✅ Installed: commit-msg hook"
else
  echo "⚠️  Not in a git repository. Skipping git hooks installation."
  echo "   To install hooks later, run from your project root:"
  echo ""
  echo "   # For Husky projects:"
  echo "   cp hooks/pre-commit .husky/"
  echo "   cp hooks/commit-msg .husky/"
  echo ""
  echo "   # For standard git:"
  echo "   cp hooks/pre-commit .git/hooks/"
  echo "   cp hooks/commit-msg .git/hooks/"
  echo "   chmod +x .git/hooks/pre-commit .git/hooks/commit-msg"
fi

echo ""
echo "================================="
echo "✅ Installation complete!"
echo ""
echo "What was installed:"
echo "  1. Claude Code skill for GitHub security guardrails"
echo "  2. Pre-commit hook (blocks secrets and .env files)"
echo "  3. Commit-msg hook (blocks AI references in commits)"
echo ""
echo "The hooks will automatically:"
echo "  • Block .env files from being committed"
echo "  • Detect hardcoded API keys and secrets"
echo "  • Prevent commit messages mentioning AI/Claude"
echo ""
