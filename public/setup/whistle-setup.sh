#!/usr/bin/env bash
# Sets up this machine (macOS, Linux, or Windows WSL2) for Whistle (W8 / W91):
# checks each piece the phone needs, fixes what it safely can, and says what it found
# and what it changed. Run it again at any time; what is right is left alone.
#
#   whistle-setup.sh           check and fix: installs Herdr and the relay if they are missing,
#                              and puts the relay on Tailscale in the background
#   whistle-setup.sh --pair    the same, then shows the phone's pairing code when all is ready
#   whistle-setup.sh --check   only check; nothing is changed
#
# Tailscale is installed with Homebrew on a Mac that has it, else with Tailscale's signed installer,
# and with Tailscale's install script on Linux. What it cannot do for you, it says how to do:
# installing Tailscale on Windows, and signing in to Tailscale, which is the person's own step.
set -uo pipefail

CHECK_ONLY=no
PAIR_NOW=no
for arg in "$@"; do
    case "$arg" in
        --check) CHECK_ONLY=yes ;;
        --pair) PAIR_NOW=yes ;;
        *) printf 'whistle setup: unknown option %s\n' "$arg" >&2; exit 2 ;;
    esac
done
# Herdr's installer puts it here; a fresh install is not on PATH until a new shell.
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
# A question can be asked only with a terminal to answer it in.
HAS_TTY=no
[ -t 0 ] && HAS_TTY=yes

HERE="$(cd "$(dirname "$0")" && pwd)"
OS="$(uname -s)"
IS_WSL=no
if [ "$OS" = Linux ]; then
    if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
        IS_WSL=yes
    fi
fi

RELAY="${HERDR_RELAY_BIN:-${XDG_DATA_HOME:-$HOME/.local/share}/herdr-mobile-relay/current/herdr-mobile-relay}"
# The relay's own scripts, shipped inside its verified release beside the binary.
RELAY_SCRIPTS="$(dirname "$RELAY")/relay"
RELAY_REPO="nel349/herdr-mobile-relay"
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
elif [ "$CHECK_ONLY" = yes ]; then
    todo "Herdr is not installed; setup would install it"
else
    did "Installing Herdr from https://herdr.dev"
    if curl -fsSL https://herdr.dev/install.sh | sh && command -v herdr >/dev/null 2>&1; then
        did "Herdr $(herdr --version 2>/dev/null | awk '{print $2}') installed"
    else
        todo "Herdr could not be installed. Install it: curl -fsSL https://herdr.dev/install.sh | sh"
    fi
fi

# 2. The relay, which the phone talks to. Installed as a Herdr plugin, without its menu:
# the steps below put it on Tailscale and show the pairing code.
if [ -x "$RELAY" ]; then
    ok "The relay is installed ($("$RELAY" version 2>/dev/null | head -1))"
elif [ "$CHECK_ONLY" = yes ]; then
    todo "The relay is not installed; setup would install it"
elif ! command -v herdr >/dev/null 2>&1; then
    todo "The relay needs Herdr first; run whistle setup again once Herdr is installed"
else
    did "Installing the relay ($RELAY_REPO)"
    if HERDR_MOBILE_RELAY_NO_AUTO_SETUP=1 herdr plugin install -y "$RELAY_REPO" && [ -x "$RELAY" ]; then
        did "The relay is installed ($("$RELAY" version 2>/dev/null | head -1))"
    else
        todo "The relay could not be installed. Install it: herdr plugin install $RELAY_REPO"
    fi
fi

# 3. Tailscale, the private network between the phone and this machine.
TAILSCALE_READY=no
OPERATOR="${USER:-$(id -un)}"
# The command, where each kind of install keeps it: on PATH, or inside the Mac app.
tailscale_cli() {
    local candidate
    for candidate in "$(command -v tailscale 2>/dev/null)" /Applications/Tailscale.app/Contents/MacOS/Tailscale "$HOME/Applications/Tailscale.app/Contents/MacOS/Tailscale"; do
        [ -n "$candidate" ] && [ -x "$candidate" ] && { printf '%s\n' "$candidate"; return 0; }
    done
    return 1
}
# On Linux, signing in is started here and finished by the person, at the link Tailscale prints.
linux_tailscale_sign_in() {
    did "Signing this machine in to Tailscale. Open the link below and sign in with the same account as on your iPhone"
    sudo tailscale up && sudo tailscale set --operator="$OPERATOR" && tailscale status >/dev/null 2>&1
}
# On a Mac, signing in happens in the Tailscale app: open it and wait, up to 5 minutes, for the
# person to sign in there.
mac_tailscale_sign_in() {
    local cli waited=0
    did "Opening Tailscale. Sign in there with the same account as on your iPhone; this waits up to 5 minutes"
    open -a Tailscale 2>/dev/null || return 1
    while [ "$waited" -lt 300 ]; do
        cli="$(tailscale_cli)" && "$cli" status >/dev/null 2>&1 && return 0
        sleep 5; waited=$((waited + 5))
    done
    return 1
}
# Without Homebrew: Tailscale's own installer for macOS, checked against its published checksum
# and Tailscale's Developer ID signature before it is installed (it asks for the password).
TAILSCALE_PKGS="https://pkgs.tailscale.com/stable"
TAILSCALE_SIGNER="Developer ID Installer: Tailscale Inc. (W5364U7YZB)"
mac_tailscale_pkg_install() {
    local name work status=1
    name="$(curl -fsSL --max-time 30 "$TAILSCALE_PKGS/?mode=json" | grep -o '"universal-package": *"[^"]*"' | sed 's/.*"\([^"]*\)"$/\1/')"
    case "$name" in Tailscale-*-macos.pkg) ;; *) return 1 ;; esac
    work="$(mktemp -d)"
    if curl -fsSL --max-time 300 -o "$work/$name" "$TAILSCALE_PKGS/$name" \
        && [ "$(shasum -a 256 "$work/$name" | awk '{print $1}')" = "$(curl -fsSL --max-time 30 "$TAILSCALE_PKGS/$name.sha256" | awk '{print $1}')" ] \
        && /usr/sbin/pkgutil --check-signature "$work/$name" | grep -qF "$TAILSCALE_SIGNER" \
        && sudo /usr/sbin/installer -pkg "$work/$name" -target /; then
        status=0
    fi
    rm -rf "$work"
    return "$status"
}
check_tailscale() {
    local cli
    if cli="$(tailscale_cli)"; then
        if "$cli" status >/dev/null 2>&1; then
            ok "Tailscale is signed in"
            TAILSCALE_READY=yes
        elif [ "$OS" = Darwin ] && [ "$CHECK_ONLY" = no ] && [ "$HAS_TTY" = yes ] && mac_tailscale_sign_in; then
            did "Tailscale is signed in"
            TAILSCALE_READY=yes
        elif [ "$OS" = Darwin ]; then
            todo "Tailscale is installed but not signed in. Open Tailscale and sign in, with the same account as on the iPhone, then run whistle setup again"
        elif [ "$CHECK_ONLY" = no ] && [ "$HAS_TTY" = yes ] && [ "$IS_WSL" = no ] && linux_tailscale_sign_in; then
            did "Tailscale is signed in"
            TAILSCALE_READY=yes
        else
            todo "Tailscale is installed but not signed in. Run: sudo tailscale up && sudo tailscale set --operator=$OPERATOR"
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
                TAILSCALE_READY=yes
            else
                todo "Windows Tailscale is installed but not signed in. Open Tailscale on Windows and sign in with the same account as your iPhone"
            fi
            return
        fi
        todo "Tailscale is not installed in WSL2 or Windows. Install Tailscale on Windows (https://tailscale.com/download) with WSL mirrored networking, or install Linux Tailscale inside WSL2"
        return
    fi

    if [ "$OS" = Darwin ]; then
        if [ "$CHECK_ONLY" = yes ]; then
            todo "Tailscale is not installed; setup would install it (with Homebrew if this Mac has it, else Tailscale's signed installer)"
        elif [ "$HAS_TTY" = no ]; then
            todo "Tailscale is not installed. Run whistle setup in a terminal, or install it from https://tailscale.com/download, then sign in"
        else
            if command -v brew >/dev/null 2>&1; then
                did "Installing Tailscale with Homebrew (brew install --cask tailscale-app)"
                # No auto-update: an unrelated Homebrew update can stall or fail the install.
                HOMEBREW_NO_AUTO_UPDATE=1 brew install --cask tailscale-app
            fi
            # Without Homebrew, or when Homebrew could not install it: Tailscale's own installer.
            if ! tailscale_cli >/dev/null; then
                did "Installing Tailscale from tailscale.com (checked against its checksum and Tailscale's signature; it asks for your password)"
                mac_tailscale_pkg_install
            fi
            if ! tailscale_cli >/dev/null; then
                todo "Tailscale could not be installed. Install it from https://tailscale.com/download, then run whistle setup again"
            elif mac_tailscale_sign_in; then
                did "Tailscale is installed and signed in"
                TAILSCALE_READY=yes
            else
                todo "Tailscale is installed but not signed in. Open Tailscale and sign in, with the same account as on the iPhone, then run whistle setup again"
            fi
        fi
    elif [ "$CHECK_ONLY" = yes ]; then
        todo "Tailscale is not installed; setup would install it and start signing in"
    elif [ "$HAS_TTY" = no ]; then
        todo "Tailscale is not installed. Run whistle setup in a terminal, or install it: curl -fsSL https://tailscale.com/install.sh | sh"
    else
        did "Installing Tailscale from https://tailscale.com (it asks for your password)"
        if ! curl -fsSL https://tailscale.com/install.sh | sh || ! command -v tailscale >/dev/null 2>&1; then
            todo "Tailscale could not be installed. Install it from https://tailscale.com/download/linux, then run whistle setup again"
        elif linux_tailscale_sign_in; then
            did "Tailscale is installed and signed in"
            TAILSCALE_READY=yes
        else
            todo "Tailscale is installed but not signed in. Run: sudo tailscale up && sudo tailscale set --operator=$OPERATOR, then whistle setup again"
        fi
    fi
}
check_tailscale

default_relay_running() {
    if [ "$OS" = Darwin ]; then
        # Asked by name: piping `launchctl list` into grep -q fails at random under pipefail.
        launchctl print "gui/$(id -u)/com.herdr-mobile-relay.service" >/dev/null 2>&1
    else
        systemctl --user is-active --quiet herdr-mobile-relay.service 2>/dev/null \
            || curl -fsS --max-time 2 "http://127.0.0.1:${HERDR_RELAY_PORT:-8375}/readyz" >/dev/null 2>&1
    fi
}

# 3b. The relay running in the background, on Tailscale, for the main Herdr session.
if default_relay_running; then
    ok "The relay runs in the background"
elif [ ! -x "$RELAY_SCRIPTS/tailscale-setup.sh" ] || [ "$TAILSCALE_READY" = no ]; then
    todo "The relay is not running yet; it starts once the relay is installed and Tailscale is signed in"
elif [ "$CHECK_ONLY" = yes ]; then
    todo "The relay is not running; setup would start it on Tailscale"
elif [ "$HAS_TTY" = no ]; then
    todo "The relay is not running; run whistle setup in a terminal to start it on Tailscale"
elif bash "$RELAY_SCRIPTS/tailscale-setup.sh"; then
    did "The relay runs in the background, on Tailscale"
else
    todo "The relay did not start on Tailscale; see the lines above, then run whistle setup again"
fi

# 4. Claude's status line, which tells the phone how full a session is and how much of the plan is used.
if command -v jq >/dev/null 2>&1; then
    for dir in "$HOME/.claude" "$HOME"/.claude-*; do
        [ -d "$dir" ] || continue
        settings="$dir/settings.json"
        current="$( [ -f "$settings" ] && jq -r '.statusLine.command // empty' "$settings" 2>/dev/null)"
        # A settings file that cannot be read, or is not valid JSON, is reported and left alone:
        # writing a fresh one would lose everything else in it.
        if [ -f "$settings" ] && ! jq empty "$settings" >/dev/null 2>&1; then
            todo "Claude account $(basename "$dir"): could not read $settings (not readable, or not valid JSON); it is left alone"
        elif [ "$current" = "$STATUS_LINE" ]; then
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
        if [ -f "$agy_settings" ] && ! jq empty "$agy_settings" >/dev/null 2>&1; then
            todo "Antigravity CLI: could not read $agy_settings (not readable, or not valid JSON); it is left alone"
        elif [ "$agy_current" = "$STATUS_LINE" ] && [ "$agy_enabled" = "true" ]; then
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
                ok "Herdr session default has its relay; show its pairing code with: whistle setup --pair"
            else
                todo "Herdr session default has no relay running; run whistle setup in a terminal to start it on Tailscale"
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
    printf '\n%s thing(s) above still need doing. Then run the same command again.\n' "$problems"
fi

# The phone's pairing code for the main Herdr session, drawn in this terminal. It works once,
# within 10 minutes; showing it again makes a fresh one.
if [ "$PAIR_NOW" = yes ] && [ "$problems" -eq 0 ]; then
    printf '\nOn your iPhone, open Whistle and scan this code.\n\n'
    HERDR_SETUP_MENU=1 bash "$RELAY_SCRIPTS/plugin-setup-link.sh" || { printf 'The pairing code could not be shown. Run: whistle setup --pair\n'; problems=1; }
fi
[ "$problems" -eq 0 ]
