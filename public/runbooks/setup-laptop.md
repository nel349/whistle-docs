# Runbook: set up a laptop for Whistle

**When to use:** the person wants their coding agents on their iPhone, and this laptop has not been set up, or `whistle check` shows something missing.

**What you need to know:** one install line does everything: the `whistle` command, Herdr, the relay, Tailscale, messages between computers, and the pairing code. It asks the person for their password, a Tailscale sign-in and one confirmation, so the person runs it in their own terminal, not you. Supported: macOS, Linux, and Windows inside WSL2 (Ubuntu).

## Check (read only, you can run these)

1. `command -v whistle && whistle check`: lists every piece, each with ✓ or ✗. Changes nothing.
2. If `whistle` is missing: `herdr --version`, and the Tailscale checks in the Tailscale runbook.

## Fix

1. Tell the person the Tailscale steps that are theirs: signing in when the line asks, and turning on MagicDNS and HTTPS certificates once at https://login.tailscale.com/admin/dns. New to Tailscale: follow https://nel349.github.io/whistle-docs/runbooks/tailscale.md with them.
2. Ask them to open their own terminal app (Terminal or iTerm on a Mac, not a terminal inside you or your editor) and run:
   `curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh`
3. If it ends with lines marked ✗, read them back one line each, help with each, then the same line runs again. What is already right is left alone.

## Done when

`whistle check` shows only ✓, and the line ended with a pairing code. Then: https://nel349.github.io/whistle-docs/runbooks/pair-phone.md

## Rules

- Never run the install line yourself: its questions would be hidden inside your tool. Run by you, it asks nothing and only reports.
- Never ask for, type or handle the person's password.
