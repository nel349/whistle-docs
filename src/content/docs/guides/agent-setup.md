---
title: Let your agent set it up
description: Paste one prompt into Claude Code or another agent, and it installs and pairs Whistle with you.
---

Your coding agent can do the laptop side for you. Open a session of Claude Code, Antigravity CLI, Codex or any agent that can run commands, inside Herdr, and paste:

```text
Set up Whistle on this laptop so I can use my coding agents from my iPhone. Read https://nel349.github.io/whistle-docs/agent-guide.md and follow it step by step.
```

The agent checks what is installed, installs what is missing, runs `whistle setup`, and opens a pairing code for you to scan.

## What only you can do

- **Sign in to Tailscale**, on the laptop and on the phone. An agent cannot sign in for you.
- **Choose Always on Tailscale** in the relay's setup menu when it opens.
- **Scan the code** with Whistle.

## What the guide tells the agent

The [agent guide](/whistle-docs/agent-guide.md) is plain Markdown, written for agents: the same steps as [Install on the laptop](/whistle-docs/start/install/), plus rules. The main one is that the pairing link is a secret: the agent never prints or repeats it, and the code on your screen is the only place it appears.
