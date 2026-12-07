# Runbook: set up a laptop for Whistle

**When to use:** the person wants their coding agents on their iPhone, and this laptop has not been set up, or `whistle check` shows something missing.

**What you need to know:** one install line installs and configures everything: the `whistle` command (verified against `SHA256SUMS`), Herdr, `herdr-mobile-relay` (0.25.8-rc.12 or newer), Tailscale, Claude Code and Antigravity CLI hooks/status lines, remote push notifications (`WHISTLE_APNS_GATEWAY`), `agent-mail`, and the pairing QR code. Because it may ask for the person's login password, a Tailscale sign-in, and one confirmation, the person runs it in their own terminal app — not you. Supported: macOS, Linux, and Windows inside WSL2 (Ubuntu).

## Check (read only, you can run these)

1. Detect the platform:
   `uname -s && (grep -qi microsoft /proc/version 2>/dev/null && echo "WSL2" || true)`
2. If `whistle` is installed, run `whistle check` (lists every piece with `✓` or `✗` and changes nothing).
3. If `whistle` is not installed yet, check prerequisites:
   - `command -v curl git jq herdr`
   - On **WSL2**: check `cat /etc/wsl.conf 2>/dev/null || true` (needs `systemd=true` under `[boot]`) and `systemctl --user show-environment >/dev/null 2>&1 && echo "systemd ok" || echo "systemd off"`.
   - Tailscale checks in https://nel349.github.io/whistle-docs/runbooks/tailscale.md.

## Fix

1. **Windows (WSL2) prerequisite check:** if on Windows/WSL2 and `jq` is missing or `systemd` is off, walk the person through https://nel349.github.io/whistle-docs/guides/windows/ first (never overwrite `/etc/wsl.conf`, only append `[boot]\nsystemd=true` if missing; install `curl git jq`; enable mirrored networking on Windows 11 with Tailscale for Windows).
2. **Tell the person the Tailscale steps that are theirs:** signing in when prompted, and turning on MagicDNS and HTTPS Certificates once at https://login.tailscale.com/admin/dns. If they are new to Tailscale, follow https://nel349.github.io/whistle-docs/runbooks/tailscale.md with them.
3. **Ask the person to open their own terminal app** (Terminal or iTerm on macOS, their Linux terminal, or Ubuntu on WSL2 — not inside you or an editor terminal) and run:
   ```sh
   curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh
   ```
   *(If they want to opt out of remote push notifications, they can prefix `WHISTLE_APNS_GATEWAY=off`.)*
4. If the command finishes with any `✗` lines, read them back one line each, help resolve each one, and have them run `whistle setup --pair` (or the same install line) again. Everything already configured is left untouched.
5. On a fresh Linux/WSL2 shell where `~/.local/bin` is not yet on `PATH`, tell them to open a new terminal tab or run `export PATH="$HOME/.local/bin:$PATH"`.

## Done when

`whistle check` shows only `✓`, and the install line ended by showing the QR pairing code. Next: https://nel349.github.io/whistle-docs/runbooks/pair-phone.md

## Rules

- Never run the install line (`curl ... install.sh | sh`) or `whistle setup` yourself: prompts would be hidden inside your tool, and the secret pairing QR code is suppressed when run by an agent.
- Never ask for, type, or handle the person's password.
- Never stop or restart a running Herdr server.
