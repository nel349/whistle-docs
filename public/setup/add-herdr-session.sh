#!/usr/bin/env bash
# Gives one Herdr session its own herdr-mobile-relay, so Whistle can pair with it by a scan.
#
# Run it from a pane inside the Herdr session you want on the phone; it reads which session and
# which Claude account from that pane. Run it again at any time: what is already right is left
# alone, and a fresh one-use pairing code is shown.
#
# The relay itself is the one installed by `herdr plugin install 0cv/herdr-mobile-relay`; this
# only starts a second copy of it with its own folder, ports, key and background service.
set -euo pipefail
umask 077

RELEASE_ROOT="$HOME/.local/share/herdr-mobile-relay"
RELAY_DIR="$RELEASE_ROOT/current"
RELAY="$RELAY_DIR/herdr-mobile-relay"
SERVICE_SCRIPT="$RELAY_DIR/relay/herdr-mobile-relay-service.sh"
WHISTLE_RELAYS="${XDG_CONFIG_HOME:-$HOME/.config}/whistle/relays"
HERDR_HOME="${XDG_CONFIG_HOME:-$HOME/.config}/herdr"
LABEL_PREFIX="com.whistle.relay"
FIRST_LOCAL_PORT=8381        # the default relay holds 8375 and 8376
FIRST_TAILNET_PORT=8452      # the default relay is published on 8451
READY_SECONDS=30

say() { printf '%s\n' "$*"; }
fail() { printf '✗ %s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = Darwin ] || fail "This sets up a macOS background service; on Linux use the relay's own setup."
[ -x "$RELAY" ] || fail "The relay is not installed. Run: herdr plugin install 0cv/herdr-mobile-relay"
command -v tailscale >/dev/null 2>&1 || fail "Tailscale's command line tool is not on PATH."

# Which Herdr session: the one this pane belongs to, unless named.
SOCKET="${HERDR_SOCKET_PATH:-}"
NAME="${1:-}"
if [ -n "$NAME" ]; then
    SOCKET="$HERDR_HOME/sessions/$NAME/herdr.sock"
elif [ -z "$SOCKET" ]; then
    fail "Not inside a Herdr pane. Run this from the Herdr session you want, or name it: $0 <session>"
elif [ "$SOCKET" = "$HERDR_HOME/herdr.sock" ]; then
    NAME=default
else
    NAME="$(basename "$(dirname "$SOCKET")")"
fi
[ -S "$SOCKET" ] || fail "No Herdr session is running at $SOCKET. Start it with: herdr --session $NAME"
case "$NAME" in *[!A-Za-z0-9_-]*|'') fail "Session name '$NAME' has characters this cannot use." ;; esac

if [ "$NAME" = default ]; then
    fail "The default Herdr session already has the relay from the plugin. Show its code from Herdr: Tailscale, then Show QR."
fi

# Which Claude account: the one this pane's Claude runs under.
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
[ -d "$CLAUDE_DIR" ] || fail "Claude's folder $CLAUDE_DIR does not exist."

BASE="$WHISTLE_RELAYS/$NAME"
ENV_FILE="$BASE/relay.env"
LABEL="$LABEL_PREFIX.$NAME"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
mkdir -p "$BASE/cache"
chmod 700 "$WHISTLE_RELAYS" "$BASE"

value() { sed -nE "s/^$1='?([^']*)'?$/\1/p" "$ENV_FILE" 2>/dev/null | tail -1; }

listening() { lsof -nP -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1; }
taken_by_another_relay() { grep -lqsE "^HERDR_RELAY_(PLUGIN_)?PORT='?($1)'?$" "$WHISTLE_RELAYS"/*/relay.env 2>/dev/null; }
tailnet_taken() { tailscale serve status --json 2>/dev/null | grep -q "\"$1\""; }

if [ -f "$ENV_FILE" ]; then
    say "Found $NAME's relay settings; keeping them."
    PORT="$(value HERDR_RELAY_PORT)"; TAILNET_PORT="$(value HERDR_TAILSCALE_PORT)"
else
    PORT=$FIRST_LOCAL_PORT
    while listening $PORT || listening $((PORT + 1)) || taken_by_another_relay "$PORT|$((PORT + 1))"; do PORT=$((PORT + 2)); done
    TAILNET_PORT=$FIRST_TAILNET_PORT
    while tailnet_taken $TAILNET_PORT || grep -qsE "^HERDR_TAILSCALE_PORT='?$TAILNET_PORT'?$" "$WHISTLE_RELAYS"/*/relay.env; do TAILNET_PORT=$((TAILNET_PORT + 1)); done
    {
        printf "HERDR_RELAY_TOKEN='%s'\n" "$(openssl rand -hex 16)"
        printf "HERDR_RELAY_INSTANCE_ID='%s'\n" "$(openssl rand -hex 16)"
        printf "HERDR_RELAY_PORT='%s'\n" "$PORT"
        printf "HERDR_RELAY_PLUGIN_PORT='%s'\n" "$((PORT + 1))"
        printf "HERDR_TAILSCALE_PORT='%s'\n" "$TAILNET_PORT"
        printf "HERDR_SOCKET_PATH='%s'\n" "$SOCKET"
        printf "HERDR_CLAUDE_CONFIG_DIRS='%s'\n" "$CLAUDE_DIR"
        printf "HERDR_PLUGIN_CONFIG_DIR='%s'\n" "$BASE"
        printf "XDG_CACHE_HOME='%s'\n" "$BASE/cache"
    } > "$ENV_FILE"
    chmod 600 "$ENV_FILE"
    say "Made $NAME's relay: local port $PORT, tailnet port $TAILNET_PORT, Claude account $CLAUDE_DIR."
fi

# The background service, under its own name so it never touches the plugin's.
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$SERVICE_SCRIPT</string></array>
  <key>EnvironmentVariables</key><dict><key>HERDR_RELAY_ENV</key><string>$ENV_FILE</string></dict>
  <key>WorkingDirectory</key><string>$RELAY_DIR</string>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/><key>NetworkState</key><true/></dict>
  <key>ThrottleInterval</key><integer>10</integer>
  <key>StandardOutPath</key><string>$BASE/service.log</string>
  <key>StandardErrorPath</key><string>$BASE/service.err</string>
</dict></plist>
PLIST
DOMAIN="gui/$(id -u)"
if launchctl print "$DOMAIN/$LABEL" >/dev/null 2>&1; then
    launchctl kickstart -k "$DOMAIN/$LABEL"
else
    launchctl bootstrap "$DOMAIN" "$PLIST"
fi

ready=no
for _ in $(seq 1 "$READY_SECONDS"); do
    if curl -fsS --max-time 2 "http://127.0.0.1:$PORT/readyz" >/dev/null 2>&1; then ready=yes; break; fi
    sleep 1
done
[ "$ready" = yes ] || fail "$NAME's relay did not come up within $READY_SECONDS seconds. Its log: $BASE/service.err"
say "$NAME's relay is running."

"$RELAY" tailscale serve --bg --port "$TAILNET_PORT" --relay-port "$PORT" >/dev/null || fail "Could not publish on the tailnet port $TAILNET_PORT."
ADDRESS="$("$RELAY" tailscale address --port "$TAILNET_PORT")"
say "Published on your tailnet at $ADDRESS"

# A pairing code is one-use; the running relay arms a fresh one when asked.
PID="$(head -1 "$BASE/relay.pid" 2>/dev/null || true)"
case "$PID" in ''|*[!0-9]*) fail "The relay did not record its process; cannot arm a pairing code." ;; esac
kill -USR1 "$PID"
sleep 0.3

FRAGMENT="$("$RELAY" setup-fragment "$(value HERDR_RELAY_TOKEN)" "$NAME" "wss://${ADDRESS#https://}")"
LINK="$ADDRESS/#$FRAGMENT"

# The code is shown on the screen and never written into a transcript: it is a secret.
PICTURE="$BASE/pair.png"
swift - "$LINK" "$PICTURE" <<'SWIFT' 2>"$BASE/draw.err" || fail "Could not draw the pairing code. Why: $BASE/draw.err"
import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation
import ImageIO
import UniformTypeIdentifiers
let args = CommandLine.arguments
let filter = CIFilter.qrCodeGenerator()
filter.message = Data(args[1].utf8)
filter.correctionLevel = "M"
guard let small = filter.outputImage else { exit(1) }
let big = small.transformed(by: CGAffineTransform(scaleX: 12, y: 12))
let context = CIContext()
guard let image = context.createCGImage(big, from: big.extent),
      let out = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)
else { exit(1) }
CGImageDestinationAddImage(out, image, nil)
exit(CGImageDestinationFinalize(out) ? 0 : 1)
SWIFT
chmod 600 "$PICTURE"
open "$PICTURE"
say ""
say "The pairing code for $NAME is open on the screen. In Whistle: Add another, then scan it."
say "It pairs one phone within 10 minutes. Run this again for a fresh one."
