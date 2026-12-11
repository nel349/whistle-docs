---
title: Pair your phone
description: Scan the laptop's code once on iOS or Android, and Whistle shows your sessions.
---

A pairing code is a one-use QR code your laptop renders as a crisp PNG (`pair.png` on macOS and Linux with `qrencode`, falling back to terminal output otherwise). It expires after 10 minutes and pairs one phone or tablet (iOS or Android). Running the pair command again generates a fresh code.

## Show the code on the laptop

The install line ends by showing the code. To show a fresh code anytime for your main Herdr session:

```sh
whistle setup --pair
```

## Scan it on your phone

1. Open **Whistle**. First launch opens a short guided onboarding with **Pair with your laptop** *(or tap **Try interactive demo** to explore Whistle offline first)*.
2. Point the camera at the QR code on your laptop screen.
3. Whistle performs the end-to-end handshake, saves its device credential in hardware-backed storage (**iOS Keychain** or **Android Keystore**), and opens your live agent mesh.
4. When your phone asks about **Notifications**, tap **Allow** so Whistle can alert you (and show Lock Screen live status) when an agent waits on you or finishes.

If camera access isn't available, tap **Paste a code instead** and paste the pairing link shown beneath the code. If pairing hits a snag (for instance Tailscale isn't connected on the phone yet), Whistle diagnoses the exact cause inline.

Each phone or tablet pairs as its own device, so pairing an iPhone and an Android device side by side never signs either one out.

## More than one laptop or Herdr session

- **Another laptop:** run the one-line installer on that laptop, then in Whistle tap the computer switcher at the top of the session list → **Add another** and scan.
- **Another Herdr session on the same laptop** (`herdr --session work`): each named session gets its own relay via `whistle pair`: see [Add another Herdr session](/whistle-docs/guides/another-session/).
