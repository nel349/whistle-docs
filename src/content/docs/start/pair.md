---
title: Pair your phone
description: Scan the laptop's code once, and Whistle shows your sessions.
---

A pairing code is a one-use QR code your laptop shows on screen. It expires after 10 minutes and pairs one iPhone. Running the pair command again generates a fresh code.

## Show the code on the laptop

The install line ends by showing the code. To show a fresh code anytime for your main Herdr session:

```sh
whistle setup --pair
```

## Scan it on your iPhone

1. Open **Whistle**. First launch opens a short guided onboarding with **Pair with your laptop** *(or tap **Try interactive demo** to explore Whistle offline first)*.
2. Point the camera at the QR code on your laptop screen.
3. Whistle performs the end-to-end handshake, saves its device credential in the iPhone Keychain, and opens your live session inbox.
4. When iOS asks about **Notifications**, tap **Allow** so Whistle can alert you when an agent waits on you or finishes.

If camera access isn't available, tap **Paste a code instead** and paste the pairing link shown beneath the code. If pairing hits a snag (for instance Tailscale isn't connected on the phone yet), Whistle diagnoses the exact cause inline.

Each iPhone pairs as its own device, so pairing a second phone never signs out the first.

## More than one laptop or Herdr session

- **Another laptop:** run the one-line installer on that laptop, then in Whistle tap the computer switcher at the top of the session list → **Add another** and scan.
- **Another Herdr session on the same laptop** (`herdr --session work`): each named session gets its own relay via `whistle pair`: see [Add another Herdr session](/whistle-docs/guides/another-session/).
