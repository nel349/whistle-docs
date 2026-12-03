---
title: What you need
description: The pieces Whistle uses, on the laptop and on the phone.
---

Whistle is an iPhone app. It talks to a small program on your laptop, the relay, which watches your coding agents. The two meet over your own private network, Tailscale, and everything between them is encrypted end to end.

## On the laptop

- **macOS, Linux, or Windows 10 or 11 with WSL2.** On Windows, everything runs inside Ubuntu on WSL2: see [Windows (WSL2)](/whistle-docs/guides/windows/).
- **[Herdr](https://herdr.dev) 0.7.5 or newer**, the terminal your agents run in. Whistle sees the sessions inside Herdr.
- **A coding agent in Herdr:** Claude Code. Antigravity CLI support is in testing.
- **[Tailscale](https://tailscale.com)**, signed in, with MagicDNS and HTTPS certificates turned on in the Tailscale admin console. The relay publishes itself on your tailnet with an HTTPS address.
- **The relay**, herdr-mobile-relay, installed as a Herdr plugin. [Install](/whistle-docs/start/install/) covers it.

## On the iPhone

- **Tailscale**, signed in to the same tailnet as the laptop.
- **The Whistle app.** Whistle is in a private beta on TestFlight. To ask for an invite, open an issue on [this site's repository](https://github.com/nel349/whistle-docs/issues).

## What it costs

Whistle, the relay and Herdr are free. Tailscale's personal plan is free.
