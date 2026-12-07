# Runbook: the phone cannot reach the laptop

**When to use:** Whistle says *Cannot reach your laptop*, or a session shows but nothing updates.

## Check (read only), in order

1. Laptop awake and online; Tailscale passes checks 1 to 4 (https://nel349.github.io/whistle-docs/runbooks/tailscale.md).
2. `whistle check`: check the relay and Herdr lines.
3. The relay service runs:
   - macOS: `launchctl print gui/$(id -u)/com.herdr-mobile-relay.service | grep -E 'state|pid'`
   - Linux / WSL2: `systemctl --user status herdr-mobile-relay.service`
4. The relay answers locally: `curl -fsS http://127.0.0.1:8375/readyz` reports `"status":"ready"` (8375 is the default port).
5. The relay is published on the tailnet: `TS serve status` lists an HTTPS port pointing at it.
6. Its log, last lines:
   - macOS: `tail -n 40 ~/Library/Logs/herdr-mobile-relay/service.err`
   - Linux / WSL2: `journalctl --user -u herdr-mobile-relay.service -n 40 --no-pager`

## Fix

- **Tailscale off on either device:** ask the person to turn Tailscale on (and confirm both devices are on the same account).
- **WSL2 stopped after terminal closed:** reopen Ubuntu (`wsl`) and ensure `sudo loginctl enable-linger $USER` was run once.
- **Relay not running or not published:** ask the person to run `whistle setup` in their own terminal; it starts and republishes it on Tailscale.
- ***The relay did not accept this device*:** the device was removed, or the code was used or expired; pair again (https://nel349.github.io/whistle-docs/runbooks/pair-phone.md).

## Done when

Whistle shows the laptop's sessions and live updates flow again.

## Rules

- Never stop or restart a running Herdr server: every agent session in it would stop.
- Log lines can hold addresses or credentials: summarise them, never paste tokens or pairing links.
