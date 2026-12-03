---
title: The whistle command
description: Every subcommand, and where it keeps its files.
---

| Command | What it does |
|---|---|
| `whistle setup` | Installs Herdr and the relay if they are missing, installs Tailscale and waits while you sign in, starts the relay on Tailscale, and fixes what it safely can, then says what it found and changed. Safe to run again. |
| `whistle setup --pair` | The same, then shows the phone's pairing code for your main Herdr. The install line runs this. |
| `whistle check` | Only looks: says what is missing, changes nothing. |
| `whistle mail [on\|off]` | Whether agents here can message your other computers ([Messages between your computers](/whistle-docs/guides/messages/)). On by default. |
| `whistle pair [session]` | Gives a Herdr session its own relay and shows its pairing code. Run it from a pane inside that session, or name the session. |
| `whistle update` | Installs the latest version of the command. |
| `whistle version` | The version installed. |

## Where it lives

- The command: `~/.local/bin/whistle`, a link to the real one.
- Its files: `~/.local/share/whistle` (set `WHISTLE_HOME` to change it at install).
- Relays made by `whistle pair`: `~/.config/whistle/relays/<session>`.

## What `whistle setup` touches

- Claude's status line, in each Claude account's settings, so the phone can show how full a session is. A status line of your own is left alone.
- Herdr's agent detection rules, reloaded into every running Herdr session without stopping it.

## Installing again, or removing it

The install line is also the update, and runs `whistle setup --pair` after it. It checks every file against its published checksum and replaces nothing if one does not match. `whistle update` updates the command only.

```sh
curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh
```

To remove the command, delete `~/.local/bin/whistle` and `~/.local/share/whistle`.
