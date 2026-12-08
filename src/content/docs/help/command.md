---
title: The whistle command
description: Every subcommand, environment option, and file location.
---

| Command | What it does |
|---|---|
| `whistle setup` | First updates the `whistle` scripts themselves, as `whistle update` does (if the download fails, it says why and uses the installed copy). Then installs or updates Herdr, `herdr-mobile-relay` (`0.25.8-rc.16`+), Tailscale, agent hooks/status lines, remote push gateway, and `agent-mail`, and starts the relay on Tailscale. Safe to re-run anytime. |
| `whistle setup --pair` | Runs `whistle setup`, then draws a fresh one-use QR pairing code for your main Herdr session. The one-line installer runs this. |
| `whistle check` | Read-only check: reports every component with `✓` or `✗` without changing anything. |
| `whistle pair [session]` | Gives a named Herdr session its own relay and shows its pairing QR code. Run inside that session's pane or pass the session name. |
| `whistle mail [on\|off]` | Shows status or turns [messages between your computers](/whistle-docs/guides/messages/) on or off. On by default. |
| `whistle update` | Downloads and verifies the latest `whistle` scripts against `SHA256SUMS`, without running setup. |
| `whistle version` | Prints the installed `whistle` version. |

## Environment options

| Variable | Default | Purpose |
|---|---|---|
| `WHISTLE_APNS_GATEWAY` | `https://whistle-apns-gateway.vercel.app` | Stateless APNs push gateway URL written to `relay.env`. Set to `off` to opt out of remote push notifications, or point to your own self-hosted gateway. |
| `WHISTLE_APNS_GATEWAY_TOKEN` | *(unset)* | Optional Bearer token if using a private/self-hosted APNs gateway. |
| `WHISTLE_HOME` | `~/.local/share/whistle` | Where the `whistle` scripts are installed. |
| `WHISTLE_INSTALL_ONLY` | *(unset)* | Set to `1` when running `install.sh` to install/update `whistle` without running `whistle setup --pair`. |

## Where files live

- Command symlink: `~/.local/bin/whistle`
- Scripts: `~/.local/share/whistle`
- Default relay config: `~/.config/herdr/plugins/config/herdr-mobile-relay.events/relay.env`
- Extra Herdr session relays (`whistle pair`): `~/.config/whistle/relays/<session>/relay.env`
- Setup log (owner-readable only, `0600`): `~/.local/state/whistle/setup.log`

## What `whistle setup` touches

- **Claude Code:** Herdr's integration hook, Whistle's `session-sync` hook (keeps rotated session UUIDs attached to live transcripts), and Whistle's status line (existing custom status lines are left untouched).
- **Antigravity CLI:** Herdr's integration hook and Whistle's stacked status line.
- **Herdr:** reloads local agent-detection rules into every running Herdr session without restarting it.
- **Skills:** syncs shared skills (including `agent-mail`) across `~/.claude/skills` and `~/.agents/skills`.

## Updating or removing

Running the one-line installer again updates `whistle` (verifying every file against `SHA256SUMS`) and re-runs `whistle setup --pair`:

```sh
curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh
```

To remove the command, delete `~/.local/bin/whistle` and `~/.local/share/whistle`.
