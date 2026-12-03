---
title: Add another Herdr session
description: Give a second Herdr session its own relay and pair it with one command.
---

The relay installed as a Herdr plugin watches your main Herdr session. Sessions you start by name, such as `herdr --session work`, each need a relay of their own. One command makes it and shows its pairing code.

## From a pane inside that session

Open any pane in the Herdr session you want on the phone, and run:

```sh
whistle pair
```

It reads which Herdr session it is in, and which Claude account the pane uses (from `CLAUDE_CONFIG_DIR`, or `~/.claude`). Then it:

1. gives that session its own relay, with its own folder, ports and key, under `~/.config/whistle/relays/<session>`;
2. starts it as a background service that comes back after a restart;
3. publishes it on your tailnet, on a port no other Tailscale rule uses;
4. shows a one-use pairing code on the laptop's screen.

## From anywhere else

Name the session:

```sh
whistle pair work
```

## On the phone

In Whistle, open the session switcher, tap **Add another**, and scan the code. The new session's agents join the others in your inbox.

Running `whistle pair` again is safe: it keeps the settings it already made and shows a fresh code.

:::note
On macOS the code opens as a picture on the screen. On Linux and WSL2, `whistle pair` runs the relay as a systemd user service and draws the code in the terminal; on WSL2, turn systemd on first ([Windows (WSL2)](/whistle-docs/guides/windows/)).
:::
