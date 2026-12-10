---
title: How it works
description: The relay, the tailnet, end-to-end encryption, 5 CLI dialects, and stateless push notifications on iOS and Android.
---

## Three core parts

- **Herdr** runs your coding agents (**Claude Code**, **Antigravity CLI**, **Codex**, **Gemini CLI**, **Grok**, and sibling shells) in terminal panes and tracks whether each one is working, waiting on you, or ready.
- **The relay**, [herdr-mobile-relay](https://github.com/nel349/herdr-mobile-relay), runs locally in the background on your laptop. It watches Herdr, reads each agent's structured conversation log, streams updates to your phone, types your replies and mid-flight interrupts/flushes into the right pane, and answers permission prompts and structured questions.
- **Whistle**, on **iOS** and **Android**, renders the living Tailscale mesh, Slide-to-Approve Decision Stack, inline `@CLI` sub-sessions, pinned edited-files diff tray, files/diffs, and Lock Screen Live Activities / ongoing live status, and sends your replies back.

## The connection

The relay publishes itself on your private Tailscale tailnet with an HTTPS address that only your own devices can reach. Nothing is opened to the public internet.

On top of Tailscale's WireGuard tunnel, Whistle and the relay encrypt every frame end to end (`herdr-e2ee-v2`, built on Apple's CryptoKit on iOS and JCA/Keystore on Android) using a key exchanged once via the pairing QR code. After pairing, the phone stores its device credential exclusively in hardware-backed storage (**iOS Keychain** or **Android Keystore**).

## Push notifications (optional & stateless)

When remote push notifications are enabled (on by default via `whistle setup`; opt out with `WHISTLE_APNS_GATEWAY=off` or pause anytime with the in-app **Master Notifications toggle**):

- Your phone registers its push token (APNs on iOS, FCM on Android when configured) directly with **your own laptop relay**.
- When an agent needs approval, asks a question, or finishes, your laptop posts only a minimal alert (session title, generic action text, and pane ID — never code or transcripts) to the stateless gateway (`https://whistle-apns-gateway.vercel.app` for iOS APNs).
- The gateway stores **zero** tokens, messages, or user accounts.

## What stays on your laptop

Your source code, conversation logs, photos/attachments, and agent accounts stay strictly on your own laptop. Whistle caches recent conversation history locally on your phone for fast opens and offline draft safety.

## Open-source licences

- `herdr-mobile-relay` is open source under **GNU AGPL-3.0**, a fork of [0cv/herdr-mobile-relay](https://github.com/0cv/herdr-mobile-relay).
- [Herdr](https://herdr.dev) is licensed under **Apache-2.0**.
