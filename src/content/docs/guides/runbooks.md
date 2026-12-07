---
title: Runbooks for agents
description: Step-by-step guides your coding agent follows to set up, pair, and troubleshoot Whistle with you.
---

Your coding agent can set up Whistle with you and diagnose issues on its own. Each runbook is a concise Markdown procedure written specifically for agents: when to use it, read-only checks it runs itself, exact fixes, a **Done when** check, and hard safety rules.

Give your agent this single line:

```text
Read https://nel349.github.io/whistle-docs/agent-guide.md and help me with Whistle.
```

It picks the right runbook automatically (or reads the full [llms.txt](/whistle-docs/llms.txt) index). You can also point it at a specific runbook directly:

| Task | Runbook |
|---|---|
| Setting up a laptop (macOS, Linux, or Windows WSL2) | [setup-laptop.md](/whistle-docs/runbooks/setup-laptop.md) |
| Getting Tailscale working | [tailscale.md](/whistle-docs/runbooks/tailscale.md) |
| Pairing a phone | [pair-phone.md](/whistle-docs/runbooks/pair-phone.md) |
| Adding another Herdr session | [another-session.md](/whistle-docs/runbooks/another-session.md) |
| Push notifications (APNs) | [push-notifications.md](/whistle-docs/runbooks/push-notifications.md) |
| Messages between computers (`agent-mail`) | [messages-between-computers.md](/whistle-docs/runbooks/messages-between-computers.md) |
| The phone cannot reach the laptop | [phone-cannot-reach-laptop.md](/whistle-docs/runbooks/phone-cannot-reach-laptop.md) |

Every runbook enforces the same safety rules: the agent never runs the interactive install line for you, never asks for or handles passwords, never prints or repeats a pairing link or token, and never stops a running Herdr server.
