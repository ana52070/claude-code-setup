<#
.SYNOPSIS
    Claude Code Setup - One-click Installer (PowerShell)
    Target: ~/.claude/
.DESCRIPTION
    Installs CLAUDE.md, hooks, commands, and settings template for Claude Code.
.NOTES
    Run with: powershell -ExecutionPolicy Bypass -File setup.ps1
#>

$ErrorActionPreference = "Stop"
$Repo = "https://github.com/dive2pro/claude-code-setup.git"
$CloneDir = "$env:TEMP\claude-code-setup-$PID"
$ClaudeDir = "$env:USERPROFILE\.claude"

function Write-Info  { Write-Host "[INFO] $args" -ForegroundColor Green }
function Write-Warn  { Write-Host "[WARN] $args" -ForegroundColor Yellow }
function Write-Error { Write-Host "[ERROR] $args" -ForegroundColor Red }

# --- Pre-flight checks ---
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "git is required but not installed."
    exit 1
}

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Warn "claude command not found in PATH. Install Claude Code first."
}

# --- Clone ---
Write-Info "Downloading claude-code-setup..."
Remove-Item -Path $CloneDir -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
try {
    git clone --depth=1 $Repo $CloneDir 2>$null
} catch {
    Write-Error "Failed to clone repository."
    exit 1
}

# --- Backup existing config ---
if (Test-Path $ClaudeDir) {
    $backupDir = "$ClaudeDir.backup-$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    Write-Info "Backing up existing config → $backupDir"
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    if (Test-Path "$ClaudeDir\CLAUDE.md")     { Copy-Item "$ClaudeDir\CLAUDE.md" $backupDir\ }
    if (Test-Path "$ClaudeDir\hooks")          { Copy-Item -Recurse "$ClaudeDir\hooks" $backupDir\ }
    if (Test-Path "$ClaudeDir\commands")       { Copy-Item -Recurse "$ClaudeDir\commands" $backupDir\ }
}

# --- Create directories ---
New-Item -ItemType Directory -Path "$ClaudeDir\hooks" -Force | Out-Null
New-Item -ItemType Directory -Path "$ClaudeDir\commands" -Force | Out-Null

# --- Install CLAUDE.md ---
Write-Info "Installing global CLAUDE.md..."
Copy-Item "$CloneDir\CLAUDE.md" "$ClaudeDir\CLAUDE.md" -Force

# --- Install hooks ---
Write-Info "Installing hooks..."
Get-ChildItem "$CloneDir\.claude\hooks\*" | ForEach-Object {
    Copy-Item $_.FullName "$ClaudeDir\hooks\" -Force
}

# --- Install commands ---
Write-Info "Installing commands..."
Get-ChildItem "$CloneDir\.claude\commands\*" | ForEach-Object {
    Copy-Item $_.FullName "$ClaudeDir\commands\" -Force
}

# --- Merge settings.json ---
if (Test-Path "$ClaudeDir\settings.json") {
    Write-Warn "Existing settings.json found — NOT overwriting."
    Write-Warn "  → See $CloneDir\.claude\settings.json for the template."
} else {
    Write-Info "Installing settings.json template..."
    Copy-Item "$CloneDir\.claude\settings.json" "$ClaudeDir\settings.json" -Force
    Write-Warn "  ⚠️  Edit $ClaudeDir\settings.json and fill in your API keys!"
}

# --- Cleanup ---
Remove-Item -Path $CloneDir -Recurse -Force -ErrorAction SilentlyContinue | Out-Null

# --- Summary ---
Write-Host ""
Write-Info "=" * 44
Write-Info "  Claude Code Setup 安装完成!"
Write-Info "=" * 44
Write-Host ""
Write-Host "  已安装:"
Write-Host "    • CLAUDE.md (全局指令)"
$hookCount = (Get-ChildItem "$ClaudeDir\hooks\*" | Measure-Object).Count
$cmdCount = (Get-ChildItem "$ClaudeDir\commands\*" | Measure-Object).Count
Write-Host "    • Hooks ($hookCount 个)"
Write-Host "    • Commands ($cmdCount 个)"
Write-Host ""
Write-Host "  接下来:"
Write-Host "    1. 编辑 $ClaudeDir\settings.json 填入 API keys"
Write-Host "    2. 安装 MCP 服务器 → 见 docs/MCPS.md"
Write-Host "    3. 安装 Skills → 见 docs/SKILLS.md"
Write-Host "    4. 启动 claude 开始使用!"
Write-Host ""
Write-Host "  更多说明: https://github.com/dive2pro/claude-code-setup"
Write-Host ""
