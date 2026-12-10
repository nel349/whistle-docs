---
title: Privacy Policy
description: How Whistle handles your data, transcripts, voice input, and push notifications on iOS and Android.
---

Whistle is designed so your code, terminal transcripts, and conversations stay between your phone (iOS or Android) and your own computer.

## What Whistle does not collect

- **No accounts or cloud storage.** Whistle does not run user accounts, analytics, advertising SDKs, or cloud storage for your prompts or code.
- **No third-party transcript servers.** Your phone connects directly to your own laptop's `herdr-mobile-relay` over end-to-end encrypted WebSocket connections (typically over your private Tailscale tailnet).

## On-device data

- **Pairing credentials:** Stored in hardware-backed local storage (**iOS Keychain** restricted to this device, or **Android Keystore** encrypted storage).
- **Conversation cache and drafts:** Cached locally on your phone so chats open quickly and unsent messages survive brief disconnects. Removing a computer in Settings deletes its pairing credentials.
- **Voice dictation & read-aloud:** Uses on-device speech recognition and text-to-speech (`SpeechAnalyzer` / `SFSpeechRecognizer` and `AVSpeechSynthesizer` on iOS; Android `SpeechRecognizer` and `TextToSpeech` on Android). Audio is not sent to Whistle servers.
- **Photos and files you attach:** Uploaded directly to your own paired computer's relay for the session you chose, never to any Whistle server.
- **App log:** Kept locally on your phone (bounded size, never containing credentials or message contents) and shared only when you explicitly choose to send or share it.

## Push notifications (optional)

- **Local notifications & live status:** Generated entirely on your phone from live status transitions while connected (including iOS Live Activities and Android's foreground `dataSync` live working notification).
- **Remote push notifications (APNs / FCM):** When enabled, your phone registers its APNs or FCM device token with your own laptop relay. When a session needs approval, asks a question, or finishes, your laptop sends a minimal alert payload (session title, generic action prompt, and pane identifier — never code or transcript contents) through a stateless forwarder. The stateless forwarder does not store tokens, messages, or user identities. You can pause all notifications anytime with the master switch in **Settings → Notifications**.

## Contact

Questions or privacy requests: open an issue at [github.com/nel349/whistle-docs](https://github.com/nel349/whistle-docs).
