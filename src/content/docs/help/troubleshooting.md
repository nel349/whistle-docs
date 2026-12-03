---
title: Troubleshooting
description: What you see, why, and what to do.
---

Start with `whistle check`. It looks at every piece the phone needs and says what is missing, without changing anything.

| What you see | Why | What to do |
|---|---|---|
| *Cannot reach your laptop* | The phone is off the tailnet, or the laptop is asleep or offline | Turn Tailscale on, on both; wake the laptop |
| The code is not accepted | A code works once, within 10 minutes | Run `whistle setup --pair` and scan the fresh code |
| *The relay did not accept this device* | The device was removed, or the code was used or expired | Show a fresh code and scan it |
| A session is listed but its conversation does not open | Its Claude account's folder is not known to the relay | Run `whistle setup` again; it finds new accounts |
| Older messages take a moment the first time | The relay prepares a long session's history once | Wait, or keep reading; it fills in above |
| Sessions from a named Herdr session are missing | Each Herdr session needs its own relay | [Add another Herdr session](/whistle-docs/guides/another-session/) |
| `whistle: command not found` | `~/.local/bin` is not on your PATH | Add it to your PATH, or run `~/.local/bin/whistle` |

## On Windows (WSL2)

| What you see | Why | What to do |
|---|---|---|
| `systemctl --user` fails | systemd is off | Turn it on in `/etc/wsl.conf`, then `wsl --shutdown` |
| Tailscale cannot reach the relay | Windows Tailscale without mirrored networking | Turn on mirrored networking, or install Tailscale inside Ubuntu |
| `tailscale serve` says permission denied | Tailscale inside Ubuntu, operator not set | `sudo tailscale set --operator=$USER` once |
| *Cannot reach your laptop* after closing the terminal | WSL2 stopped | Reopen Ubuntu, or run `sudo loginctl enable-linger $USER` once |

Still stuck? Open an issue on [this site's repository](https://github.com/nel349/whistle-docs/issues). Never paste a pairing link or relay token into an issue.
