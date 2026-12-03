---
title: Pair your phone
description: Scan the laptop's code once, and Whistle shows your sessions.
---

A pairing code is a QR code the laptop shows on its screen. It works once, for one phone, within 10 minutes. Showing it again makes a fresh one.

## Show the code on the laptop

For the sessions in your main Herdr, the relay you installed shows it:

```sh
herdr plugin action invoke setup-link --plugin herdr-mobile-relay.events
```

The same is in the relay's setup menu as **Choose Phone App and Show QR**.

## Scan it on the phone

1. Open Whistle. The first time, it shows **Pair with your laptop**.
2. Point the camera at the code.
3. Whistle pairs, keeps its own credential in the iPhone's Keychain, and shows your sessions.

If the camera cannot read the code, tap **Paste a code instead** and paste the link that setup printed.

Each phone pairs as its own device, so pairing a second phone does not sign out the first.

## More than one Herdr session

Herdr can run several sessions side by side (`herdr --session work`). Each one needs its own relay and its own code: see [Add another Herdr session](/whistle-docs/guides/another-session/).
