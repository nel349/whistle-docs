---
title: Architecture & Protocol Reference
description: Two-plane agent control, 5 CLI dialects, herdr-e2ee-v2 end-to-end encryption, relay WebSocket capabilities, stateless APNs/FCM push API, and agent-mail transport.
---

Whistle is designed so your source code, terminal sessions, and conversation logs stay on your own computer while giving your iOS and Android devices native, real-time control.

## Two-plane architecture

Terminal coding agents render rich full-screen TUIs onto the terminal's alternate screen, so terminal scrollback alone never holds a reliable conversation history. Whistle splits the problem into two planes coordinated by `herdr-mobile-relay` on your laptop:

1. **Control plane ([Herdr](https://herdr.dev) UNIX socket):** `~/.config/herdr/herdr.sock` tracks every running session, its folder, its live state (`working`, `blocked`, `ready`, `ended`), sibling shell panes, and delivers keystrokes, approvals, mid-flight `Alt+m` flushes, and interrupts into the exact pane — including inline `@CLI` sub-sessions and their single-session cascade close.
2. **Structured conversation plane (agent transcripts):** `herdr-mobile-relay` tails each agent's structured session log across **5 CLI dialects** (**Claude Code**, **Antigravity CLI**, **Codex**, **Gemini CLI**, and **Grok**), incrementally indexes older pages on demand, and streams deltas over the encrypted WebSocket to Whistle. Non-observing reads allow inline `@CLI` sub-sessions to be inspected and polled for startup prompts/overlays without evicting the parent conversation's live watch stream.

## End-to-end encryption (`herdr-e2ee-v2`)

Every connection travels through two independent encryption layers:

1. **Transport layer:** Tailscale WireGuard + HTTPS (`*.ts.net`, Let's Encrypt certificate managed by Tailscale). Nothing binds to or opens on the public internet.
2. **Application layer (`herdr-e2ee-v2`):** Built on Apple's OS CryptoKit on iOS and JCA/Keystore on Android (`P256` ephemeral key agreement, `HKDF`, authenticated encryption) and proven byte-for-byte against the relay's contract vectors:
   - **Pairing (`invitation`):** The laptop generates a one-use 32-byte secret valid for 10 minutes and encodes it in the QR code. Whistle authenticates both sides with mutual proofs bound to identity (`kind`, `id`, `version`), then exchanges the invitation for a permanent per-device `credential`.
   - **Storage:** Whistle stores its device credential exclusively in the **iOS Keychain** or **Android Keystore**. Removing a computer in Settings deletes the credential; revoking a device on the laptop immediately rejects future handshakes.
   - **Session keys:** Each WebSocket reconnect derives fresh directional keys (`c2s` and `s2c`) from a fresh `P256` exchange and 32-byte nonces.

## Relay WebSocket surface (`herdr-mobile-relay` `0.25.8-rc.12`+)

The relay advertises supported features in its hello capabilities list so Whistle degrades gracefully against older relays. Wire message `type` values sent inside `e2ee` frames (`e2ee_client_hello` → `e2ee_client_finish` → `e2ee`):

| Wire Message `type` (`action`) | Direction | Purpose |
|---|---|---|
| `get_conversation_history`, `get_conversation_updates`, `unwatch_conversation` | Phone ↔ Relay | Streams structured turns, tool steps, thinking narration, plan tasks, and paginated history |
| `command` (`action: "submit_prompt"`, with request ID) | Phone → Relay | Delivers a prompt to the session; retries sharing the same request ID never double-type |
| `answer_question`, `navigate_question`, `respond` | Phone → Relay | Answers structured multi-step questions and permission approval prompts |
| `agent_start`, `list_directories`, `create_directory`, `command` (`action: "start_herdr"`) | Phone → Relay | Launches new agent tabs in Herdr, browses/creates folders, or starts Herdr if stopped |
| `read_pane`, `send_terminal_text`, `command` (`action: "send_keys"`), `pane_split`, `lease_pane_size`, `release_pane_size` | Phone ↔ Relay | Reads ANSI terminal panes, sends keys/text, opens sibling shells, and fits pane width to phone |
| `workspace_tree`, `workspace_folder`, `workspace_file`, `local_file`, `workspace_git_status`, `workspace_git_diff` | Phone → Relay | Read-only folder browser, line-addressed file viewer (key/secret paths refused), and colored git diffs |
| `upload_begin`, `upload_chunk`, `upload_finish`, `attachment_file`, `workspace_file_part`, `local_file_part` | Phone ↔ Relay | Chunked photo/file uploads (up to 20 MB) to the laptop session and streamed image/video reads |
| `list_slash_commands` | Phone → Relay | Lists built-in slash commands and shared skills for `/` autocomplete |
| `register_apns_token`, `unregister_apns_token` (capability: `apns_push`) | Phone → Relay | Registers or removes the iPhone's APNs device token in the laptop's local `push/apns_tokens.json` |
| `register_fcm_token`, `unregister_fcm_token` (capability: `fcm_push`) | Phone → Relay | Registers or removes an Android device's FCM token and notification preferences on the laptop relay |
| `mail_picks`, `mail_pick` | Relay ↔ Phone | Mail waiting for the owner to pick its session; the phone answers with the session picked, or cancels |
| `mail_directory`, `mail_share` (capability: `mail_share`) | Phone → Relay | Lists every session that takes mail; sends a message from a conversation on to one of them with what to do (`info`, `review`, `act`) and a note, from `whistle/phone` with replies going to the session that said it |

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
- **Every Herdr session:** a relay also wakes the sessions of the computer's Herdr sessions that have no relay of their own. Each relay names its own Herdr session on the first line of its list; of those that do, the one whose list sorts first takes the rest, so each session is woken by one relay.
- **Addresses:** a session's address is `<workspace>/<name>`: the workspace is the Herdr session it runs in, and the name its Herdr tab name with spaces as dashes (`whoami` prints it). Mail for an address waits in `~/.agent-mail/<workspace>--<name>/`, so two sessions with one name in two Herdr sessions each get their own; a name alone still reaches the one session that has it. Each relay writes the sessions it can wake to `~/.agent-mail/.sessions-<instance>`, grouped under `# workspace <name>` lines and renewed every 20 seconds; `~/.agent-mail/bin/names` reads those, and `names <computer>` reads the same list from that computer's relay at `GET /mail/names` on port `8442`, accepted only from the owner's Tailscale account.
- **Picking an address:** `send` checks the address against that list before sending. When it fits no session, or more than one, it is not sent as given. A person at a terminal gets a picker (arrow keys, type to filter). For an agent, `send` leaves the message in `~/.agent-mail/.picks/` and ends with 0, saying "not sent yet"; the relay (0.25.8-rc.16 or newer), which keeps a `.ready-<instance>` marker there while it takes picks, shows it on the phone and delivers it to the session the owner picks, on this computer or another one. Cancelled, or not picked within 30 minutes, nothing is sent. The sender gets a mail from `whistle/picker` saying what became of it. With no relay taking picks, the agent gets the closest addresses with exit 4 and asks the person with its question menu. `send --ask <guess>` always hands the choice to the phone (relay 0.25.8-rc.20 or newer), with the guess first; agents use it unless the person gave the exact address or session name.
