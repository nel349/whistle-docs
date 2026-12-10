---
title: Let your agent set it up
description: Paste one prompt into Claude Code, Antigravity CLI, Codex, Gemini CLI, or Grok, and it walks through setup, pairing, and troubleshooting with you.
---

Your coding agent can check your laptop, spot what is missing, and walk you through every step. Open **Claude Code**, **Antigravity CLI**, **Codex**, **Gemini CLI**, **Grok**, or any agent with shell access and paste:

```text
Set up Whistle on this laptop so I can use my coding agents from my phone. Read https://nel349.github.io/whistle-docs/agent-guide.md and follow it step by step.
```

The agent detects your OS (macOS, Linux, or Windows WSL2), checks Herdr, the relay, and Tailscale with read-only commands, walks you through any Tailscale or WSL2 prerequisite steps, gives you the [one install line](/whistle-docs/start/install/) to run in your own terminal, and verifies everything with `whistle check` afterward.

## What only you do

- **Sign in to Tailscale** on your laptop and your phone (iOS or Android), and enable HTTPS Certificates once in the Tailscale admin console.
- **Run the install line** in your own terminal app (Terminal, iTerm, or Ubuntu on WSL2) so passwords, confirmations, and the pairing QR code stay private on your screen.
- **Scan the QR code** with Whistle on your phone.

## How the agent docs are structured

- **[agent-guide.md](/whistle-docs/agent-guide.md)** — plain Markdown entry point with safety rules and a table of 7 task-specific [runbooks](/whistle-docs/guides/runbooks/) (setup, Tailscale, pairing, extra Herdr sessions, push notifications, `agent-mail`, and unreachable-laptop recovery).
- **[llms.txt](/whistle-docs/llms.txt)** — complete Markdown index of all runbooks and documentation pages.
- Every page on this site advertises both links in `<head>` via `<link rel="alternate">` so agents reading any URL discover them automatically.
