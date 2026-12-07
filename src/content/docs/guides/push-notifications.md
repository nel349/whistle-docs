---
title: Push notifications
description: Get alerted when an agent needs approval, asks a question, or finishes — even when Whistle is closed.
---

:::tip[Let your coding agent verify push notifications]
Paste into your agent: `Read https://nel349.github.io/whistle-docs/runbooks/push-notifications.md and check if remote APNs push is working on this machine.`
:::

Whistle keeps you in the loop without having to babysit your screen.

## Two layers of alerts

1. **Local notifications** fire directly on your iPhone from live status transitions while Whistle is connected.
2. **Remote APNs notifications** deliver alerts through Apple Push Notification service (APNs) even when Whistle is backgrounded or completely closed. Tapping a notification opens straight into that exact session.

## Enabled automatically by `whistle setup`

When you run `whistle setup` (or the one-line installer) with `herdr-mobile-relay` `0.25.8-rc.12` or newer:

1. Setup configures `WHISTLE_APNS_GATEWAY='https://whistle-apns-gateway.vercel.app'` in your relay's `relay.env`.
2. On your iPhone, allow notifications when Whistle asks (or enable them anytime under **iOS Settings → Notifications → Whistle**).
3. The next time Whistle connects to your laptop, it registers its Apple APNs device token with your own laptop relay (`apns_tokens.json`).
4. When a session asks for permission, asks a question, or finishes a turn, your laptop sends a minimal alert payload — session title, generic prompt (such as *"Needs your approval"*), and pane identifier — through the stateless gateway to Apple APNs.

## Privacy: what leaves your laptop

- **Never sent:** code, file contents, terminal output, prompts, or conversation transcripts.
- **Zero storage on the gateway:** `whistle-apns-gateway` holds only Whistle's Apple APNs signing key. It does not store device tokens, user accounts, or message history, and enforces strict per-token and per-IP rate limits.

See the full [Privacy Policy](/whistle-docs/help/privacy/).

## Opting out

If you prefer local-only alerts and never want your laptop to contact the APNs gateway, pass `WHISTLE_APNS_GATEWAY=off` when running setup:

```sh
WHISTLE_APNS_GATEWAY=off whistle setup
```

To turn it off on an already-configured laptop, remove the `WHISTLE_APNS_GATEWAY=` line from `~/.config/herdr/plugins/config/herdr-mobile-relay.events/relay.env` and restart the relay service.

## Self-hosting the APNs gateway

If you build Whistle under your own Apple Developer team, you can run your own stateless gateway (Go binary, Docker, Fly.io, or Vercel) with your own Apple APNs `.p8` key and point your relay at it via `WHISTLE_APNS_GATEWAY` and optional `WHISTLE_APNS_GATEWAY_TOKEN`.

## Troubleshooting push alerts

Need an agent to verify your push setup? Point it at the [push notifications runbook](/whistle-docs/runbooks/push-notifications.md).
