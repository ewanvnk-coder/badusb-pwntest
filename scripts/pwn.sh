#!/usr/bin/env bash
# PWNED master payload (Linux / macOS). Non-destructive.
#
# ================= SWAP THE PAYLOAD (edit, then push) =================
# Default: download an image from assets/ and open it.
IMG="pwned.png"        # any image file sitting in this repo's assets/ folder
#
# OR run a program / animation instead. Set CMD and IMG is ignored:
CMD=""
#   CMD="cmatrix"                          # green "matrix" rain (needs cmatrix installed)
#   CMD="xdg-open https://your.link.here"  # open a web page / web animation in the browser
#   CMD="aafire -driver slang"             # ascii fire (needs libaa/aafire)
#   CMD="open -a Photos"                   # macOS: launch an app
# After editing: git commit -am "swap payload" && git push
# =====================================================================

BASE="https://raw.githubusercontent.com/ewanvnk-coder/badusb-pwntest/main"
OS="$(uname -s)"
echo ""
echo "  [*] PWNED payload running on $OS"

# --- app / animation mode ---
if [ -n "$CMD" ]; then
    echo "  [*] launching: $CMD"
    eval "$CMD"
    echo "  [+] done. nothing was changed."
    exit 0
fi

# --- image mode ---
DIR="$(mktemp -d 2>/dev/null || echo /tmp)"
OUT="$DIR/$IMG"
if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$BASE/assets/$IMG" -o "$OUT"
elif command -v wget >/dev/null 2>&1; then
    wget -q "$BASE/assets/$IMG" -O "$OUT"
else
    echo "  [!] no curl or wget on this host"; exit 1
fi

case "$OS" in
    Darwin) open "$OUT" ;;
    Linux)  (xdg-open "$OUT" >/dev/null 2>&1 &) \
            || (feh "$OUT" >/dev/null 2>&1 &) \
            || (eog "$OUT" >/dev/null 2>&1 &) ;;
    *)      echo "  image saved at $OUT" ;;
esac
echo "  [+] PWNED. nothing was changed."
