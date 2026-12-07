---
title: Troubleshooting
description: What you see, why it happens, and how to fix it.
---

:::tip[Let your coding agent diagnose this machine]
Paste into your agent: `Read https://nel349.github.io/whistle-docs/agent-guide.md and diagnose why Whistle isn't working on this laptop.`
:::

Start with `whistle check`. It inspects every component without changing anything — or paste the [agent troubleshooting prompt](/whistle-docs/guides/runbooks/) into your coding agent so it diagnoses the machine with you.

| What you see | Why | What to do |
|---|---|---|
| *Cannot reach your laptop* | Phone or laptop is off Tailscale, or the laptop is asleep | Turn Tailscale on on both devices and wake the laptop |
| Pairing code is not accepted | A QR code works once, within 10 minutes | Run `whistle setup --pair` and scan the fresh code |
| *The relay did not accept this device* | The device was removed, or the code expired/was reused | Show a fresh code and scan it again |
| No push notifications when Whistle is closed | Notifications disabled on iPhone, or relay older than `0.25.8-rc.12` / missing `WHISTLE_APNS_GATEWAY` | Allow notifications in **iOS Settings → Notifications → Whistle**, run `whistle setup` on the laptop, and reopen Whistle once while connected ([Push notifications](/whistle-docs/guides/push-notifications/)) |
| A session is listed but its conversation does not open | Its Claude account folder (`CLAUDE_CONFIG_DIR`) wasn't registered yet | Run `whistle setup` again; it detects all accounts |
| Older messages take a moment the first time | The relay indexes a long session's history once | Wait a moment or keep reading; older pages fill in above |
| Named Herdr session (`herdr --session work`) is missing | Each named Herdr session needs its own relay | Run `whistle pair work` ([Add another Herdr session](/whistle-docs/guides/another-session/)) |
| `whistle: command not found` | `~/.local/bin` is not on your `PATH` | Open a new terminal tab, add `~/.local/bin` to `PATH`, or run `~/.local/bin/whistle` |

## On Windows (WSL2)

| What you see | Why | What to do |
|---|---|---|
| `systemctl --user` fails | `systemd` is off in WSL2 | Append `[boot]\nsystemd=true` to `/etc/wsl.conf` (don't overwrite the file), then run `wsl --shutdown` in PowerShell |
| Tailscale cannot reach the relay | Windows Tailscale without mirrored networking | Turn on `networkingMode=mirrored` in `%USERPROFILE%\.wslconfig`, or install Tailscale inside Ubuntu |
| `tailscale serve` says permission denied | Tailscale inside Ubuntu without operator set | Run `sudo tailscale set --operator=$USER` once |
| *Cannot reach your laptop* after closing Ubuntu | Windows stopped idle WSL2 | Reopen Ubuntu (`wsl`), and run `sudo loginctl enable-linger $USER` once |

Still stuck? Open an issue on [this site's repository](https://github.com/nel349/whistle-docs/issues). Never paste a pairing link, relay token, or APNs device token into an issue.
