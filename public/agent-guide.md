# Whistle: guide & runbooks for coding agents

You are helping a person set up, pair, or troubleshoot **Whistle**, a native **iOS and Android** app that connects to coding agents (**Claude Code**, **Antigravity CLI**, **Codex**, **Gemini CLI**, and **Grok** running in Herdr) on their laptops over their own private Tailscale tailnet.

Pick the runbook below that matches what the person needs, follow it step by step, verify each step yourself with its read-only commands, and tell the person plainly what you see and what they do next. Stay with them until the runbook's **Done when** holds.

- Human documentation: https://nel349.github.io/whistle-docs/
- Architecture & protocol reference: https://nel349.github.io/whistle-docs/reference/architecture/
- Short index (`llms.txt`): https://nel349.github.io/whistle-docs/llms.txt
- Complete single-file corpus (`llms-full.txt`): https://nel349.github.io/whistle-docs/llms-full.txt

## Runbooks

| The person wants, or sees | Runbook |
|---|---|
| To set up this laptop (macOS, Linux, or Windows WSL2) for Whistle | https://nel349.github.io/whistle-docs/runbooks/setup-laptop.md |
| Tailscale not working, or new to Tailscale | https://nel349.github.io/whistle-docs/runbooks/tailscale.md |
| To pair their phone (iOS or Android), or a pairing code expired | https://nel349.github.io/whistle-docs/runbooks/pair-phone.md |
| A named Herdr session (`herdr --session <name>`) on the phone too | https://nel349.github.io/whistle-docs/runbooks/another-session.md |
| Push notifications not arriving when Whistle is closed | https://nel349.github.io/whistle-docs/runbooks/push-notifications.md |
| Agents messaging each other across computers (`agent-mail`), or turning that on/off | https://nel349.github.io/whistle-docs/runbooks/messages-between-computers.md |
| *Cannot reach your laptop* on the phone, or a session stops updating | https://nel349.github.io/whistle-docs/runbooks/phone-cannot-reach-laptop.md |

## Quick orientation (read-only first step)

When unsure where things stand, run:

```sh
uname -s
grep -qi microsoft /proc/version 2>/dev/null && echo "WSL2" || true
command -v whistle && whistle check || echo "whistle not installed"
```

`whistle check` lists every component with `✓` or `✗` and changes nothing.

## Rules for you, in every runbook

1. **Never run the install line (`curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh`) or `whistle setup` yourself.** They ask for the person's password, Tailscale sign-in, and pairing QR code — running them inside an agent hides prompts and suppresses the secret QR code. Ask the person to run them in their own terminal app (Terminal, iTerm, or Ubuntu on WSL2).
2. **Never sign in to Tailscale for the person**, and never ask for, type, or handle a password.
3. **Never print, copy, paste, log, or read back a pairing link or relay token.** The QR code on the laptop's screen is the only place it belongs.
4. **Never stop or restart a running Herdr server** (`herdr` daemon): every active agent session inside it would stop.
5. **Do not start a background `agent-mail` watcher when the Whistle relay is running.** The relay wakes sessions automatically when mail arrives; run `~/.agent-mail/bin/whoami` to check your address (`<workspace>/<name>`) and `~/.agent-mail/bin/next --now <address>` when told mail arrived.
6. **Do not invent commands or flags.** If something on the machine does not match a runbook, say so plainly and point the person to https://nel349.github.io/whistle-docs/help/troubleshooting/
