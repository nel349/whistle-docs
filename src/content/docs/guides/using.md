---
title: Using Whistle
description: Your inbox, live chats, approvals, voice dictation, files, diffs, push alerts, and starting new sessions from your iPhone.
---

## Your agents, as an inbox

Sessions are ordered so what needs your attention always rises to the top: **Waiting on you** first, then **Working**, then **Ready**, and recently **Ended** sessions below. A waiting session previews what it is asking right in the list.

Tap the title at the top of the inbox to switch between paired laptops and named Herdr sessions, or tap **`+`** to **start a brand-new session** right from your phone — pick a folder (or create one), name the tab, pick the agent (Claude Code or Antigravity CLI), and send your first prompt.

## A session, as a chat

- **Clean conversation feed:** your messages and the agent's Markdown replies (including headings, lists, tables, quotes, and syntax-highlighted code blocks), with tool steps neatly folded into expandable rows and user interrupts shown as quiet dividers.
- **Pinned plan:** when a session has an open task list, its current step stays pinned at the top and automatically hides once all tasks finish.
- **Live working pill:** shows the exact step in progress, elapsed time, token/context usage, running background tasks, and a **Stop** button while working.
- **Terminal view:** tap the terminal icon to view the live terminal screen — plus any sibling shell panes in the same Herdr tab — with clickable wrapped URLs and a `+` button to open a new shell beside the agent.

## Approving commands & answering questions

When an agent asks permission to run a command or presents a structured question (including multi-step runs and option previews), Whistle replaces the composer with a focused answer card:

- Long commands scroll cleanly inside the card so the choices stay in view.
- Dangerous approvals ask for a quick confirm before sending **Allow**.
- Freeform answers fold the card above the keyboard so you can see what you're typing.

## Voice, photos, and file attachments

- **Voice dictation & read-aloud:** tap the microphone to dictate using Apple's on-device speech recognition (works with Bluetooth headphones too), and tap **Send** while speaking to stop and send every word. Tap any reply's menu to hear it read aloud.
- **Photos & camera:** attach library photos, paste copied images, or snap a photo with the camera — Whistle uploads them directly to your own laptop relay.
- **Files:** attach code, text, Markdown, JSON, CSV, PDF, or office documents up to 20 MB from the iOS Files picker.
- **Offline resilience:** messages sent while your laptop briefly disconnects wait in the outbox and deliver once reconnected without ever typing twice.

## Files, diffs, and clickable links

Open the conversation's **`…`** menu to access **Files**, **Changes**, **Background Tasks**, **Usage**, **Find**, and **Settings**:

- **Files browser:** browse the session's folder, read Markdown as formatted documents, inspect code with line numbers, and view images or videos.
- **Git changes:** review every modified file with colorized diffs.
- **Clickable file links:** every file path or `file://` link mentioned in an agent's reply opens directly to the referenced line on your laptop (read-only, with sensitive key directories blocked).

## Push notifications & Lock Screen Live Activities

- **Live Activities:** active and waiting sessions appear on your Lock Screen and Dynamic Island; tapping a card jumps straight into that conversation.
- **Remote push alerts:** get notified when a session needs approval, asks a question, or finishes — even when Whistle is closed. See [Push notifications](/whistle-docs/guides/push-notifications/).

## Settings, themes & demo mode

Open **Settings** from the inbox or any conversation's **`…`** menu to choose a color palette (**Whistle**, **Claude**, **Grok**, **Gemini**, or **Codex**, light or dark), toggle the pinned plan, inspect open-source licences, share a scrubbed diagnostic log, or launch **Try interactive demo**.

## Several Claude accounts

If you run Claude Code under multiple accounts (`CLAUDE_CONFIG_DIR`), `whistle setup` detects them automatically and tags each session with its account so replies always land in the right place.
