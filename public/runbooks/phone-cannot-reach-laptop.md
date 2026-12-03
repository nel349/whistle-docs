# Runbook: the phone cannot reach the laptop

**When to use:** Whistle says *Cannot reach your laptop*, or a session shows but nothing updates.

## Check (read only), in order

1. Laptop awake and online; Tailscale passes checks 1 to 4 (https://nel349.github.io/whistle-docs/runbooks/tailscale.md).
2. `whistle check`: the relay lines.
3. The relay service runs: on a Mac `launchctl print gui/$(id -u)/com.herdr-mobile-relay.service | grep -E 'state|pid'`; on Linux `systemctl --user status herdr-mobile-relay.service`.
4. The relay answers locally: `curl -fsS http://127.0.0.1:8375/readyz` reports `"status":"ready"` (8375 is the default port).
5. The relay is published on the tailnet: `TS serve status` lists an HTTPS port pointing at it.
6. Its log, last lines: on a Mac `tail -n 40 ~/Library/Logs/herdr-mobile-relay/service.err`; on Linux `journalctl --user -u herdr-mobile-relay.service -n 40`.

## Fix

- Tailscale off on either device: the person turns it on.
- Relay not running or not published: the person runs `whistle setup` in their own terminal; it starts it again on Tailscale.
- *The relay did not accept this device*: the device was removed, or the code was used or expired; pair again (https://nel349.github.io/whistle-docs/runbooks/pair-phone.md).

## Done when

Whistle shows the sessions and they update.

## Rules

- Never stop or restart a running Herdr server: every agent session in it would stop.
- Log lines can hold addresses: summarise them, never paste tokens or pairing links.
