---
title: How it works
description: The relay, the tailnet, end-to-end encryption, and stateless push notifications.
---

## Three core parts

- **Herdr** runs your coding agents (Claude Code, Antigravity CLI, and sibling shells) in terminal panes and tracks whether each one is working, waiting on you, or ready.
- **The relay**, [herdr-mobile-relay](https://github.com/nel349/herdr-mobile-relay), runs locally in the background on your laptop. It watches Herdr, reads each agent's structured conversation log, streams updates to your phone, types your replies into the right pane, and answers permission prompts and structured questions.
- **Whistle**, on your iPhone, renders conversations, files, diffs, Live Activities, and answer cards, and sends your replies back.

## The connection

The relay publishes itself on your private Tailscale tailnet with an HTTPS address that only your own devices can reach. Nothing is opened to the public internet.

On top of Tailscale's WireGuard tunnel, Whistle and the relay encrypt every frame end to end (`herdr-e2ee-v2`, built on Apple's CryptoKit) using a key exchanged once via the pairing QR code. After pairing, the phone stores its device credential exclusively in the iPhone Keychain.

## Push notifications (optional & stateless)

When remote push notifications are enabled (on by default via `whistle setup`; opt out with `WHISTLE_APNS_GATEWAY=off`):

- Your iPhone registers its Apple APNs device token directly with **your own laptop relay**.
- When an agent needs approval, asks a question, or finishes, your laptop posts only a minimal alert (session title, generic action text, and pane ID — never code or transcripts) to the stateless APNs gateway (`https://whistle-apns-gateway.vercel.app`), which signs an Apple ES256 provider JWT and forwards it to Apple APNs.
- The gateway stores **zero** tokens, messages, or user accounts.

## What stays on your laptop

Your source code, conversation logs, photos/attachments, and agent accounts stay strictly on your own laptop. Whistle caches recent conversation history locally on your iPhone for fast opens and offline draft safety.

## Open-source licences

- `herdr-mobile-relay` is open source under **GNU AGPL-3.0**, a fork of [0cv/herdr-mobile-relay](https://github.com/0cv/herdr-mobile-relay).
- [Herdr](https://herdr.dev) is licensed under **Apache-2.0**.
