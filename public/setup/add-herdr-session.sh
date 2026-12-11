#!/usr/bin/env bash
# Gives one Herdr session its own herdr-mobile-relay, so Whistle can pair with it by a scan.
# Supports macOS (launchd) and Linux / Windows WSL2 (systemd --user).
#
# Run it from a pane inside the Herdr session you want on the phone; it reads which session and
# which agent accounts from that pane. Run it again at any time: what is already right is left
# alone, and a fresh one-use pairing code is shown.
#
# The relay itself is the one installed by `herdr plugin install nel349/herdr-mobile-relay`; this
# only starts a second copy of it with its own folder, ports, key and background service.
set -euo pipefail
# Each coding agent marks the commands it runs; under one, the pairing code is not drawn in the
# terminal, since what an agent runs goes into its conversation (see whistle-setup.sh).
RUN_BY_AGENT=""
for mark in CLAUDECODE:"Claude Code" ANTIGRAVITY_AGENT:"Antigravity CLI" GEMINI_CLI:"Gemini CLI" CODEX_SANDBOX:Codex CODEX_SANDBOX_NETWORK_DISABLED:Codex; do
    [ -n "$(printenv "${mark%%:*}" 2>/dev/null)" ] && { RUN_BY_AGENT="${mark#*:}"; break; }
done
umask 077

OS="$(uname -s)"
RELEASE_ROOT="${HERDR_RELEASE_ROOT:-${XDG_DATA_HOME:-$HOME/.local/share}/herdr-mobile-relay}"
RELAY_DIR="$RELEASE_ROOT/current"
RELAY="$RELAY_DIR/herdr-mobile-relay"
SERVICE_SCRIPT="$RELAY_DIR/relay/herdr-mobile-relay-service.sh"
WHISTLE_RELAYS="${XDG_CONFIG_HOME:-$HOME/.config}/whistle/relays"
HERDR_HOME="${XDG_CONFIG_HOME:-$HOME/.config}/herdr"
LABEL_PREFIX="com.whistle.relay"
FIRST_LOCAL_PORT=8381        # the default relay holds 8375 and 8376
FIRST_TAILNET_PORT=8452      # the default relay is published on 8443/8451
READY_SECONDS=30
DEFAULT_APNS_GATEWAY="${WHISTLE_APNS_GATEWAY:-https://whistle-apns-gateway.vercel.app}"

say() { printf '%s\n' "$*"; }
fail() { printf '✗ %s\n' "$*" >&2; exit 1; }

case "$OS" in
    Darwin|Linux) ;;
    *) fail "Unsupported OS: $OS (supported: macOS, Linux, Windows WSL2)." ;;
esac

[ -x "$RELAY" ] || fail "The relay is not installed. Run: herdr plugin install nel349/herdr-mobile-relay"

resolve_tailscale_bin() {
    if [ -n "${HERDR_TAILSCALE_BIN:-}" ] && [ -x "$HERDR_TAILSCALE_BIN" ]; then
        printf '%s\n' "$HERDR_TAILSCALE_BIN"
    elif command -v tailscale >/dev/null 2>&1; then
        command -v tailscale
    elif command -v tailscale.exe >/dev/null 2>&1; then
        command -v tailscale.exe
    elif [ -x "/mnt/c/Program Files/Tailscale/tailscale.exe" ]; then
        printf '%s\n' "/mnt/c/Program Files/Tailscale/tailscale.exe"
    else
        return 1
    fi
}

TAILSCALE_BIN="$(resolve_tailscale_bin)" || fail "Tailscale's command line tool is not on PATH."
export HERDR_TAILSCALE_BIN="$TAILSCALE_BIN"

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

# Which agent data folders this relay should read from.
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
AGY_DIR="${HERDR_AGY_DATA_DIRS:-$HOME/.gemini/antigravity-cli}"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
GROK_DIR="${GROK_HOME:-$HOME/.grok}"
if [ ! -d "$CLAUDE_DIR" ] && [ ! -d "$AGY_DIR" ] && [ ! -d "$CODEX_DIR" ] && [ ! -d "$GROK_DIR" ]; then
    fail "None of Claude ($CLAUDE_DIR), Antigravity ($AGY_DIR), Codex ($CODEX_DIR), or Grok ($GROK_DIR) folders exist."
fi

BASE="$WHISTLE_RELAYS/$NAME"
ENV_FILE="$BASE/relay.env"
LABEL="$LABEL_PREFIX.$NAME"
mkdir -p "$BASE/cache"
chmod 700 "$WHISTLE_RELAYS" "$BASE"

value() { sed -nE "s/^$1='?([^']*)'?$/\1/p" "$ENV_FILE" 2>/dev/null | tail -1; }

listening() {
    if command -v lsof >/dev/null 2>&1; then
        lsof -nP -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1
    elif command -v ss >/dev/null 2>&1; then
        # Read in full before searching: under pipefail, grep -q stopping early fails the pipe.
        local sockets; sockets="$(ss -ltn "sport = :$1" 2>/dev/null | tail -n +2)"; [ -n "$sockets" ]
    else
        curl -fsS --max-time 1 "http://127.0.0.1:$1/readyz" >/dev/null 2>&1
    fi
}
taken_by_another_relay() { grep -lqsE "^HERDR_RELAY_(PLUGIN_)?PORT='?($1)'?$" "$WHISTLE_RELAYS"/*/relay.env 2>/dev/null; }
# Read in full before searching: under pipefail, grep -q stopping early fails the pipe and a taken
# port would look free.
tailnet_taken() { local serving; serving="$("$TAILSCALE_BIN" serve status --json 2>/dev/null || true)"; grep -q "\"$1\"" <<<"$serving"; }

random_hex16() {
    if command -v openssl >/dev/null 2>&1; then
        openssl rand -hex 16
    else
        od -An -tx1 -N16 /dev/urandom | tr -d ' \n'
    fi
}

if [ -f "$ENV_FILE" ]; then
    say "Found $NAME's relay settings; keeping them."
    PORT="$(value HERDR_RELAY_PORT)"; TAILNET_PORT="$(value HERDR_TAILSCALE_PORT)"
else
    PORT=$FIRST_LOCAL_PORT
    while listening $PORT || listening $((PORT + 1)) || taken_by_another_relay "$PORT|$((PORT + 1))"; do PORT=$((PORT + 2)); done
    TAILNET_PORT=$FIRST_TAILNET_PORT
    while tailnet_taken $TAILNET_PORT || grep -qsE "^HERDR_TAILSCALE_PORT='?$TAILNET_PORT'?$" "$WHISTLE_RELAYS"/*/relay.env; do TAILNET_PORT=$((TAILNET_PORT + 1)); done
    {
        printf "HERDR_RELAY_TOKEN='%s'\n" "$(random_hex16)"
        printf "HERDR_RELAY_INSTANCE_ID='%s'\n" "$(random_hex16)"
        printf "HERDR_RELAY_PORT='%s'\n" "$PORT"
        printf "HERDR_RELAY_PLUGIN_PORT='%s'\n" "$((PORT + 1))"
        printf "HERDR_TAILSCALE_PORT='%s'\n" "$TAILNET_PORT"
        printf "HERDR_SOCKET_PATH='%s'\n" "$SOCKET"
        [ -d "$CLAUDE_DIR" ] && printf "HERDR_CLAUDE_CONFIG_DIRS='%s'\n" "$CLAUDE_DIR"
        [ -d "$AGY_DIR" ] && printf "HERDR_AGY_DATA_DIRS='%s'\n" "$AGY_DIR"
        [ -d "$CODEX_DIR" ] && printf "HERDR_CODEX_CONFIG_DIRS='%s'\n" "$CODEX_DIR"
        [ -d "$GROK_DIR" ] && printf "HERDR_GROK_CONFIG_DIRS='%s'\n" "$GROK_DIR"
        printf "HERDR_PLUGIN_CONFIG_DIR='%s'\n" "$BASE"
        printf "XDG_CACHE_HOME='%s'\n" "$BASE/cache"
        case "$DEFAULT_APNS_GATEWAY" in
            ''|off|none|false) ;;
            *)
                printf "WHISTLE_APNS_GATEWAY='%s'\n" "$DEFAULT_APNS_GATEWAY"
                [ -n "${WHISTLE_APNS_GATEWAY_TOKEN:-}" ] && printf "WHISTLE_APNS_GATEWAY_TOKEN='%s'\n" "$WHISTLE_APNS_GATEWAY_TOKEN"
                ;;
        esac
        case "$TAILSCALE_BIN" in *.exe) printf "HERDR_TAILSCALE_BIN='%s'\n" "$TAILSCALE_BIN" ;; esac
    } > "$ENV_FILE"
    chmod 600 "$ENV_FILE"
    say "Made $NAME's relay: local port $PORT, tailnet port $TAILNET_PORT."
fi

# Start the background service under its own name so it never touches the plugin's default service.
if [ "$OS" = Darwin ]; then
    PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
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
else
    command -v systemctl >/dev/null 2>&1 || fail "systemctl not found. On WSL2, enable systemd=true in /etc/wsl.conf and restart WSL."
    UNIT_DIR="$HOME/.config/systemd/user"
    UNIT_NAME="whistle-relay-$NAME.service"
    UNIT_FILE="$UNIT_DIR/$UNIT_NAME"
    mkdir -p "$UNIT_DIR"
    cat > "$UNIT_FILE" <<UNIT
[Unit]
Description=Whistle relay for Herdr session $NAME
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=$RELAY_DIR
Environment=HERDR_RELAY_ENV=$ENV_FILE
ExecStart=$SERVICE_SCRIPT
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
UNIT
    chmod 600 "$UNIT_FILE"
    systemctl --user daemon-reload
    systemctl --user enable "$UNIT_NAME" >/dev/null 2>&1
    systemctl --user restart "$UNIT_NAME"
fi

ready=no
for _ in $(seq 1 "$READY_SECONDS"); do
    if curl -fsS --max-time 2 "http://127.0.0.1:$PORT/readyz" >/dev/null 2>&1; then ready=yes; break; fi
    sleep 1
done
if [ "$ready" != yes ]; then
    if [ "$OS" = Darwin ]; then
        fail "$NAME's relay did not come up within $READY_SECONDS seconds. Its log: $BASE/service.err"
    else
        fail "$NAME's relay did not come up within $READY_SECONDS seconds. Check: journalctl --user -u whistle-relay-$NAME.service -n 40"
    fi
fi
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
if [ -n "$RUN_BY_AGENT" ]; then
    # Drawn here, the code (or PNG path) would go into the agent's conversation, which leaves this computer.
    say ""
    say "The pairing code is not shown here: this was run by $RUN_BY_AGENT, and what it runs goes into its conversation. To pair, run  whistle pair $NAME  in your own terminal app."
    exit 0
elif [ "$OS" = Darwin ]; then
    PICTURE="$BASE/pair.png"
    swift - "$LINK" "$PICTURE" <<'SWIFT' 2>"$BASE/draw.err" || fail "Could not draw the pairing code. Why: $BASE/draw.err"
import CoreGraphics
import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation
import ImageIO
import UniformTypeIdentifiers
let args = CommandLine.arguments
let filter = CIFilter.qrCodeGenerator()
filter.message = Data(args[1].utf8)
filter.correctionLevel = "M"
guard let raw = filter.outputImage else { exit(1) }
let scale: CGFloat = 14
let pad = Int(4 * scale)
let qrW = Int(raw.extent.width * scale)
let qrH = Int(raw.extent.height * scale)
let fullW = qrW + pad * 2
let fullH = qrH + pad * 2
let ciContext = CIContext(options: [.useSoftwareRenderer: false])
guard let qrCG = ciContext.createCGImage(raw, from: raw.extent),
      let cgCtx = CGContext(data: nil, width: fullW, height: fullH, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
else { exit(1) }
cgCtx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
cgCtx.fill(CGRect(x: 0, y: 0, width: fullW, height: fullH))
cgCtx.interpolationQuality = .none
cgCtx.draw(qrCG, in: CGRect(x: pad, y: pad, width: qrW, height: qrH))
guard let image = cgCtx.makeImage(),
      let out = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[2]) as CFURL, UTType.png.identifier as CFString, 1, nil)
else { exit(1) }
CGImageDestinationAddImage(out, image, nil)
exit(CGImageDestinationFinalize(out) ? 0 : 1)
SWIFT
    chmod 600 "$PICTURE"
    open "$PICTURE"
    say ""
    say "The pairing QR PNG for $NAME is open on the screen ($PICTURE). In Whistle (iOS or Android): Add another, then scan it."
elif command -v qrencode >/dev/null 2>&1; then
    PICTURE="$BASE/pair.png"
    qrencode -t PNG -m 4 -s 14 -l M -o "$PICTURE" -- "$LINK" || fail "Could not render the pairing QR PNG with qrencode."
    chmod 600 "$PICTURE"
    say ""
    say "Saved pairing QR PNG for $NAME (iOS or Android): $PICTURE"
    command -v xdg-open >/dev/null 2>&1 && xdg-open "$PICTURE" >/dev/null 2>&1 || true
else
    COLS="$(tput cols 2>/dev/null || echo 80)"
    say ""
    if "$RELAY" qr --columns "$COLS" "$LINK" 2>/dev/null; then
        say ""
        say "Scan the pairing code above in Whistle (iOS or Android): Add another, then scan it."
    else
        say "Open or paste this private setup link in Whistle (do not share screenshots):"
        say "  $LINK"
    fi
fi
say "It pairs one phone within 10 minutes. Run this again for a fresh one."
