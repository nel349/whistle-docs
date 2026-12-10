---
title: What you need
description: The pieces Whistle uses, on the laptop and on iOS or Android.
---

Whistle is a native **iOS (Liquid Glass)** and **Android (Material 3 Expressive)** app that talks to a lightweight background relay on your laptop (`herdr-mobile-relay`). The two meet over your own private Tailscale tailnet, and everything between them is encrypted end to end.

## On the laptop

- **macOS, Linux, or Windows 10/11 with WSL2.** On Windows, everything runs inside Ubuntu on WSL2: see [Windows (WSL2)](/whistle-docs/guides/windows/).
- **[Herdr](https://herdr.dev) 0.7.5 or newer**, the terminal multiplexer your agents run in. Whistle discovers and controls sessions inside Herdr.
- **A coding agent in Herdr:** **Claude Code**, **Antigravity CLI** (`agy`), **Codex**, **Gemini CLI**, or **Grok**. Multiple Claude accounts (`CLAUDE_CONFIG_DIR`) are supported automatically.
- **[Tailscale](https://tailscale.com)**, signed in, with MagicDNS and HTTPS Certificates turned on in the Tailscale admin console.
- **The relay** (`herdr-mobile-relay` `0.25.8-rc.20` or newer), installed as a Herdr plugin. [Install on the laptop](/whistle-docs/start/install/) sets all of this up in one line.

## On your phone or tablet

- **iPhone / iPad:** **iOS 17 or newer** (with Liquid Glass on iOS 26+ and iPad split view).
- **Android:** **Android 9 (API 28) or newer**, with adaptive single-pane and foldable/tablet dual-pane layouts.
- **Tailscale**, signed in to the same Tailscale account as your laptop.
- **The Whistle app.** Want to preview Whistle before setting up your laptop? Tap **Try interactive demo** on first launch (or anytime under **Settings → Setup & Help**).

## What it costs

Whistle, the open-source relay, Herdr, and Tailscale's personal plan are all free.
