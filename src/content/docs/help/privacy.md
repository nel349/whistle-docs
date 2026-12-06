---
title: Privacy Policy
description: How Whistle handles your data, transcripts, voice input, and push notifications.
---

Whistle is designed so your code, terminal transcripts, and conversations stay between your iPhone and your own computer.

## What Whistle does not collect

- **No accounts or cloud storage.** Whistle does not run user accounts, analytics, advertising SDKs, or cloud storage for your prompts or code.
- **No third-party transcript servers.** Your iPhone connects directly to your own laptop's `herdr-mobile-relay` over end-to-end encrypted WebSocket connections (typically over your private Tailscale tailnet).

## On-device data

- **Pairing credentials:** Stored in your iPhone's Keychain (`Keychain` access restricted to this device).
- **Conversation cache and drafts:** Cached locally on your iPhone so chats open quickly and unsent messages survive brief disconnects. Removing a computer in Settings deletes its pairing credentials.
- **Voice dictation & read-aloud:** Uses Apple's on-device speech recognition (`SpeechAnalyzer` / `SFSpeechRecognizer`) and `AVSpeechSynthesizer`. Audio is not sent to Whistle servers.
- **Photos and files you attach:** Uploaded directly to your own paired computer's relay for the session you chose, never to any Whistle server.
- **App log:** Kept locally on your phone (bounded size, never containing credentials or message contents) and shared only when you explicitly choose to send or share it.

## Push notifications (optional)

- **Local notifications:** Generated entirely on your iPhone from live status transitions while connected.
- **Remote APNs notifications:** When enabled with an APNs gateway, your iPhone registers an Apple APNs device token with your own laptop relay. When a session needs approval, asks a question, or finishes, your laptop sends a minimal alert payload (session title, generic action prompt, and pane identifier — never code or transcript contents) through a stateless APNs forwarder to Apple Push Notification service (APNs). The stateless forwarder does not store tokens, messages, or user identities.

## Contact

Questions or privacy requests: open an issue at [github.com/nel349/whistle-docs](https://github.com/nel349/whistle-docs).
