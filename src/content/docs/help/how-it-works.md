---
title: How it works
description: The relay, the tailnet, and what is encrypted.
---

## Three parts

- **Herdr** runs your agents in terminal panes and knows, for each one, whether it is working, waiting on you, or done.
- **The relay**, [herdr-mobile-relay](https://github.com/nel349/herdr-mobile-relay), runs in the background on the laptop. It watches Herdr, reads each agent's own conversation record, and sends changes to the phone as they happen. It types what you send into the right pane, and passes on your answers to questions and approval prompts.
- **Whistle**, on the iPhone, shows it all and sends your answers back.

## The connection

The relay publishes itself on your tailnet with an HTTPS address that only your own devices can reach. Nothing is opened to the internet.

On top of that, the phone and the relay encrypt everything between them end to end, with a key made when you pair. The pairing code carries that key once; after pairing, the phone keeps its own credential in the iPhone's Keychain.

## What stays on the laptop

Your code, your conversations and your agent accounts stay on the laptop. The phone reads the conversation from the relay as you look at it, and keeps only what it needs to show it again quickly.

## Licences

The relay is open source under AGPL-3.0, a fork of [0cv/herdr-mobile-relay](https://github.com/0cv/herdr-mobile-relay) with the features Whistle uses. Herdr is Apache 2.0.
