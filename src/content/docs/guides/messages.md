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

If an address is wrong, or a name fits two sessions, the message waits for you instead of going astray. It shows in the conversation of the session that sent it, as **Who gets this message?**, with the address it tried and a notification. The sessions that fit are offered first, up to three, one tap each; **Another session…** or **All sessions…** opens every session, listed by workspace with its agent and folder, and searchable. Tap a session to send it there, or **Don't send** to drop it. When several messages wait, they come one at a time. If nobody picks within 30 minutes, it is not sent. Either way the agent gets a short mail saying where its message went, so it uses the right address next time and never asks you itself. A message from a session that isn't in your list waits on the home screen instead.

When you name a session loosely ("tell the Android session…"), the agent doesn't guess: it sends with its best guess first and lets you pick, the same way. It sends straight away only when you gave the exact address or the session's exact name.

If you send a message yourself in a terminal, a picker opens there instead: move with the arrow keys, type to filter, Enter sends, Esc cancels.

## Sending a message on from your phone

Long-press any message in a conversation and choose **Send to another session**. Pick the session, then one tap says what to do with it: **Just so you know**, **Review it**, or **Act on it**, with a note if you want one. Nothing to type. It arrives from `whistle/phone`, and a reply goes to the session that said it, not to you.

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
