---
title: Using Whistle
description: The living Tailscale agent mesh, Decision Stack with Slide-to-Approve, live chats, voice dictation, files, diffs, notifications, and 15 palettes on iOS and Android.
---

## Your agents, as a living Tailscale mesh

Home opens directly onto your fleet over a frameless **Whistle × Tailscale Agent Mesh** that mirrors every active session around your computer's hub:

- **Inspect any agent in place:** press and glide ("finger hover") or hover with a pointer over the mesh to snap magnetically to nearby agents and inspect their name, CLI glyph, and live state (`calling`, `active`, or `quiet`).
- **Tap to focus or open:** tap a calling agent to bring its approval card to the front of the Decision Stack, tap a working or quiet agent to jump straight into chat, or tap open mesh space to send a ping ripple across your tailnet.
- **Original CLI glyphs:** every session carries Whistle's crisp monochrome glyph for **Claude Code**, **Antigravity**, **Codex**, **Gemini**, or **Grok**.
- **Switch machines or start fresh:** tap the Tailscale machine pill above the mesh to switch paired laptops, or tap **`+`** to launch a brand-new session right from your phone.

## Decision Stack & Slide-to-Approve

When one or more agents wait for permission or ask a structured question, they stack right beneath the mesh so you can inspect commands and act without leaving Home:

- **One-handed Slide-to-Approve:** drag the fluid droplet across the track (78% haptic detent) to approve commands without accidental pocket taps; automatically falls back to direct tap when Reduce Motion or VoiceOver/TalkBack is enabled.
- **Ignore noisy or test agents:** swipe, tap the overflow action, or long-press any agent to tuck it into the collapsible **Ignored** section at the bottom of Home (hiding it from the mesh, Calling stack, Working capsules, Cross-Chat Triage, and ongoing status notifications) and restore it anytime.

## A session, as a calm chat

- **Clean conversation feed:** borderless editorial replies with Markdown headings, lists, tables, quotes, and syntax-highlighted code blocks, plus collapsible vertical dot-track tool steps.
- **Cross-Chat Triage:** if *another* agent blocks while you are reading a conversation, a compact floating banner appears right above the composer so you can approve, open, or snooze it without losing your place.
- **Pinned plan:** when a session has an open task list, its current step stays pinned at the top and hides automatically once every task finishes.
- **Live working pill:** shows the active step, elapsed duration, token/context usage, running background tasks, and a **Stop** button.
- **Terminal view:** tap the terminal icon to view the live terminal screen — plus sibling shell panes in the same Herdr tab — with clickable wrapped URLs and a `+` button to open a new shell beside the agent.

## Voice, photos, and file attachments

- **Voice dictation & read-aloud:** tap the voice droplet to dictate with on-device speech recognition (works with Bluetooth headsets too), and tap **Send** while speaking to stop and send every word. Open any reply's menu to hear it read aloud.
- **Photos & camera:** attach library photos, paste copied images, or snap a photo with the camera — Whistle uploads them directly to your laptop relay.
- **Files:** attach code, text, Markdown, JSON, CSV, PDF, or office documents up to 20 MB.
- **Offline resilience:** messages sent while your laptop briefly disconnects wait in the outbox and deliver automatically on reconnect.

## Files, diffs, and clickable links

Open the conversation's **`…`** menu for **Files**, **Changes**, **Background Tasks**, **Usage**, **Find**, and **Settings**:

- **Files browser:** browse the session's folder, read formatted Markdown, inspect code with line numbers, and preview images or videos.
- **Git changes:** review every modified file with colorized diffs.
- **Clickable file links:** every file path or `file://` link mentioned in a reply opens directly to that line on your laptop (read-only, with sensitive key paths blocked).

## Notifications & Live Activities

- **Master Notifications toggle:** pause all remote (APNs/FCM) and local alerts in one tap under **Settings → Notifications** — ideal while running tests — without losing your saved per-event preferences.
- **Granular alerts & privacy:** choose alerts for **Needs approval or question** and **Session finished**, hide session names on the Lock Screen, send a test alert, or clear delivered notifications.
- **Live Activities (iOS) & Ongoing Status (Android):** track active and waiting runs directly on the Lock Screen and Dynamic Island. See [Push notifications](/whistle-docs/guides/push-notifications/).

## Settings, 15 dual-gradient palettes & demo mode

Open **Settings** from Home or any conversation to switch between Light, Dark, or System mode and choose from **15 strict 2-gradient palettes**:

- **10 Signature & Cypherpunk palettes:** **Whistle Aqua** (default), **Aqua Pulse**, **Sovereign Zero**, **Midnight Silk**, **Blood Moon**, **Zero-Knowledge**, **Cyber Orchid**, **Noir Violet**, **Obsidian Plasma**, and **Tokyo Ghost**.
- **5 Agent Ecosystem palettes:** **Claude**, **Antigravity**, **Grok**, **Gemini**, and **Codex** (plus automatic ecosystem matching).

## Several Claude accounts

If you run Claude Code under multiple accounts (`CLAUDE_CONFIG_DIR`), `whistle setup` detects them automatically and tags each session with its account so replies always land in the right place.
