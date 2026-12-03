---
title: Runbooks for agents
description: Step-by-step guides your coding agent follows to set up, pair and fix Whistle with you.
---

Your coding agent can set up Whistle with you, and fix it when something is off. Each runbook is a short guide written for agents: when to use it, what to check (read-only commands it runs itself), what to fix, when it is done, and its rules. The agent stays with you until it is done.

Give your agent this line:

```text
Read https://nel349.github.io/whistle-docs/agent-guide.md and help me with Whistle.
```

It picks the runbook that matches. You can also point it at one directly:

| For | Runbook |
|---|---|
| Setting up a laptop | [setup-laptop.md](/whistle-docs/runbooks/setup-laptop.md) |
| Getting Tailscale working | [tailscale.md](/whistle-docs/runbooks/tailscale.md) |
| Pairing a phone | [pair-phone.md](/whistle-docs/runbooks/pair-phone.md) |
| Adding another Herdr session | [another-session.md](/whistle-docs/runbooks/another-session.md) |
| Messages between computers | [messages-between-computers.md](/whistle-docs/runbooks/messages-between-computers.md) |
| The phone cannot reach the laptop | [phone-cannot-reach-laptop.md](/whistle-docs/runbooks/phone-cannot-reach-laptop.md) |

Every runbook keeps the same rules: the agent never runs the install line for you (it asks you questions only you can answer), never handles your passwords, never repeats a pairing link, and never stops your Herdr.
