# =============================================================================
# Secret Push Block - PowerShell Installer (Windows)
# https://github.com/Muminur/secret-push-block-github
# =============================================================================

Write-Host "🔒 Secret Push Block - Installer" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# -----------------------------------------------------------------------------
# Set paths
# -----------------------------------------------------------------------------
$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$CommandsDir = Join-Path $ClaudeDir "commands"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# -----------------------------------------------------------------------------
# Install Claude Code Skill
# -----------------------------------------------------------------------------
Write-Host "📁 Installing Claude Code skill..." -ForegroundColor Yellow

if (-not (Test-Path $CommandsDir)) {
    New-Item -ItemType Directory -Path $CommandsDir -Force | Out-Null
}

$SkillSource = Join-Path $ScriptDir "claude-skill\github-guardrails.md"
if (Test-Path $SkillSource) {
    Copy-Item $SkillSource -Destination $CommandsDir -Force
    Write-Host "   ✅ Installed: $CommandsDir\github-guardrails.md" -ForegroundColor Green
} else {
    Write-Host "   ❌ Error: github-guardrails.md not found" -ForegroundColor Red
    exit 1
}

Write-Host ""

# -----------------------------------------------------------------------------
# Install Git Hooks (if in a git repository)
# -----------------------------------------------------------------------------
if (Test-Path ".git") {
    Write-Host "📁 Installing Git hooks to current repository..." -ForegroundColor Yellow

    # Check for Husky
    if (Test-Path ".husky") {
        $HooksDir = ".husky"
        Write-Host "   📦 Husky detected, installing to .husky/" -ForegroundColor Cyan
    } else {
        $HooksDir = ".git\hooks"
        Write-Host "   📦 Installing to .git\hooks\" -ForegroundColor Cyan
    }

    Copy-Item (Join-Path $ScriptDir "hooks\pre-commit") -Destination $HooksDir -Force
    Copy-Item (Join-Path $ScriptDir "hooks\commit-msg") -Destination $HooksDir -Force

    Write-Host "   ✅ Installed: pre-commit hook" -ForegroundColor Green
    Write-Host "   ✅ Installed: commit-msg hook" -ForegroundColor Green
} else {
    Write-Host "⚠️  Not in a git repository. Skipping git hooks installation." -ForegroundColor Yellow
    Write-Host "   To install hooks later, run from your project root:" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   # For Husky projects:" -ForegroundColor Gray
    Write-Host "   Copy-Item hooks\pre-commit .husky\" -ForegroundColor Gray
    Write-Host "   Copy-Item hooks\commit-msg .husky\" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   # For standard git:" -ForegroundColor Gray
    Write-Host "   Copy-Item hooks\pre-commit .git\hooks\" -ForegroundColor Gray
    Write-Host "   Copy-Item hooks\commit-msg .git\hooks\" -ForegroundColor Gray
}

Write-Host ""
Write-Host "=================================" -ForegroundColor Cyan
Write-Host "✅ Installation complete!" -ForegroundColor Green
Write-Host ""
Write-Host "What was installed:" -ForegroundColor White
Write-Host "  1. Claude Code skill for GitHub security guardrails" -ForegroundColor Gray
Write-Host "  2. Pre-commit hook (blocks secrets and .env files)" -ForegroundColor Gray
Write-Host "  3. Commit-msg hook (blocks AI references in commits)" -ForegroundColor Gray
Write-Host ""
Write-Host "The hooks will automatically:" -ForegroundColor White
Write-Host "  • Block .env files from being committed" -ForegroundColor Gray
Write-Host "  • Detect hardcoded API keys and secrets" -ForegroundColor Gray
Write-Host "  • Prevent commit messages mentioning AI/Claude" -ForegroundColor Gray
Write-Host ""
