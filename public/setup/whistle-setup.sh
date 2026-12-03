#!/usr/bin/env bash
# Sets up this machine (macOS, Linux, or Windows WSL2) for Whistle (W8 / W91):
# checks each piece the phone needs, fixes what it safely can, and says what it found
# and what it changed. Run it again at any time; what is right is left alone.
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
OS="$(uname -s)"
IS_WSL=no
if [ "$OS" = Linux ]; then
    if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
        IS_WSL=yes
    fi
fi

RELAY="${HERDR_RELAY_BIN:-${XDG_DATA_HOME:-$HOME/.local/share}/herdr-mobile-relay/current/herdr-mobile-relay}"
WHISTLE_RELAYS="${XDG_CONFIG_HOME:-$HOME/.config}/whistle/relays"
STATUS_LINE="$HERE/statusline.sh"
# How to pair a session: the `whistle` command when it is this install, else the script itself.
PAIR="$HERE/add-herdr-session.sh"
if command -v whistle >/dev/null 2>&1 && [ -x "$HERE/whistle" ] \
    && [ "$(cd "$(dirname "$(readlink "$(command -v whistle)" || command -v whistle)")" && pwd)" = "$HERE" ]; then
    PAIR="whistle pair"
fi
problems=0

ok()   { printf '✓ %s\n' "$*"; }
todo() { printf '✗ %s\n' "$*"; problems=$((problems + 1)); }
did()  { printf '→ %s\n' "$*"; }

# 0. Basic tools + WSL2 systemd check.
for tool in curl git jq; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        if [ "$OS" = Darwin ]; then
            todo "$tool is not installed. Install it: brew install $tool"
        else
            todo "$tool is not installed. Install it: sudo apt-get update && sudo apt-get install -y $tool"
        fi
    fi
done

if [ "$IS_WSL" = yes ]; then
    if [ -d /run/systemd/system ] && systemctl --user status >/dev/null 2>&1; then
        ok "WSL2 systemd user services are active (${WSL_DISTRO_NAME:-WSL2})"
    else
        todo "WSL2 systemd is not active. Add '[boot]\\nsystemd=true' to /etc/wsl.conf, run 'wsl --shutdown' in PowerShell, and reopen WSL"
    fi
fi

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
    todo "The relay is not installed. Install it: herdr plugin install nel349/herdr-mobile-relay"
fi

# 3. Tailscale, the private network between the phone and this machine.
check_tailscale() {
    if command -v tailscale >/dev/null 2>&1; then
        if tailscale status >/dev/null 2>&1; then
            ok "Tailscale is signed in"
        else
            if [ "$OS" = Darwin ]; then
                todo "Tailscale is installed but not signed in. Open Tailscale and sign in, with the same account as on the iPhone"
            else
                todo "Tailscale is installed but not signed in. Run: sudo tailscale up && sudo tailscale set --operator=${USER:-$(id -un)}"
            fi
        fi
        return
    fi

    if [ "$IS_WSL" = yes ]; then
        local win_ts=""
        if command -v tailscale.exe >/dev/null 2>&1; then
            win_ts="tailscale.exe"
        elif [ -x "/mnt/c/Program Files/Tailscale/tailscale.exe" ]; then
            win_ts="/mnt/c/Program Files/Tailscale/tailscale.exe"
        fi
        if [ -n "$win_ts" ]; then
            if "$win_ts" status >/dev/null 2>&1; then
                ok "Windows Tailscale is signed in (using host tailscale.exe; ensure networkingMode=mirrored in %USERPROFILE%\\.wslconfig so Tailscale Serve reaches WSL localhost)"
            else
                todo "Windows Tailscale is installed but not signed in. Open Tailscale on Windows and sign in with the same account as your iPhone"
            fi
            return
        fi
        todo "Tailscale is not installed in WSL2 or Windows. Install Tailscale on Windows (https://tailscale.com/download) with WSL mirrored networking, or install Linux Tailscale inside WSL2"
        return
    fi

    if [ "$OS" = Darwin ]; then
        todo "Tailscale is not installed. Install it from https://tailscale.com/download, then sign in, on this Mac and on the iPhone"
    else
        todo "Tailscale is not installed. Install it from https://tailscale.com/download/linux, then run: sudo tailscale up && sudo tailscale set --operator=${USER:-$(id -un)}"
    fi
}
check_tailscale

# 4. Claude's status line, which tells the phone how full a session is and how much of the plan is used.
if command -v jq >/dev/null 2>&1; then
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
fi

# 4b. Antigravity CLI's Herdr integration hook and status line, so the relay reads its chat feed and Whistle reads its context usage.
if command -v agy >/dev/null 2>&1 && command -v herdr >/dev/null 2>&1; then
    agy_hook="$(herdr integration status 2>/dev/null | grep -E '^antigravity-cli:' || true)"
    if grep -q 'current' <<<"$agy_hook"; then
        ok "Antigravity CLI has Herdr's integration hook"
    elif [ "$CHECK_ONLY" = yes ]; then
        todo "Antigravity CLI has no Herdr integration hook; setup would install it"
    elif herdr integration install antigravity-cli >/dev/null 2>&1; then
        did "Antigravity CLI: Herdr integration hook installed (restart running agy sessions to attach their chat feed)"
    else
        todo "Antigravity CLI: could not install Herdr's integration hook (run: herdr integration install antigravity-cli)"
    fi
    agy_dir="$HOME/.gemini/antigravity-cli"
    if [ -d "$agy_dir" ] && command -v jq >/dev/null 2>&1; then
        agy_settings="$agy_dir/settings.json"
        agy_current="$( [ -f "$agy_settings" ] && jq -r '.statusLine.command // empty' "$agy_settings" 2>/dev/null)"
        agy_enabled="$( [ -f "$agy_settings" ] && jq -r 'if .statusLine.enabled == false then "false" else "true" end' "$agy_settings" 2>/dev/null)"
        if [ "$agy_current" = "$STATUS_LINE" ] && [ "$agy_enabled" = "true" ]; then
            ok "Antigravity CLI has Whistle's status line"
        elif [ -n "$agy_current" ] && [ "$agy_current" != "$STATUS_LINE" ]; then
            todo "Antigravity CLI has its own status line ($agy_current); it is left alone. The phone reads context usage only from Whistle's: $STATUS_LINE"
        elif [ "$CHECK_ONLY" = yes ]; then
            todo "Antigravity CLI has no active Whistle status line; setup would enable it"
        else
            tmp="$(mktemp "$agy_dir/.settings.XXXXXX")"
            if { [ -f "$agy_settings" ] && jq --arg c "$STATUS_LINE" '.statusLine = {"type": "command", "command": $c, "enabled": true, "stack_with_default": true}' "$agy_settings" || jq -n --arg c "$STATUS_LINE" '{statusLine: {type: "command", command: $c, enabled: true, stack_with_default: true}}'; } > "$tmp" 2>/dev/null; then
                mv "$tmp" "$agy_settings"; did "Antigravity CLI: Whistle's status line enabled (stacked with default)"
            else
                rm -f "$tmp"; todo "Antigravity CLI: could not set the status line in $agy_settings"
            fi
        fi
    fi
fi

# 4c. Shareable skills registry across Claude Code, Antigravity CLI, and Codex.
if [ -x "$HERE/sync-skills.sh" ]; then
    WHISTLE_CFG="${XDG_CONFIG_HOME:-$HOME/.config}/whistle"
    if [ "$CHECK_ONLY" = yes ]; then
        if [ ! -x "$WHISTLE_CFG/sync-skills.sh" ] || grep -q 'would link' <<<"$("$HERE/sync-skills.sh" --check 2>/dev/null)"; then
            todo "Skills sync helper or shared skills are not yet up to date; setup would sync them"
        else
            ok "Skills are synced across CLIs"
        fi
    else
        mkdir -p "$WHISTLE_CFG"
        ln -sf "$HERE/sync-skills.sh" "$WHISTLE_CFG/sync-skills.sh"
        "$WHISTLE_CFG/sync-skills.sh" >/dev/null 2>&1 && did "Skills synced and registry updated (~/whistle-skills-registry.json)" \
            || todo "Could not sync skills via $WHISTLE_CFG/sync-skills.sh"
    fi
fi

default_relay_running() {
    if [ "$OS" = Darwin ]; then
        # Asked by name: piping `launchctl list` into grep -q fails at random under pipefail.
        launchctl print "gui/$(id -u)/com.herdr-mobile-relay.service" >/dev/null 2>&1
    else
        systemctl --user is-active --quiet herdr-mobile-relay.service 2>/dev/null \
            || curl -fsS --max-time 2 "http://127.0.0.1:${HERDR_RELAY_PORT:-8375}/readyz" >/dev/null 2>&1
    fi
}

# 5. Each Herdr session: its detection rules current, and a relay of its own.
if command -v herdr >/dev/null 2>&1; then
    while read -r name status _; do
        [ "$status" = running ] || continue
        session=(); [ "$name" = default ] || session=(--session "$name")
        # A Herdr running since before local detection rules were written never loads them,
        # and a session asking something then looks idle to the phone (W81 / W104).
        manifests="$(herdr ${session[@]+"${session[@]}"} server agent-manifests 2>/dev/null || true)"
        needs_reload=no
        for rule_agent in claude agy; do
            rule_file="${XDG_CONFIG_HOME:-$HOME/.config}/herdr/agent-detection/$rule_agent.toml"
            [ -f "$rule_file" ] || continue
            rule_line="$(printf '%s\n' "$manifests" | grep -E "^\S*\s*${rule_agent}\s" || true)"
            if ! grep -q 'local override' <<<"$rule_line"; then
                needs_reload=yes
            fi
        done
        if [ "$needs_reload" = yes ]; then
            if [ "$CHECK_ONLY" = yes ]; then
                todo "Herdr session $name has not loaded local agent detection rules; setup would reload them"
            elif herdr ${session[@]+"${session[@]}"} server reload-agent-manifests >/dev/null 2>&1; then
                did "Herdr session $name: local agent detection rules loaded, without stopping it"
            else
                todo "Herdr session $name: local agent detection rules could not be loaded"
            fi
        else
            ok "Herdr session $name has current detection rules"
        fi
        if [ "$name" = default ]; then
            if default_relay_running; then
                ok "Herdr session default has its relay; pair from Herdr: Tailscale, then Show QR"
            else
                todo "Herdr session default has no relay running; start it from Herdr's relay plugin (Tailscale -> Always on Tailscale)"
            fi
        elif [ -f "$WHISTLE_RELAYS/$name/relay.env" ]; then
            ok "Herdr session $name has its relay; pair again with: $PAIR $name"
        else
            todo "Herdr session $name has no relay; give it one, and show its pairing code: $PAIR $name"
        fi
    done < <(herdr session list 2>/dev/null | tail -n +2)
fi

if [ "$problems" -eq 0 ]; then
    if [ "$OS" = Darwin ]; then
        printf '\nThis Mac is ready for Whistle.\n'
    elif [ "$IS_WSL" = yes ]; then
        printf '\nThis WSL2 environment is ready for Whistle.\n'
    else
        printf '\nThis Linux machine is ready for Whistle.\n'
    fi
else
    printf '\n%s thing(s) above still need doing.\n' "$problems"
fi
[ "$problems" -eq 0 ]
