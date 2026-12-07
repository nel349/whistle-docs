# Runbook: pair a phone

**When to use:** the laptop is set up and the person wants Whistle on their iPhone to show its sessions, or a pairing code expired or was refused.

**What you need to know:** a pairing code is a QR code drawn on the laptop's screen. It works once, for one phone, within 10 minutes. It carries a secret: it belongs only on the laptop's screen.

## Check (read only)

1. `whistle check` shows the main Herdr session has its relay.
2. The phone passes the Tailscale checks (https://nel349.github.io/whistle-docs/runbooks/tailscale.md, check 4).

## Fix

1. For the main Herdr session, ask the person to run `whistle setup --pair` in their own terminal, which ends by drawing a fresh QR code. For a named Herdr session: https://nel349.github.io/whistle-docs/runbooks/another-session.md
2. On the iPhone:
   - First launch opens Whistle's guided onboarding (**Pair with your laptop** — or **Try interactive demo** if they just want to preview the app first).
   - If already paired with another machine, tap the computer switcher at the top of the session list → **Add another**.
   - Point the camera at the QR code (if camera access is denied, tap **Paste a code instead**).

## Done when

Whistle shows the laptop's name and its sessions.

## Rules

- Never print, copy, paste, log, or read back the pairing link or any relay token. If a command prints the link, do not repeat it, and do not put it in a message or file.
