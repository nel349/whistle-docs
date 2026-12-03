#!/usr/bin/env bash
# Sets up this Mac for Whistle (W8): checks each piece the phone needs, fixes what it safely can,
# and says what it found and what it changed. Run it again at any time; what is right is left alone.
#
#   whistle-setup.sh           check and fix
#   whistle-setup.sh --check   only check; nothing is changed
#
# What it cannot do for you, it says how to do: installing Herdr, the relay or Tailscale, and
# signing in to Tailscale, which needs its own app.
set -uo pipefail

CHECK_ONLY=no
[ "${1:-}" = "--check" ] && CHECK_ONLY=yes

HERE="$(cd "$(dirname "$0")" && pwd)"
RELAY="$HOME/.local/share/herdr-mobile-relay/current/herdr-mobile-relay"
WHISTLE_RELAYS="${XDG_CONFIG_HOME:-$HOME/.config}/whistle/relays"
STATUS_LINE="$HERE/statusline.sh"
problems=0

ok()   { printf '✓ %s\n' "$*"; }
todo() { printf '✗ %s\n' "$*"; problems=$((problems + 1)); }
did()  { printf '→ %s\n' "$*"; }

# 1. Herdr, which runs the sessions.
if command -v herdr >/dev/null 2>&1; then
    ok "Herdr $(herdr --version 2>/dev/null | awk '{print $2}') is installed"
else
    todo "Herdr is not installed. Install it: curl -fsSL https://herdr.dev/install.sh | sh"
fi

# 2. The relay, which the phone talks to.
if [ -x "$RELAY" ]; then
    ok "The relay is installed ($("$RELAY" version 2>/dev/null | head -1))"
else
    todo "The relay is not installed. Install it: herdr plugin install 0cv/herdr-mobile-relay"
fi

# 3. Tailscale, the private network between the phone and this Mac.
if ! command -v tailscale >/dev/null 2>&1; then
    todo "Tailscale is not installed. Install it from https://tailscale.com/download, then sign in, on this Mac and on the iPhone"
elif tailscale status >/dev/null 2>&1; then
    ok "Tailscale is signed in"
else
    todo "Tailscale is installed but not signed in. Open Tailscale and sign in, with the same account as on the iPhone"
fi

# 4. Claude's status line, which tells the phone how full a session is and how much of the plan is used.
for dir in "$HOME/.claude" "$HOME"/.claude-*; do
    [ -d "$dir" ] || continue
    settings="$dir/settings.json"
    current="$( [ -f "$settings" ] && jq -r '.statusLine.command // empty' "$settings" 2>/dev/null)"
    if [ "$current" = "$STATUS_LINE" ]; then
        ok "Claude account $(basename "$dir") has Whistle's status line"
    elif [ -n "$current" ]; then
        todo "Claude account $(basename "$dir") has its own status line ($current); it is left alone. The phone reads usage only from Whistle's: $STATUS_LINE"
    elif [ "$CHECK_ONLY" = yes ]; then
        todo "Claude account $(basename "$dir") has no status line; setup would set Whistle's"
    else
        tmp="$(mktemp "$dir/.settings.XXXXXX")"
        if { [ -f "$settings" ] && jq --arg c "$STATUS_LINE" '.statusLine = {"type": "command", "command": $c}' "$settings" || jq -n --arg c "$STATUS_LINE" '{statusLine: {type: "command", command: $c}}'; } > "$tmp" 2>/dev/null; then
            mv "$tmp" "$settings"; did "Claude account $(basename "$dir"): Whistle's status line set"
        else
            rm -f "$tmp"; todo "Claude account $(basename "$dir"): could not set the status line in $settings"
        fi
    fi
done

# 5. Each Herdr session: its detection rules current, and a relay of its own.
if command -v herdr >/dev/null 2>&1; then
    while read -r name status _; do
        [ "$status" = running ] || continue
        session=(); [ "$name" = default ] || session=(--session "$name")
        # A Herdr running since before the local detection rules were written never loads them,
        # and a session asking something then looks idle to the phone (W81).
        rules="$(herdr ${session[@]+"${session[@]}"} server agent-manifests 2>/dev/null | grep -E '^\S*\s*claude\s' || true)"
        if [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/herdr/agent-detection/claude.toml" ] && ! grep -q 'local override' <<<"$rules"; then
            if [ "$CHECK_ONLY" = yes ]; then
                todo "Herdr session $name has not loaded the local Claude rules; setup would reload them"
            elif herdr ${session[@]+"${session[@]}"} server reload-agent-manifests >/dev/null 2>&1; then
                did "Herdr session $name: local Claude rules loaded, without stopping it"
            else
                todo "Herdr session $name: the local Claude rules could not be loaded"
            fi
        else
            ok "Herdr session $name has current detection rules"
        fi
        if [ "$name" = default ]; then
            if launchctl list 2>/dev/null | grep -q 'com.herdr-mobile-relay.service'; then
                ok "Herdr session default has its relay; pair from Herdr: Tailscale, then Show QR"
            else
                todo "Herdr session default has no relay running; start it from Herdr's relay plugin"
            fi
        elif [ -f "$WHISTLE_RELAYS/$name/relay.env" ]; then
            ok "Herdr session $name has its relay; pair again with: $HERE/add-herdr-session.sh $name"
        else
            todo "Herdr session $name has no relay; give it one, and show its pairing code: $HERE/add-herdr-session.sh $name"
        fi
    done < <(herdr session list 2>/dev/null | tail -n +2)
fi

if [ "$problems" -eq 0 ]; then
    printf '\nThis Mac is ready for Whistle.\n'
else
    printf '\n%s thing(s) above still need doing.\n' "$problems"
fi
[ "$problems" -eq 0 ]
