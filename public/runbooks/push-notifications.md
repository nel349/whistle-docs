# Runbook: remote push notifications (APNs)

**When to use:** the person does not receive push notifications on their iPhone when Whistle is closed or locked, or wants to verify, disable, or self-host the APNs push gateway.

**What you need to know:** Whistle supports two layers of alerts:
1. **Local notifications** while connected in the foreground/background.
2. **Remote APNs notifications** even when Whistle is completely closed. When enabled, the iPhone registers an Apple APNs device token with the person's own laptop relay (`herdr-mobile-relay` `0.25.8-rc.12` or newer). When an agent needs approval, asks a question, or finishes, the laptop posts a minimal alert payload (session title, generic action prompt, and pane ID — never code or transcripts) to the stateless APNs gateway (`https://whistle-apns-gateway.vercel.app` by default), which signs an Apple ES256 provider JWT and forwards it to Apple Push Notification service without storing tokens or messages.

## Check (read only)

1. **Relay version (`0.25.8-rc.12` or newer):**
   `~/.local/share/herdr-mobile-relay/current/herdr-mobile-relay version`
2. **Gateway configured in `relay.env`** (check only whether the key is set — never print tokens):
   `grep -E '^WHISTLE_APNS_GATEWAY=' ~/.config/herdr/plugins/config/herdr-mobile-relay.events/relay.env || echo "not set"`
   *(For a named Herdr session, check `~/.config/whistle/relays/<session>/relay.env`.)*
3. **Gateway reachable from the laptop:**
   `curl -fsS --max-time 5 https://whistle-apns-gateway.vercel.app/healthz` (should print `ok`).
4. **iPhone registered its APNs token** (do NOT print the token value — only check count/environment):
   `jq 'length' ~/.config/herdr/plugins/config/herdr-mobile-relay.events/push/apns_tokens.json 2>/dev/null || echo "no tokens file yet"`
5. **Recent push errors in relay logs:**
   - macOS: `grep -i apns ~/Library/Logs/herdr-mobile-relay/service.err 2>/dev/null | tail -n 10`
   - Linux/WSL2: `journalctl --user -u herdr-mobile-relay.service -n 80 --no-pager | grep -i apns | tail -n 10`

## Fix

- **Relay older than `0.25.8-rc.12` or `WHISTLE_APNS_GATEWAY` not set:** ask the person to run `whistle setup` (or the install line) in their own terminal. It upgrades the relay to `0.25.8-rc.12`+, adds `WHISTLE_APNS_GATEWAY='https://whistle-apns-gateway.vercel.app'` to `relay.env`, and restarts the relay automatically.
- **No registered token (`apns_tokens.json` missing or empty):**
  1. On the iPhone, open **Settings → Notifications → Whistle** and make sure **Allow Notifications** is on.
  2. Open **Whistle** on the iPhone while connected to the laptop relay — it registers its APNs token automatically on connect (if the prompt was dismissed earlier, tap **Settings** inside Whistle → **Notifications**).
- **Turn off remote push notifications:** set `WHISTLE_APNS_GATEWAY=off` before running `whistle setup`, or remove the `WHISTLE_APNS_GATEWAY=` line from `relay.env` and restart the relay service.
- **Self-host your own APNs gateway:** deploy `tools/apns-gateway` (Go binary, Docker, Fly.io, or Vercel) with your own Apple APNs `.p8` key, and set `WHISTLE_APNS_GATEWAY` + optional `WHISTLE_APNS_GATEWAY_TOKEN` in `relay.env`.

## Done when

- `herdr-mobile-relay` is `0.25.8-rc.12` or newer.
- `WHISTLE_APNS_GATEWAY` is set in `relay.env` and `/healthz` returns `ok`.
- `apns_tokens.json` has at least 1 registered device token and notifications arrive on the iPhone when Whistle is closed.

## Rules

- Never print raw APNs device tokens, `.p8` private keys, or `WHISTLE_APNS_GATEWAY_TOKEN` values.
- Never stop or restart a running Herdr server.
