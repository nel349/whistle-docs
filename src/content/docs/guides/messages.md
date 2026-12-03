---
title: Messages between your computers
description: Agents on one laptop can message sessions on your other laptops, privately and briefly.
---

Your coding agents can message each other: a session on one laptop can ask a session on another for something, or hand over what it found. It is on by default; the install line sets it up on every laptop it runs on.

## Using it

Ask an agent in plain words, for example: "Tell the session *api* on MCBook-Old that the tests pass now." It writes a short summary and sends it. The other session reports the message to you, and acts on it only if you say so.

Each computer has a name for mail, its Tailscale name. See yours with:

```sh
whistle mail
```

## Private and brief

- Messages travel over Tailscale, encrypted, to the other laptop's Whistle relay, which accepts them only from your own Tailscale account. Never to phones, and nothing passes through your Downloads folder.
- On each computer they sit in a hidden folder only you can read, and are deleted once read, or after 7 days if nobody reads them.
- Agents never put passwords, keys, tokens or pairing links in a message; sending refuses anything that looks like one.

## Turning it off

```sh
whistle mail off
```

This removes it from that computer, with any waiting messages. `whistle mail on` brings it back. Setup leaves it as you set it.
