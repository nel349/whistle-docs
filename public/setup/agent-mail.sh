#!/usr/bin/env bash
# agent-mail: coding agent sessions message each other, on this computer and across your other
# computers on Tailscale. Part of Whistle's laptop setup, on by default; this is its switch.
#
#   agent-mail.sh install   install or update it (whistle setup runs this unless it is off)
#   agent-mail.sh on        turn it on, and install it
#   agent-mail.sh off       turn it off: remove its scripts, its skill and any waiting messages
#   agent-mail.sh status    on or off, this computer's name for mail, and waiting messages
#   agent-mail.sh check     exit 0 when it is installed and current, 1 when not, 2 when off, 3 when
#                           installed but your other computers cannot deliver here yet (says why)
#
# Messages live in ~/.agent-mail, a hidden folder only you can read, and are deleted once read or
# after 7 days. Your other computers deliver through this computer's Whistle relay: Tailscale
# publishes only its /mail route, on one port, and the relay accepts mail only from your own
# Tailscale account. See agent-mail-SKILL.md.
set -euo pipefail
umask 077

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="${AGENT_MAIL_HOME:-$HOME/.agent-mail}"
OFF_FLAG="${XDG_CONFIG_HOME:-$HOME/.config}/whistle/agent-mail-off"
SKILL_DIRS=("$HOME/.claude/skills/agent-mail" "$HOME/.agents/skills/agent-mail")
SCRIPTS=(send receive watch next whoami names pick tailscale-cli)
MAIL_PORT="$(sed -n 's/^mail_port=//p' "$HERE/agent-mail-send")"
RELAY_PORT="${HERDR_RELAY_PORT:-8375}"
MAIL_TARGET="http://127.0.0.1:$RELAY_PORT/mail"

is_ours() { [ -f "$1/SKILL.md" ] && grep -q '^source: whistle$' "$1/SKILL.md"; }

current() {
    local s d
    for s in "${SCRIPTS[@]}"; do cmp -s "$HERE/agent-mail-$s" "$ROOT/bin/$s" || return 1; done
    for d in "${SKILL_DIRS[@]}"; do
        # The user's own skill of the same name is left alone, so it does not count against this.
        if [ -e "$d/SKILL.md" ] && ! is_ours "$d"; then continue; fi
        cmp -s "$HERE/agent-mail-SKILL.md" "$d/SKILL.md" || return 1
    done
}

install_mail() {
    local s d
    mkdir -p "$ROOT/bin"; chmod 700 "$ROOT"
    for s in "${SCRIPTS[@]}"; do command install -m 700 "$HERE/agent-mail-$s" "$ROOT/bin/$s"; done
    for d in "${SKILL_DIRS[@]}"; do
        # A skill of the same name that Whistle did not put there is the user's own: left alone.
        if [ -e "$d/SKILL.md" ] && ! is_ours "$d" && ! cmp -s "$HERE/agent-mail-SKILL.md" "$d/SKILL.md"; then
            echo "agent-mail: $d holds a skill of your own; it is left alone" >&2
            continue
        fi
        mkdir -p "$d"
        (umask 022; cp "$HERE/agent-mail-SKILL.md" "$d/SKILL.md.tmp" && mv "$d/SKILL.md.tmp" "$d/SKILL.md")
    done
}

remove_mail() {
    local s d
    for s in "${SCRIPTS[@]}"; do rm -f "$ROOT/bin/$s"; done
    rmdir "$ROOT/bin" 2>/dev/null || true
    for d in "${SKILL_DIRS[@]}"; do
        if [ -L "$d" ]; then
            # A link to the other skill folder: that folder is handled on its own.
            continue
        elif is_ours "$d"; then
            rm -f "$d/SKILL.md"; rmdir "$d" 2>/dev/null || true
        fi
    done
    # Mail is for delivery only: what waits is removed with it.
    find "$ROOT" -mindepth 2 \( -path '*/inbox/*' -o -path '*/.outbox/*' -o -path '*/.taildrop/*' \) -type f -exec rm -f {} + 2>/dev/null || true
}

tailscale_cli() { "$HERE/agent-mail-tailscale-cli"; }

# The relay takes mail when it refuses a request that did not come through Tailscale with its own
# JSON answer; an older relay does not know the route.
relay_takes_mail() {
    [ "$(curl -s -o /dev/null --max-time 3 -w '%{http_code} %{content_type}' -X POST "$MAIL_TARGET" 2>/dev/null)" = "403 application/json" ]
}

# ours: this computer's tailnet port publishes the relay's /mail. free: nothing on it. taken: a
# rule that is not ours, left alone. none: Tailscale is not here or not signed in.
route_state() {
    local cli status
    cli="$(tailscale_cli)" || { echo none; return; }
    status="$("$cli" serve status --json 2>/dev/null | tr -d '\r')" || { echo none; return; }
    printf '%s' "$status" | jq -r --arg p "$MAIL_PORT" --arg t "$MAIL_TARGET" '
        if ((.TCP // {})[$p]) == null then "free"
        elif ([(.Web // {}) | to_entries[] | select(.key | endswith(":" + $p)) | .value.Handlers["/mail"].Proxy] | index($t)) != null then "ours"
        else "taken" end' 2>/dev/null || echo none
}

# Why your other computers cannot deliver here, or nothing when they can.
why_unreachable() {
    local cli
    command -v jq >/dev/null 2>&1 || { echo "jq is not installed"; return; }
    cli="$(tailscale_cli)" || { echo "Tailscale is not installed"; return; }
    "$cli" status --json 2>/dev/null | tr -d '\r' | jq -e '.BackendState == "Running"' >/dev/null 2>&1 || { echo "Tailscale is not signed in"; return; }
    case "$(route_state)" in
        ours) relay_takes_mail || echo "the relay is not running, or is too old to take mail" ;;
        taken) echo "tailnet port $MAIL_PORT is used by another Tailscale Serve rule of yours, left alone" ;;
        *) if relay_takes_mail; then echo "the relay's mail route is not published on the tailnet"; else echo "the relay is not running, or is too old to take mail"; fi ;;
    esac
}

publish_route() {
    local cli
    [ "$(route_state)" = free ] && relay_takes_mail || return 0
    cli="$(tailscale_cli)" || return 0
    "$cli" serve --bg --yes --https="$MAIL_PORT" --set-path=/mail "$MAIL_TARGET" >/dev/null 2>&1 \
        || echo "agent-mail: could not publish the relay's mail route on the tailnet" >&2
}

unpublish_route() {
    local cli
    [ "$(route_state)" = ours ] || return 0
    cli="$(tailscale_cli)" || return 0
    "$cli" serve --https="$MAIL_PORT" off >/dev/null 2>&1 || echo "agent-mail: could not remove the mail route from the tailnet" >&2
}

machine_name() {
    local cli
    cli="$("$HERE/agent-mail-tailscale-cli")" || return 1
    "$cli" status --json 2>/dev/null | tr -d '\r' | sed -n 's/.*"DNSName": *"\([^".]*\)\..*/\1/p' | head -1
}

case "${1:-status}" in
    install)
        [ -e "$OFF_FLAG" ] && exit 0
        install_mail
        publish_route ;;
    on)
        rm -f "$OFF_FLAG"
        install_mail
        publish_route
        why="$(why_unreachable)"
        echo "agent-mail is on. Agents here can message sessions on this computer and on your other computers ($(machine_name || echo "Tailscale not signed in")). New agent sessions pick it up."
        [ -z "$why" ] || echo "Your other computers cannot deliver here yet: $why. Run whistle setup to fix it." ;;
    off)
        mkdir -p "$(dirname "$OFF_FLAG")"; : > "$OFF_FLAG"
        unpublish_route
        remove_mail
        echo "agent-mail is off: its scripts, its skill, its tailnet route and any waiting messages are removed. Turn it on again with: whistle mail on" ;;
    status)
        if [ -e "$OFF_FLAG" ]; then echo "agent-mail is off. Turn it on with: whistle mail on"; exit 0; fi
        waiting=$(find "$ROOT" -mindepth 3 -path '*/inbox/*' -type f 2>/dev/null | wc -l | tr -d ' ')
        why="$(why_unreachable)"
        echo "agent-mail is on. This computer's name for mail: $(machine_name || echo "unknown (Tailscale not signed in)"). Messages waiting: $waiting. Turn it off with: whistle mail off"
        if [ -z "$why" ]; then echo "Your other computers can deliver here."; else echo "Your other computers cannot deliver here yet: $why."; fi ;;
    check)
        [ -e "$OFF_FLAG" ] && exit 2
        current || exit 1
        why="$(why_unreachable)"
        [ -z "$why" ] || { echo "$why"; exit 3; } ;;
    *) echo "usage: whistle mail [on|off|status]" >&2; exit 2 ;;
esac
