<#
.SYNOPSIS
    Claude Code Setup Installer (Windows PowerShell)
.DESCRIPTION
    Installs CLAUDE.md, hooks, commands for Claude Code
#>

$ErrorActionPreference = "Stop"
$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = "$env:USERPROFILE\.claude"

Write-Host "[INFO] Claude Code Setup Installer" -ForegroundColor Green
Write-Host "[INFO] Source: $RepoDir" -ForegroundColor Green
Write-Host ""

# Install global CLAUDE.md
if (Test-Path "$RepoDir\CLAUDE.md") {
    New-Item -ItemType Directory -Path $ClaudeDir -Force | Out-Null
    Copy-Item "$RepoDir\CLAUDE.md" "$ClaudeDir\CLAUDE.md" -Force
    Write-Host "[OK] CLAUDE.md installed" -ForegroundColor Green
}

# Install hooks
if (Test-Path "$RepoDir\config\hooks") {
    New-Item -ItemType Directory -Path "$ClaudeDir\hooks" -Force | Out-Null
    Get-ChildItem "$RepoDir\config\hooks\*" | ForEach-Object {
        Copy-Item $_.FullName "$ClaudeDir\hooks\" -Force
    }
    Write-Host "[OK] Hooks installed ($(Get-ChildItem "$ClaudeDir\hooks" | Measure-Object | Select-Object -ExpandProperty Count) files)" -ForegroundColor Green
}

# Install commands
if (Test-Path "$RepoDir\config\commands") {
    New-Item -ItemType Directory -Path "$ClaudeDir\commands" -Force | Out-Null
    Get-ChildItem "$RepoDir\config\commands\*" | ForEach-Object {
        Copy-Item $_.FullName "$ClaudeDir\commands\" -Force
    }
    Write-Host "[OK] Commands installed" -ForegroundColor Green
}

# settings.json
if (Test-Path "$ClaudeDir\settings.json") {
    Write-Host "[WARN] settings.json exists — not overwriting" -ForegroundColor Yellow
    Write-Host "       See $RepoDir\config\settings.json for template" -ForegroundColor Yellow
} else {
    Copy-Item "$RepoDir\config\settings.json" "$ClaudeDir\settings.json"
    Write-Host "[OK] settings.json template installed" -ForegroundColor Green
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Install complete!" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Next steps:" -ForegroundColor White
Write-Host "  1. Edit $ClaudeDir\settings.json → add API keys" -ForegroundColor White
Write-Host "  2. Copy skills from $RepoDir\skills\ to $ClaudeDir\skills\" -ForegroundColor White
Write-Host "  3. Start Claude" -ForegroundColor White
Write-Host ""
