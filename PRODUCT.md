# Whistle Documentation — Product Context

## Product
Whistle is a native iOS (Liquid Glass) and Android (Material 3 Expressive) companion for steering terminal coding agents (**Claude Code, Antigravity CLI, Codex, Gemini, and Grok** running in Herdr) on a developer's own macOS, Linux, or Windows (WSL2) computer.

## Audience
1. **Developers** who run long-running coding agents on their laptop and want to monitor their fleet on a living Tailscale mesh, slide-to-approve tool calls, answer structured questions, review diffs/files, dictate follow-ups, and receive push alerts from iPhone or Android — without uploading code or transcripts to a cloud IDE.
2. **AI coding agents** (Claude Code, Antigravity CLI, Codex, Gemini CLI, Grok) instructed by a user to inspect, install, pair, or troubleshoot Whistle on the user's machine.

## Primary jobs to be done
- Understand in 5 seconds what Whistle does and why it stays private (local laptop + Tailscale + `herdr-e2ee-v2`).
- Copy either the 1-line laptop installer or the 1-line agent setup prompt immediately.
- Give coding agents rock-solid, unambiguous Markdown runbooks (`agent-guide.md`, `llms.txt`, `llms-full.txt`, `runbooks/*.md`) with strict safety boundaries (never print pairing secrets, never touch passwords, never restart Herdr).
- Provide an authoritative Architecture & Protocol Reference (`reference/architecture/`) for contributors, security reviewers, and AI agents.

## Surface modes
- **Landing page (`index.astro`):** Persuade + instant technical utility in Whistle's current concentric Liquid Glass / Whistle Aqua brand.
- **Docs & Reference (`start/`, `guides/`, `reference/`, `help/`):** Read — calm, high-contrast documentation framed by Whistle's monochrome Mesh Lattice mark and Whistle Aqua palette.
