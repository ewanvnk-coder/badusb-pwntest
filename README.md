# badusb-pwntest

A **non-destructive BadUSB proof-of-concept** for a T-Embed (LilyGO T-Embed CC1101)
running **Bruce** firmware. When you run the payload against a machine *you own and are
authorised to test*, the T-Embed acts as a USB keyboard, opens a terminal, downloads a
small script from this repo, and that script pops up a `PWNED!` image.

That is all it does. It does **not** steal data, install anything persistent, change any
settings, or hide itself. The whole point is the picture. Use it only on your own
hardware or where you have explicit permission. BadUSB keystroke injection against
machines you do not own is illegal in most places.

## What happens, step by step

1. You plug the T-Embed into the target and run one of the `payloads/*.txt` scripts from
   Bruce's **BadUSB** menu.
2. The T-Embed types for you:
   - **Windows** -> `Win+R` -> PowerShell -> downloads and runs `scripts/pwn.ps1`
   - **macOS** -> Spotlight -> Terminal -> downloads and runs `scripts/pwn.sh`
   - **Linux** -> run box / terminal -> downloads and runs `scripts/pwn.sh`
3. The downloaded script detects the OS, downloads `pwned.png`, and opens it in the
   default image viewer. Done.

### "Detects the OS"

Ducky Script on the device can't branch, so **OS detection happens in two places**:

- You pick the payload that matches the target OS on the T-Embed (each opens the right
  terminal for that OS).
- `pwn.sh` then detects macOS vs Linux at runtime (`uname`) and opens the image the right
  way (`open` vs `xdg-open`). `pwn.ps1` reports the Windows version.

So one `.sh` covers both Unix targets; you only choose Windows vs Unix on the device.

## Files

```
payloads/
  windows.txt          Win+R -> PowerShell one-liner
  macos.txt            Spotlight -> Terminal
  linux.txt            GNOME ALT+F2 -> terminal guess (kgx/gnome-terminal/konsole/...)
  linux_ctrlalt.txt    fallback: CTRL+ALT+T opens terminal
scripts/
  pwn.ps1              Windows: download + show pwned.png
  pwn.sh               Linux/macOS: detect OS, download + show pwned.png
pwned.png              the payload image
config.sh              rewrite the GitHub URL in every file at once
```

## Setup

1. **Point the payloads at your repo.** They ship pointing at
   `ewanvnk-coder/badusb-pwntest` on branch `main`. If your username, repo name, or
   branch differ, run:
   ```sh
   ./config.sh <github-user> <repo> [branch]
   ```
2. **Push to GitHub** (must be a public repo so the target can fetch over HTTPS with no
   auth):
   ```sh
   git remote add origin https://github.com/<github-user>/<repo>.git
   git push -u origin main
   ```
   Confirm the raw URL loads in a browser, e.g.
   `https://raw.githubusercontent.com/<github-user>/<repo>/main/pwned.png`.
3. **Copy the payloads to the T-Embed SD card** into Bruce's BadUSB folder
   (`/badusb/` on the SD). Then: Bruce menu -> Others/BadUSB -> pick the OS payload ->
   Run.

## Notes / tuning

- The `DELAY` values are conservative. If a step fires before the window is ready on a
  slow machine, bump the delay before it.
- Windows SmartScreen / execution policy: the one-liner uses
  `-ExecutionPolicy Bypass`, which works for an in-memory `iex` without touching machine
  policy. A locked-down host with Constrained Language Mode or script-block blocking may
  still stop it. That is expected; it's a demo, not an evasion tool.
- Linux: `linux.txt` targets GNOME (ALT+F2). On KDE/XFCE/other, use `linux_ctrlalt.txt`.
- No network on the target, or GitHub blocked -> nothing pops. The scripts print a
  failure line and exit cleanly.

## Scope

Authorised testing and security education only, on devices you own or have written
permission to test. This repo is intentionally harmless: swapping `pwned.png` for
anything that alters the target turns a demo into an attack, and that's on you.
