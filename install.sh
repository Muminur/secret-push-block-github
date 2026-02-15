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
# Parse arguments
# -----------------------------------------------------------------------------
INSTALL_MODE="local"  # default: local (per-project)
for arg in "$@"; do
  case "$arg" in
    --global) INSTALL_MODE="global" ;;
    --local)  INSTALL_MODE="local" ;;
    --help|-h)
      echo "Usage: install.sh [--global|--local]"
      echo ""
      echo "  --global  Install hooks globally for ALL git repos"
      echo "  --local   Install hooks for current repo only (default)"
      echo ""
      exit 0
      ;;
  esac
done

# -----------------------------------------------------------------------------
# Detect paths
# -----------------------------------------------------------------------------
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" || "$OSTYPE" == "cygwin" ]]; then
  CLAUDE_DIR="${USERPROFILE:-$HOME}/.claude"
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
# Install Git Hooks
# -----------------------------------------------------------------------------
if [ "$INSTALL_MODE" = "global" ]; then
  # Global installation: set up shared hooks directory
  GLOBAL_HOOKS_DIR="$HOME/.git-hooks"
  echo "📁 Installing Git hooks GLOBALLY to $GLOBAL_HOOKS_DIR..."

  mkdir -p "$GLOBAL_HOOKS_DIR"

  # Copy all hooks
  for hook in pre-commit commit-msg pre-push; do
    if [ -f "$SCRIPT_DIR/hooks/$hook" ]; then
      cp "$SCRIPT_DIR/hooks/$hook" "$GLOBAL_HOOKS_DIR/"
      chmod +x "$GLOBAL_HOOKS_DIR/$hook"
      echo "   ✅ Installed: $GLOBAL_HOOKS_DIR/$hook"
    fi
  done

  # Set global hooks path
  git config --global core.hooksPath "$GLOBAL_HOOKS_DIR"
  echo ""
  echo "   ✅ Set git config --global core.hooksPath = $GLOBAL_HOOKS_DIR"
  echo ""
  echo "   ⚠️  Global hooks now apply to ALL git repositories."
  echo "   ⚠️  Per-repo .git/hooks/ will be IGNORED unless you unset this."
  echo "   ⚠️  To disable: git config --global --unset core.hooksPath"

elif [ -d ".git" ]; then
  echo "📁 Installing Git hooks to current repository..."

  # Check for Husky
  if [ -d ".husky" ]; then
    HOOKS_DIR=".husky"
    echo "   📦 Husky detected, installing to .husky/"
  else
    HOOKS_DIR=".git/hooks"
    echo "   📦 Installing to .git/hooks/"
  fi

  for hook in pre-commit commit-msg pre-push; do
    if [ -f "$SCRIPT_DIR/hooks/$hook" ]; then
      cp "$SCRIPT_DIR/hooks/$hook" "$HOOKS_DIR/"
      chmod +x "$HOOKS_DIR/$hook"
      echo "   ✅ Installed: $hook hook"
    fi
  done
else
  echo "⚠️  Not in a git repository. Skipping git hooks installation."
  echo "   To install hooks later, run from your project root:"
  echo ""
  echo "   # For global installation (all repos):"
  echo "   bash $SCRIPT_DIR/install.sh --global"
  echo ""
  echo "   # For per-project installation:"
  echo "   cd /path/to/project && bash $SCRIPT_DIR/install.sh"
fi

echo ""
echo "================================="
echo "✅ Installation complete!"
echo ""
echo "What was installed:"
echo "  1. Claude Code skill for GitHub security guardrails"
echo "  2. Pre-commit hook (blocks secrets and .env files)"
echo "  3. Commit-msg hook (blocks AI references in commits)"
echo "  4. Pre-push hook (final guard — scans all commits for AI references)"
echo ""
echo "The hooks will automatically:"
echo "  • Block .env files from being committed"
echo "  • Detect hardcoded API keys and secrets"
echo "  • Prevent commit messages mentioning AI/Claude"
echo "  • Block pushes containing AI contributor references"
echo ""
