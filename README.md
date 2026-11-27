# badusb-pwntest

A **non-destructive BadUSB proof-of-concept** for a T-Embed (LilyGO T-Embed CC1101)
running **Bruce** firmware. Plug the T-Embed into a machine *you own / are authorised to
test*, run the payload, and it acts as a USB keyboard: opens a terminal, pulls a tiny
script from this repo, and that script pops a `PWNED!` image (or any app/animation you
swap in). It does **not** steal data, persist, or hide. The point is the picture.

Keystroke injection against machines you don't own is illegal in most places. Your box,
your rules.

## One master payload

`payloads/pwn.txt` is the whole thing. It fires three blocks in order - Windows, macOS,
Linux - and only the block matching the host actually does anything; the others send
harmless modifier combos and stray text.

> Run it against a **clean desktop** (no terminal or text field focused), so the
> non-matching blocks' keystrokes land nowhere.

The **Linux block is tuned for labwc** (`Super+Q` launches `foot`, per your rc.xml).
For other desktops, edit that block (comments inside show the GNOME `ALT+F2` and the
generic `CTRL+ALT+T` variants).

### Flow

| Host | How it opens a shell | Then runs |
|------|----------------------|-----------|
| Windows | `Win+R` -> PowerShell | `scripts/pwn.ps1` |
| macOS | Spotlight -> Terminal | `scripts/pwn.sh` |
| Linux (labwc) | `Super+Q` -> foot | `scripts/pwn.sh` |

`pwn.sh` auto-detects macOS vs Linux (`uname`) and opens the image the right way.

## Swap the payload (change the image or the app/animation)

You edit the **scripts**, not the `.txt`. Two knobs at the top of each:

- **Different image:** drop a `.png`/`.jpg` into `assets/`, set `IMG="yourfile.png"`
  (`$IMG` in the `.ps1`).
- **A real app / animation instead:** set `CMD` to any command; when `CMD` is non-empty
  the image is skipped and the command runs. Examples are listed in the files:
  - `CMD="cmatrix"` - green matrix rain in the terminal
  - `CMD="xdg-open https://some.link"` - open a web page / web animation
  - `CMD="aafire -driver slang"` - ascii fire

After editing: `git commit -am "swap payload" && git push`. The target pulls the new
version on the next run (nothing to re-flash on the T-Embed).

Files to edit:
- `scripts/pwn.sh`  - Linux + macOS
- `scripts/pwn.ps1` - Windows

## Files

```
payloads/pwn.txt     the single master BadUSB script
scripts/pwn.sh       Linux/macOS: show IMG, or run CMD
scripts/pwn.ps1      Windows: show IMG, or run CMD
assets/pwned.png     the default image
config.sh            rewrite the GitHub user/repo/branch in every file at once
push-to-tembed.sh    mount the T-Embed SD and copy payloads/ to its /badusb/
```

## Setup

1. **Point at your repo** (ships pointing at `ewanvnk-coder/badusb-pwntest`, branch
   `main`). If anything differs:
   ```sh
   ./config.sh <github-user> <repo> [branch]
   ```
2. **Push to a PUBLIC GitHub repo** (the target fetches over HTTPS, no auth):
   ```sh
   git push -u origin main
   ```
   Check a raw URL loads, e.g.
   `https://raw.githubusercontent.com/ewanvnk-coder/badusb-pwntest/main/assets/pwned.png`.
3. **Load the T-Embed.** Put it in USB mass-storage mode (pick USB in its launcher),
   then: `sudo ./push-to-tembed.sh` (needs root to mount). It copies `payloads/pwn.txt`
   into the card's `/badusb/`.
4. On the T-Embed: Bruce -> **BadUSB** -> `pwn.txt` -> Run.

## Notes

- `DELAY` values are conservative. If a step fires before its window is ready, bump the
  delay before it.
- No network on the target, or GitHub blocked -> nothing pops; the script prints a
  failure line and exits.
- Windows: the one-liner uses `-ExecutionPolicy Bypass` for an in-memory `iex`; a
  locked-down host (Constrained Language Mode, script-block blocking) may still stop it.
  Expected - this is a demo, not an evasion tool.

## Scope

Authorised testing and security education only, on devices you own or have written
permission to test. Swapping `pwned.png` for anything that alters the target turns a
demo into an attack, and that's on you.
