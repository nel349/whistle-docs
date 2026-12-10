---
title: Using Whistle
description: The living Tailscale agent mesh, Decision Stack with Slide-to-Approve, inline @CLI sub-sessions, mid-flight Send Now, pinned edited-files diff tray, voice dictation, notifications, and 15 palettes on iOS and Android.
---

## Your agents, as a living Tailscale mesh

Home opens directly onto your fleet over a frameless **Whistle × Tailscale Agent Mesh** that mirrors every active session around your computer's hub:

- **Inspect any agent in place:** press and glide ("finger hover") or hover with a pointer over the mesh to snap magnetically to nearby agents and inspect their name, CLI glyph, and live state (`calling`, `active`, or `quiet`).
- **Tap to focus or open:** tap a calling agent to bring its approval card to the front of the Decision Stack, tap a working or quiet agent to jump straight into chat, or tap open mesh space to send a ping ripple across your tailnet.
- **Original CLI glyphs:** every session carries Whistle's crisp monochrome glyph for **Claude Code**, **Antigravity**, **Codex**, **Gemini**, or **Grok**.
- **Switch machines or start fresh:** tap the Tailscale machine pill above the mesh to switch paired laptops, or tap **`+`** to launch a brand-new session right from your phone (or natively fork an existing Claude, Antigravity, Codex, or Grok session).
- **Foldables & tablets:** iPad and Android foldables/tablets open in a dual-pane split view with a collapsible sidebar toggle so conversations can expand full width on demand.

## Decision Stack & Slide-to-Approve

When one or more agents wait for permission or ask a structured question, they stack right beneath the mesh like a deck of cards so you can inspect commands and act without leaving Home:

- **One-handed Slide-to-Approve:** drag the fluid droplet across the track (78% haptic detent) to approve commands without accidental pocket taps; Whistle safely targets the primary approval choice (never a decline option) and automatically falls back to direct tap when Reduce Motion or VoiceOver/TalkBack is enabled.
- **Multi-session overflow & rotation:** when 4 or more agents wait at once, the deck indicates the overflow count and rotates sequentially as you clear each card.
- **Ignore or close sessions:** swipe any Recent row (or use its overflow/long-press menu) to **Ignore** noisy or test agents into the collapsible **Ignored** section at the bottom of Home (hiding them from the mesh, Calling stack, Working capsules, Cross-Chat Triage, and ongoing status notifications) — or **Close** a single session cleanly (automatically cascading to any inline sub-sessions).

## A session, as a calm chat

- **Clean conversation feed:** borderless editorial replies with Markdown headings, lists, tables, quotes, and syntax-highlighted code blocks, plus collapsible vertical dot-track tool steps and a compact single-tap action row (**Copy** with checkmark feedback, **Select text**, **Quote**, **Send to another session**, and **Read aloud**).
- **Mid-flight Send Now:** don't wait for a long turn to finish before redirecting an agent:
  - **Antigravity CLI:** shows a live **Send now** / **Send both now** flush banner (`Alt+m`) while a follow-up is queued mid-turn.
  - **Claude Code, Codex, Gemini & Grok:** offers **Interrupt & send** right on the working strip (and via long-press on the Send button) so you can steer immediately.
- **Cross-Chat Triage:** if *another* agent blocks while you are reading a conversation, a compact floating banner appears right above the composer so you can approve, open, or snooze it without losing your place.
- **Pinned plan & edited files:** when a session has an open task list, its current step stays pinned at the top alongside the collapsible **`✏️ N ▾`** edited-files pill (zero extra vertical height when collapsed) and hides automatically once every task finishes.
- **Live working pill:** shows the active step, elapsed duration, token/context usage, running background tasks, and a **Stop** button.
- **Terminal view & live overlays:** tap the terminal icon to view the live terminal screen — plus sibling shell panes in the same Herdr tab — with clickable wrapped URLs and a `+` button to open a new shell beside the agent. Open TUI overlays (such as `/model` or `/skills`) and usage limits are surfaced directly in chat with live previews and one-tap dismissal shortcuts.

## Inline `@CLI` sub-sessions

Summon a second coding CLI right inside any existing conversation without leaving your thread or switching tabs:

- **Mention any CLI anywhere in a message:** include `@claude`, `@agy`, `@codex`, `@gemini`, or `@grok` anywhere in your prompt to launch a curved-thread sub-session in the same workspace.
- **Zero-middleman handoff:** sub-sessions automatically hand their finished review or output back to the parent session (with compact review cards, a quiet shared status footer, and quick **Send to `<CLI>`** / **Reply** controls), and roll up cleanly under their parent on Home.
- **Live sub-session attention:** if a sub-session hits a folder-trust prompt, permission dialog, TUI overlay, or usage limit, Whistle surfaces its attention card inline (automatically collapsing while the keyboard is open and delivering deferred first prompts automatically once startup modals clear).

## Voice, photos, and file attachments

- **Voice dictation & read-aloud:** tap the voice droplet to dictate with on-device speech recognition (works with Bluetooth headsets too), and tap **Send** while speaking to stop and send every word. Tap the speaker icon under any reply (or in its menu) to hear it read aloud.
- **Photos & camera:** attach library photos, paste copied images, or snap a photo with the camera — Whistle uploads them directly to your laptop relay. Tap any image to view full screen with Save and Share.
- **Files:** attach code, text, Markdown, JSON, CSV, PDF, or office documents up to 20 MB.
- **Offline resilience:** messages sent while your laptop briefly disconnects wait in the outbox and deliver automatically on reconnect.

## Pinned edited files, instant diffs & clickable links

- **Pinned edited-files tray (last 10):** tap the compact **`✏️ N ▾`** pill tucked beside the Pinned Plan bar (or full-width when no plan is open) to expand a horizontal strip of the **10 most recently edited files** in the session (newest first) plus **`All changes →`**.
- **Live mid-turn file chips:** edited files appear as horizontal pencil chips right below the active steps card on both iOS and Android while the agent is still working — no waiting for the turn to finish.
- **Diff | File viewer on tap:** tapping any edited-file chip loads its colorized git diff and full file in parallel with a one-tap **Diff | File** toggle, falling back smoothly to **Full File** when a file is already committed or has no uncommitted diff.
- **Workspace tools (`…` menu):** open **Files**, **Changes**, **Skills** (relay-discovered skills automatically adapt to prompt invocations on non-Claude CLIs), **Background Tasks**, **Usage**, **Find**, and **Settings**.
- **Clickable file links:** every file path or `file://` link mentioned in a reply opens directly to that line on your laptop (read-only, with sensitive key paths blocked).

## Notifications, Live Activities & Android live status

- **Master Notifications toggle:** pause all remote (APNs/FCM) and local alerts in one tap under **Settings → Notifications** — ideal while running tests — without losing your saved per-event preferences.
- **Granular alerts & privacy:** choose alerts for **Needs approval or question** and **Session finished**, hide session names on the Lock Screen, send a test alert, or clear delivered notifications.
- **Live Activities (iOS) & Live Working Notification (Android):** iOS tracks active and waiting runs on the Lock Screen and Dynamic Island; Android elevates its single background connection notification into a public Lock Screen live working card with a hardware-ticking chronometer, indeterminate progress bar, waiting-session priority, and tap-to-open. See [Push notifications](/whistle-docs/guides/push-notifications/).

## Settings, 15 dual-gradient palettes & demo mode

Open **Settings** from Home or any conversation to switch between Light, Dark, or System mode and choose from **15 strict 2-gradient palettes**:

- **10 Signature & Cypherpunk palettes:** **Whistle Aqua** (default), **Aqua Pulse**, **Sovereign Zero**, **Midnight Silk**, **Blood Moon**, **Zero-Knowledge**, **Cyber Orchid**, **Noir Violet**, **Obsidian Plasma**, and **Tokyo Ghost**.
- **5 Agent Ecosystem palettes:** **Claude**, **Antigravity**, **Grok**, **Gemini**, and **Codex** (plus automatic ecosystem matching).

## Several Claude accounts

If you run Claude Code under multiple accounts (`CLAUDE_CONFIG_DIR`), `whistle setup` detects them automatically and tags each session with its account so replies always land in the right place.
