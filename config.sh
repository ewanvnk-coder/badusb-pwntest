#!/usr/bin/env bash
# Rewrites the GitHub raw URL (user/repo/branch) across every payload and script.
# Usage: ./config.sh <github-user> <repo> [branch]
# Example: ./config.sh ewanvnk-coder badusb-pwntest main
set -euo pipefail

USER="${1:-}"; REPO="${2:-}"; BRANCH="${3:-main}"
if [ -z "$USER" ] || [ -z "$REPO" ]; then
    echo "usage: $0 <github-user> <repo> [branch]"
    exit 1
fi

HERE="$(cd "$(dirname "$0")" && pwd)"
NEW="https://raw.githubusercontent.com/$USER/$REPO/$BRANCH"
# match any previous raw URL up to /main or /<branch>, stop before the next path
# segment or any quote/space so we never swallow a closing ' or "
PATTERN="https://raw\.githubusercontent\.com/[^/]*/[^/]*/[^/\"' ]*"

count=0
while IFS= read -r f; do
    if grep -qE "$PATTERN" "$f"; then
        sed -i -E "s#$PATTERN#$NEW#g" "$f"
        echo "  updated $f"
        count=$((count+1))
    fi
done < <(find "$HERE/payloads" "$HERE/scripts" -type f)

echo "Done. Rewrote $count file(s) to base: $NEW"
