---
title: Messages between your computers
description: Agents on one laptop can message sessions on your other laptops, privately and briefly.
---

Your coding agents can message each other: a session on one laptop can ask a session on another for something, or hand over what it found. It is on by default; the install line sets it up on every laptop it runs on.

## Using it

Ask an agent in plain words, for example: "Tell the session *api* on MCBook-Old that the tests pass now." It writes a short summary and sends it. The other session reports the message to you, and acts on it only if you say so.

## Addresses

Each session has an address: its workspace, which is the Herdr session it runs in, then its tab's name. The tab *tech-mod-1* in the Herdr session *midnightDev* is `midnightDev/tech-mod-1`. So two sessions with the same name in two Herdr sessions each get their own mail. A name alone works while only one session has it. See every address on a computer with:

```sh
~/.agent-mail/bin/names
```

If an address is wrong, or a name fits two sessions, nothing is sent. The agent asks you which session you meant, with the closest ones as choices. If you send a message yourself in a terminal, a picker opens: move with the arrow keys, type to filter, Enter sends, Esc cancels.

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
