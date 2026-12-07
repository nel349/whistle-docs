---
title: Architecture & Protocol Reference
description: Two-plane agent control, herdr-e2ee-v2 end-to-end encryption, relay WebSocket capabilities, stateless APNs gateway API, and agent-mail transport.
---

Whistle is designed so your source code, terminal sessions, and conversation logs stay on your own computer while giving your iPhone native, real-time control.

## Two-plane architecture

Terminal coding agents render rich full-screen TUIs onto the terminal's alternate screen, so terminal scrollback alone never holds a reliable conversation history. Whistle splits the problem into two planes coordinated by `herdr-mobile-relay` on your laptop:

1. **Control plane ([Herdr](https://herdr.dev) UNIX socket):** `~/.config/herdr/herdr.sock` tracks every running session, its folder, its live state (`working`, `blocked`, `ready`, `ended`), sibling shell panes, and delivers keystrokes/approvals/interrupts into the exact pane.
2. **Structured conversation plane (agent transcripts):** `herdr-mobile-relay` tails each agent's own structured session log (Claude Code JSONL transcripts and Antigravity CLI transcripts), incrementally indexes older pages on demand, and streams deltas over the encrypted WebSocket to Whistle.

## End-to-end encryption (`herdr-e2ee-v2`)

Every connection travels through two independent encryption layers:

1. **Transport layer:** Tailscale WireGuard + HTTPS (`*.ts.net`, Let's Encrypt certificate managed by Tailscale). Nothing binds to or opens on the public internet.
2. **Application layer (`herdr-e2ee-v2`):** Built on Apple's OS CryptoKit (`P256` ephemeral key agreement, `HKDF`, authenticated encryption) and proven byte-for-byte against the relay's contract vectors:
   - **Pairing (`invitation`):** The laptop generates a one-use 32-byte secret valid for 10 minutes and encodes it in the QR code. Whistle authenticates both sides with mutual proofs bound to identity (`kind`, `id`, `version`), then exchanges the invitation for a permanent per-device `credential`.
   - **Storage:** Whistle stores its device credential exclusively in the iPhone Keychain. Removing a computer in Settings deletes the credential; revoking a device on the laptop immediately rejects future handshakes.
   - **Session keys:** Each WebSocket reconnect derives fresh directional keys (`c2s` and `s2c`) from a fresh `P256` exchange and 32-byte nonces.

## Relay WebSocket surface (`herdr-mobile-relay` `0.25.8-rc.12`+)

The relay advertises supported features in its hello capabilities list so Whistle degrades gracefully against older relays:

| Capability / Operation | Direction | Purpose |
|---|---|---|
| Live conversation feed (`open`, `older`, `watch`) | Phone ↔ Relay | Streams structured turns, tool steps, thinking narration, plan tasks, and paginated history |
| `send_prompt` (idempotent request ID) | Phone → Relay | Queues/delivers a message to the session; retries with the same ID never double-type |
| `answer_interaction` | Phone → Relay | Answers permission prompts and structured multi-choice questions |
| `create_session`, `create_directory`, `start_herdr` | Phone → Relay | Launches new agent tabs in Herdr or brings Herdr back up if stopped |
| `list_files`, `read_file`, `git_diff` | Phone → Relay | Read-only folder browser, line-addressed file viewer (key/secret paths refused), colored diffs |
| `attachment_file` / chunked upload | Phone ↔ Relay | Uploads photos/files (up to 20 MB) directly to the laptop session and reads images/videos back |
| `list_slash_commands` | Phone → Relay | Lists built-in slash commands and shared skills for `/` autocomplete |
| `apns_push` (`register_apns_token`, `unregister_apns_token`) | Phone → Relay | Registers the iPhone's APNs device token in the laptop's local `push/apns_tokens.json` |

## Stateless APNs Gateway HTTP API

Laptops never hold Whistle's Apple Push Notification service `.p8` signing key. Instead, the laptop relay forwards minimal alert metadata to a tiny stateless Go service (`tools/apns-gateway`, hosted at `https://whistle-apns-gateway.vercel.app` by default):

### `GET /healthz`

Returns `200 OK` with body `ok`.

### `POST /v1/push`

Optional header when self-hosted with `APNS_GATEWAY_TOKEN`: `Authorization: Bearer <token>`.

```json
{
  "token": "64-to-256-hex-char-apns-device-token",
  "environment": "production",
  "title": "api needs approval",
  "body": "Tap to review.",
  "pane": "w1:p5",
  "relay": "cred-id-optional",
  "kind": "approval",
  "collapse_id": "optional-collapse-key"
}
```

- **Allowed `kind` values:** `approval` and `question` (`interruption-level: time-sensitive`), `finished` and `test` (`interruption-level: active`).
- **Validation & limits:** max body `8 KB`, hex token `32..256` chars, `title <= 160` chars, `body <= 240` chars, `pane <= 128` chars. Rate-limited per device token (`30/min`) and per IP (`120/min`) with `429 Too Many Requests` + `Retry-After: 60`.
- **Responses:** `200 {"ok":true}` on Apple delivery; `410` forwarded verbatim so the laptop relay automatically prunes unregistered device tokens; `400`/`401`/`429`/`502` on validation, auth, rate-limit, or upstream errors.
- **Zero persistence:** the gateway holds no database, writes no token store, and logs no alert payloads.

## Cross-computer `agent-mail` transport

- **Local inbox:** `~/.agent-mail/<session>/inbox/` (`0700` owner-only). Messages are deleted on read (`~/.agent-mail/bin/next`) or expire after 7 days.
- **Cross-machine delivery:** `send` posts over Tailscale HTTPS on tailnet port `8442` to the target computer's relay. The relay checks `tailscale whois` to verify the sender belongs to the same Tailscale account, refuses phones/tablets, rejects bodies containing secret-like patterns, and writes into the target inbox.
- **Relay wake-up:** when mail arrives and the target Herdr tab (matched by `~/.agent-mail/bin/whoami`) is idle at an empty prompt, the relay wakes it with a single notification line so agents do not need to run background polling loops.
