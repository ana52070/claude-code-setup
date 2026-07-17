# Save clipboard image to paste-cache for Claude to analyze via MiMo MCP
# Must run: powershell -STA -ExecutionPolicy Bypass -File this_script.ps1

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$img = [System.Windows.Forms.Clipboard]::GetImage()
if ($img -ne $null) {
    $dir = "$env:USERPROFILE\.claude\paste-cache"
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $path = Join-Path $dir "$timestamp.png"
    try {
        $img.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        Write-Host "[clipboard] Image saved: $path"
    } catch {
        Write-Host "[clipboard] Failed to save image: $_"
    }
    $img.Dispose()
}
# Always exit 0 — let the message through even if no image or error
exit 0
