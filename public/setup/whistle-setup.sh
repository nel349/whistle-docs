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
# A question can be asked only in a terminal the person sees: input and output both on it. Run by a
# coding agent, output is captured and a password prompt would wait unseen, so nothing is asked.
HAS_TTY=no
[ -t 0 ] && [ -t 1 ] && HAS_TTY=yes
# A coding agent can give the commands it runs a terminal of their own (Antigravity CLI does), so
# a terminal alone does not mean the person sees it: what an agent runs ends up in its
# conversation, which leaves this computer. Each agent marks the commands it runs; under one,
# nothing is asked, and the pairing code, a secret, is never shown.
RUN_BY_AGENT=""
for mark in CLAUDECODE:"Claude Code" ANTIGRAVITY_AGENT:"Antigravity CLI" GEMINI_CLI:"Gemini CLI" CODEX_SANDBOX:Codex CODEX_SANDBOX_NETWORK_DISABLED:Codex; do
    [ -n "$(printenv "${mark%%:*}" 2>/dev/null)" ] && { RUN_BY_AGENT="${mark#*:}"; break; }
done
[ -n "$RUN_BY_AGENT" ] && HAS_TTY=no
OWN_TERMINAL="run  curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh  in your own terminal app (not inside a coding agent), since it asks for your password and a sign-in"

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
# The oldest relay release that has everything setup relies on: 0.25.3 takes agent-mail from your
# other computers, 0.25.5 shows agy's permission questions on the phone when it is fitted to it, and
# 0.25.7 starts agy from the phone with the mail folder in its workspace, so reading mail asks nothing,
# and shows agy's question about trusting a new folder on the phone; 0.25.8-rc.3 keeps a new
# session's first message until that folder is trusted, reads agy idle at its prompt as ready, and
# shows the end of the screen for a question it cannot read; 0.25.8-rc.5 finds questions Herdr
# did not flag, and tells a session when agent-mail arrives for it (rc.6: agy too, after its first turn); rc.8 refuses a session name already in use; rc.9 marks the sessions it wakes, so agent-mail's next does not listen there and take the mail first; rc.10 finds a session by any of its names, tells it again when it left mail unread, and tells the sender whether a session is told; rc.11 tells a new session under a name afresh; rc.12 adds remote APNs push notifications.
# An older release is updated; a build of your own (version "dev") is left alone.
RELAY_MIN="0.25.8-rc.20"
WHISTLE_DEFAULT_APNS_GATEWAY="https://whistle-apns-gateway.vercel.app"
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
# The installers' and the relay's own output goes to a log; the person sees one line per step,
# and on a failure the log's last lines and where it is.
SETUP_LOG="${XDG_STATE_HOME:-$HOME/.local/state}/whistle/setup.log"
# Only the person can read it: the relay's first pairing code can land in it.
mkdir -p "$(dirname "$SETUP_LOG")" 2>/dev/null
(umask 077; touch "$SETUP_LOG" 2>/dev/null); chmod 600 "$SETUP_LOG" 2>/dev/null
quietly() {
    local what="$1" status=0
    shift
    printf '\n== %s  %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$what" >>"$SETUP_LOG" 2>/dev/null
    [ -t 1 ] && printf '  %s...' "$what"
    "$@" >>"$SETUP_LOG" 2>&1 || status=$?
    [ -t 1 ] && printf '\r\033[K'
    if [ "$status" -ne 0 ]; then
        printf '  %s did not work. The last lines of its log (%s):\n' "$what" "$SETUP_LOG"
        tail -n 8 "$SETUP_LOG" | sed 's/^/    /'
    fi
    return "$status"
}
# Runs a script whose one confirmation reads only from a terminal, and answers yes: the person
# already asked for this by running setup. The answer is kept open until the script ends, since
# a terminal that sees the end of its input too early drops the answer.
answer_yes() {
    local finished status
    finished="$(mktemp -u)"
    if [ "$OS" = Darwin ]; then
        { printf 'y\n'; while [ ! -e "$finished" ]; do sleep 1; done; } \
            | { script -q /dev/null "$@"; status=$?; touch "$finished"; exit "$status"; }
    else
        { printf 'y\n'; while [ ! -e "$finished" ]; do sleep 1; done; } \
            | { script -qec "$(printf '%q ' "$@")" /dev/null; status=$?; touch "$finished"; exit "$status"; }
    fi
    status=$?
    rm -f "$finished"
    return "$status"
}
# Waits up to 5 minutes for a step the person does elsewhere, showing that it is waiting and how
# long is left, so a wait never looks stuck. Usage: wait_for "what it waits for" command [args]
wait_for() {
    local what="$1" left=300
    shift
    while [ "$left" -gt 0 ]; do
        "$@" && { printf '\r\033[K'; return 0; }
        printf '\r\033[K  Waiting for %s: %d:%02d left (Ctrl-C to stop; run the same line again later)' "$what" $((left / 60)) $((left % 60))
        sleep 5; left=$((left - 5))
    done
    printf '\r\033[K'
    "$@"
}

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
    if [ -d /run/systemd/system ] && systemctl --user show-environment >/dev/null 2>&1; then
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
    if quietly "Installing Herdr from herdr.dev" sh -c 'curl -fsSL https://herdr.dev/install.sh | sh' && command -v herdr >/dev/null 2>&1; then
        did "Herdr $(herdr --version 2>/dev/null | awk '{print $2}') installed"
    else
        todo "Herdr could not be installed. Install it: curl -fsSL https://herdr.dev/install.sh | sh"
    fi
fi

# 2. The relay, which the phone talks to. Installed as a Herdr plugin, without its menu:
# the steps below put it on Tailscale and show the pairing code.
relay_version() { "$RELAY" version 2>/dev/null | awk 'NR == 1 {print $2}'; }
# True when the installed relay is a release, or a release candidate (1.2.3-rc.4), older than
# RELAY_MIN. A release candidate comes before its release: 0.25.8-rc.2 is older than 0.25.8.
relay_outdated() {
    local v; v="$(relay_version)"
    printf '%s\n' "$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-rc\.[1-9][0-9]*)?$' || return 1
    awk -v a="$v" -v b="$RELAY_MIN" 'function rc(v) { return index(v, "-rc.") ? substr(v, index(v, "-rc.") + 4) + 0 : 1000000000 }
        BEGIN { split(a, x, "-"); split(b, y, "-"); split(x[1], p, "."); split(y[1], q, ".")
            for (i = 1; i <= 3; i++) { if (p[i] + 0 < q[i] + 0) exit 0; if (p[i] + 0 > q[i] + 0) exit 1 }
            exit !(rc(a) < rc(b)) }'
}
if [ -x "$RELAY" ] && relay_outdated; then
    if [ "$CHECK_ONLY" = yes ]; then
        todo "The relay $(relay_version) is older than $RELAY_MIN; setup would update it"
    elif ! command -v herdr >/dev/null 2>&1; then
        todo "The relay $(relay_version) is older than $RELAY_MIN, and updating it needs Herdr"
    elif quietly "Updating the relay to the latest release" env HERDR_MOBILE_RELAY_NO_AUTO_SETUP=1 herdr plugin install "$RELAY_REPO" --yes && ! relay_outdated; then
        did "The relay is updated ($("$RELAY" version 2>/dev/null | head -1))"
    else
        todo "The relay could not be updated. Update it: herdr plugin install $RELAY_REPO"
    fi
elif [ -x "$RELAY" ]; then
    ok "The relay is installed ($("$RELAY" version 2>/dev/null | head -1))"
elif [ "$CHECK_ONLY" = yes ]; then
    todo "The relay is not installed; setup would install it"
elif ! command -v herdr >/dev/null 2>&1; then
    todo "The relay needs Herdr first; run whistle setup again once Herdr is installed"
else
    if quietly "Installing the relay ($RELAY_REPO)" env HERDR_MOBILE_RELAY_NO_AUTO_SETUP=1 herdr plugin install "$RELAY_REPO" --yes && [ -x "$RELAY" ]; then
        did "The relay is installed ($("$RELAY" version 2>/dev/null | head -1))"
    else
        todo "The relay could not be installed. Install it: herdr plugin install $RELAY_REPO"
    fi
fi

# 3. Tailscale, the private network between the phone and this machine.
TAILSCALE_READY=no
OPERATOR="${USER:-$(id -un)}"
# The command, where each kind of install keeps it: on PATH, inside the Mac app, or Windows host tailscale.exe from WSL2.
tailscale_cli() {
    local candidate
    for candidate in "$(command -v tailscale 2>/dev/null)" /Applications/Tailscale.app/Contents/MacOS/Tailscale "$HOME/Applications/Tailscale.app/Contents/MacOS/Tailscale"; do
        [ -n "$candidate" ] && [ -x "$candidate" ] && { printf '%s\n' "$candidate"; return 0; }
    done
    if [ "$IS_WSL" = yes ]; then
        for candidate in "$(command -v tailscale.exe 2>/dev/null)" "/mnt/c/Program Files/Tailscale/tailscale.exe"; do
            [ -n "$candidate" ] && [ -x "$candidate" ] && { printf '%s\n' "$candidate"; return 0; }
        done
    fi
    return 1
}
# On Linux, signing in is started here and finished by the person, at the link Tailscale prints.
linux_tailscale_sign_in() {
    did "Signing this machine in to Tailscale. Open the link below and sign in; no account yet? Signing in with Google, Microsoft, GitHub or Apple creates one, free for personal use"
    sudo tailscale up && sudo tailscale set --operator="$OPERATOR" && tailscale status >/dev/null 2>&1
}
# On a Mac, signing in happens in the Tailscale app: open it and wait, up to 5 minutes, for the
# person to sign in there.
tailscale_signed_in() {
    local cli
    cli="$(tailscale_cli)" && "$cli" status >/dev/null 2>&1
}
mac_tailscale_sign_in() {
    did "Opening Tailscale. Sign in there; no account yet? Signing in with Google, Microsoft, GitHub or Apple creates one, free for personal use"
    open -a Tailscale 2>/dev/null || return 1
    wait_for "you to sign in to Tailscale" tailscale_signed_in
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
    did "Downloading $name"
    if curl -fL --progress-bar --max-time 300 -o "$work/$name" "$TAILSCALE_PKGS/$name" \
        && [ "$(shasum -a 256 "$work/$name" | awk '{print $1}')" = "$(curl -fsSL --max-time 30 "$TAILSCALE_PKGS/$name.sha256" | awk '{print $1}')" ] \
        && /usr/sbin/pkgutil --check-signature "$work/$name" | grep -qF "$TAILSCALE_SIGNER" \
        && sudo -p "Your Mac login password, to install Tailscale: " /usr/sbin/installer -pkg "$work/$name" -target /; then
        status=0
    fi
    rm -rf "$work"
    return "$status"
}
wsl_has_mirrored_networking() {
    [ "$IS_WSL" = yes ] || return 1
    local win_home="" linux_home=""
    if command -v cmd.exe >/dev/null 2>&1 && command -v wslpath >/dev/null 2>&1; then
        win_home="$(cmd.exe /c echo %USERPROFILE% 2>/dev/null | tr -d '\r\n')"
        [ -n "$win_home" ] && linux_home="$(wslpath -u -- "$win_home" 2>/dev/null || true)"
    fi
    [ -n "$linux_home" ] && [ -f "$linux_home/.wslconfig" ] \
        && grep -Eiq '^[[:space:]]*networkingMode[[:space:]]*=[[:space:]]*mirrored[[:space:]]*$' "$linux_home/.wslconfig"
}
check_tailscale() {
    local cli
    if cli="$(tailscale_cli)"; then
        case "$cli" in
            *.exe)
                export HERDR_TAILSCALE_BIN="$cli"
                if "$cli" status >/dev/null 2>&1; then
                    if wsl_has_mirrored_networking; then
                        ok "Windows Tailscale is signed in (WSL2 mirrored networking enabled)"
                    else
                        ok "Windows Tailscale is signed in (using host tailscale.exe; ensure networkingMode=mirrored in %USERPROFILE%\\.wslconfig so Tailscale Serve reaches WSL localhost)"
                    fi
                    TAILSCALE_READY=yes
                else
                    todo "Windows Tailscale is installed but not signed in. Open Tailscale on Windows and sign in with the same account as your iPhone, then run whistle setup again"
                fi
                return
                ;;
        esac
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
        todo "Tailscale is not installed in WSL2 or Windows. Install Tailscale on Windows (winget install Tailscale.Tailscale or https://tailscale.com/download/windows) with WSL mirrored networking, or install Linux Tailscale inside WSL2"
        return
    fi

    if [ "$OS" = Darwin ]; then
        if [ "$CHECK_ONLY" = yes ]; then
            todo "Tailscale is not installed; setup would install it (with Homebrew if this Mac has it, else Tailscale's signed installer)"
        elif [ "$HAS_TTY" = no ]; then
            todo "Tailscale is not installed. To install it, $OWN_TERMINAL"
        else
            if command -v brew >/dev/null 2>&1; then
                did "Installing Tailscale with Homebrew. If it asks for a password, it is your Mac login password"
                # No auto-update: an unrelated Homebrew update can stall or fail the install.
                quietly "Installing Tailscale with Homebrew" env HOMEBREW_NO_AUTO_UPDATE=1 brew install --cask tailscale-app
            fi
            # Without Homebrew, or when Homebrew could not install it: Tailscale's own installer.
            if ! tailscale_cli >/dev/null; then
                did "Installing Tailscale from tailscale.com, checked against its checksum and Tailscale's signature. It asks for your Mac login password, because macOS lets only an administrator add Tailscale's network extension; what you type does not show"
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
        todo "Tailscale is not installed. To install it, $OWN_TERMINAL"
    else
        did "Installing Tailscale from https://tailscale.com. It asks for your password, to install a system package; what you type does not show"
        if ! quietly "Installing Tailscale" sh -c 'curl -fsSL https://tailscale.com/install.sh | sh' || ! command -v tailscale >/dev/null 2>&1; then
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

# 3a. The tailnet's names and certificates: the phone reaches the relay at an HTTPS address on
# *.ts.net, which needs MagicDNS and HTTPS certificates on. A new tailnet has MagicDNS on but
# HTTPS certificates off, and only the account's owner can turn them on, in the admin console.
TAILSCALE_DNS_ADMIN="https://login.tailscale.com/admin/dns"
tailnet_https_ready() {
    local cli status
    cli="$(tailscale_cli)" || return 1
    status="$("$cli" status --json 2>/dev/null | tr -d '\r')" || return 1
    jq -e '(.Self.DNSName // "" | endswith(".ts.net.")) and ((.CertDomains // []) | length > 0)' <<<"$status" >/dev/null 2>&1
}
if [ "$TAILSCALE_READY" = yes ] && tailscale_cli >/dev/null && command -v jq >/dev/null 2>&1; then
    if tailnet_https_ready; then
        ok "Tailscale has MagicDNS and HTTPS certificates on"
    elif [ "$CHECK_ONLY" = yes ] || [ "$HAS_TTY" = no ]; then
        todo "Tailscale needs MagicDNS and HTTPS certificates on: open $TAILSCALE_DNS_ADMIN, turn on MagicDNS, and under HTTPS Certificates click Enable"
        TAILSCALE_READY=no
    else
        did "One switch in Tailscale: on the page opening now ($TAILSCALE_DNS_ADMIN), turn on MagicDNS if it is off, and under HTTPS Certificates click Enable"
        if [ "$OS" = Darwin ]; then
            open "$TAILSCALE_DNS_ADMIN" 2>/dev/null
        elif [ "$IS_WSL" = yes ] && command -v cmd.exe >/dev/null 2>&1; then
            cmd.exe /c start "" "$TAILSCALE_DNS_ADMIN" >/dev/null 2>&1 || true
        else
            xdg-open "$TAILSCALE_DNS_ADMIN" >/dev/null 2>&1 || true
        fi
        if wait_for "HTTPS certificates to be on" tailnet_https_ready; then
            did "Tailscale has MagicDNS and HTTPS certificates on"
        else
            todo "Tailscale still needs MagicDNS and HTTPS certificates on ($TAILSCALE_DNS_ADMIN); turn them on, then run the same command again"
            TAILSCALE_READY=no
        fi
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

# The relay's scripts are run here as Herdr runs them for its menu: told where the plugin keeps
# its settings, which Herdr names in `herdr plugin list`, and which Herdr to use. Without that they
# would write their settings inside the verified release, which is read-only.
relay_plugin_env() {
    local config
    config="$(herdr plugin list 2>/dev/null | awk '/herdr-mobile-relay\.events/ {found=1} found && $1 == "config:" {print $2; exit}')"
    [ -n "$config" ] || config="${XDG_CONFIG_HOME:-$HOME/.config}/herdr/plugins/config/herdr-mobile-relay.events"
    export HERDR_PLUGIN_CONFIG_DIR="$config"
    export HERDR_PLUGIN_ID="herdr-mobile-relay.events"
    # The phone app the relay's code names: the one this relay serves (its menu's choice 1). Whistle
    # reads only the pairing details from the code, so the relay need not ask.
    export HERDR_PHONE_APP_URL="${HERDR_PHONE_APP_URL:-relay}"
    # Skip interactive optional prompts inside relay/setup.sh (e.g. Linux voice download) that would
    # otherwise deadlock behind quietly + answer_yes.
    export HERDR_SETUP_YES=1
    HERDR_BIN_PATH="$(command -v herdr)" && export HERDR_BIN_PATH
    local ts_bin
    if [ -z "${HERDR_TAILSCALE_BIN:-}" ] && ts_bin="$(tailscale_cli 2>/dev/null)"; then
        case "$ts_bin" in *.exe) export HERDR_TAILSCALE_BIN="$ts_bin" ;; esac
    fi
}

# 3a.5. On Linux/WSL2, systemd stops processes spawned by the relay when the relay stops, so the
# relay refuses to auto-start Herdr itself. Install a separate user service (herdr.service) so
# Herdr starts automatically on login and is already running before Step 3b checks relay health.
ensure_linux_herdr_service() {
    [ "$OS" = Linux ] && command -v herdr >/dev/null 2>&1 || return 0
    [ -d /run/systemd/system ] && systemctl --user status >/dev/null 2>&1 || return 0
    local herdr_bin herdr_sock unit_dir unit_file desired current="" service_active=no unit_current=no waited=0
    herdr_bin="$(command -v herdr)"
    herdr_sock="${XDG_CONFIG_HOME:-$HOME/.config}/herdr/herdr.sock"
    unit_dir="$HOME/.config/systemd/user"
    unit_file="$unit_dir/herdr.service"

    desired="$(cat <<EOF
[Unit]
Description=Herdr terminal multiplexer server
Before=herdr-mobile-relay.service

[Service]
Type=simple
Environment="PATH=%h/.local/bin:%h/.cargo/bin:%h/.bun/bin:%h/.opencode/bin:/usr/local/bin:/home/linuxbrew/.linuxbrew/bin:/usr/bin:/bin"
ExecStart="$herdr_bin" server
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
EOF
)"
    [ -f "$unit_file" ] && current="$(cat "$unit_file" 2>/dev/null || true)"
    [ "$current" = "$desired" ] && unit_current=yes
    systemctl --user is-active --quiet herdr.service 2>/dev/null && service_active=yes

    if [ "$service_active" = yes ] && [ "$unit_current" = yes ]; then
        ok "Herdr server runs in the background (herdr.service)"
        return 0
    fi
    if [ "$CHECK_ONLY" = yes ]; then
        if [ "$service_active" = yes ]; then
            todo "herdr.service is running with an older unit file; setup would update its PATH"
        elif [ -S "$herdr_sock" ] && [ "$unit_current" = yes ]; then
            ok "Herdr is running manually; herdr.service is enabled to auto-start on next login"
        elif [ -S "$herdr_sock" ]; then
            todo "Herdr is running manually, and herdr.service needs installing/updating for auto-start; setup would configure it"
        else
            todo "Herdr server is not running yet; setup would start and enable herdr.service"
        fi
        return 0
    fi

    if [ "$unit_current" = no ]; then
        mkdir -p "$unit_dir"
        printf '%s\n' "$desired" > "$unit_file"
        chmod 600 "$unit_file"
        systemctl --user daemon-reload >/dev/null 2>&1 || true
    fi
    systemctl --user enable herdr.service >/dev/null 2>&1 || true
    # Best-effort user lingering so WSL2/Linux user services stay alive without an open login shell.
    if command -v loginctl >/dev/null 2>&1 \
        && [ "$(loginctl show-user "$OPERATOR" -p Linger --value 2>/dev/null || true)" != yes ]; then
        loginctl enable-linger "$OPERATOR" >/dev/null 2>&1 || true
    fi

    if [ "$service_active" = yes ]; then
        did "Updated herdr.service (new PATH applies on next Herdr restart)"
        return 0
    fi
    if [ -S "$herdr_sock" ]; then
        if [ "$unit_current" = yes ]; then
            ok "Herdr is running manually; herdr.service is enabled to auto-start on next login"
        else
            did "herdr.service updated and enabled for auto-start (a manually started Herdr is running now; it will switch to herdr.service on next login)"
        fi
        return 0
    fi

    systemctl --user start herdr.service >/dev/null 2>&1 || true
    # First-boot Herdr inside a WSL2 VM can take up to ~70s before the socket appears.
    while [ ! -S "$herdr_sock" ] && [ "$waited" -lt 90 ]; do
        sleep 1
        waited=$((waited + 1))
    done
    if [ -S "$herdr_sock" ] && systemctl --user is-active --quiet herdr.service 2>/dev/null; then
        did "Herdr server started and enabled to auto-start on login (herdr.service)"
    elif [ -S "$herdr_sock" ]; then
        did "Herdr server is answering on $herdr_sock (herdr.service enabled)"
    else
        todo "Herdr server did not answer on $herdr_sock within 90s; check: journalctl --user -u herdr.service -n 40"
    fi
}

# 3a.5b. On WSL2 with Windows Tailscale (DNS tunnel 10.255.255.254 + tailnet search domain),
# Go's pure resolver can fail DNS lookups for cgo-linked CLIs like `agy` ("no such host" /
# "plan model not specified"). Setting GODEBUG=netdns=cgo uses glibc's working resolver for both
# Herdr-launched panes (via drop-in, written before herdr.service starts) and interactive shells.
ensure_wsl_go_dns() {
    [ "$IS_WSL" = yes ] || return 0
    local dropin_dir="$HOME/.config/systemd/user/herdr.service.d"
    local dropin="$dropin_dir/godebug.conf"
    local desired current="" changed=no rc
    desired="$(cat <<'EOF'
[Service]
Environment=GODEBUG=netdns=cgo
EOF
)"
    [ -f "$dropin" ] && current="$(cat "$dropin" 2>/dev/null || true)"
    local shells_ok=yes rc_files="$HOME/.bashrc $HOME/.profile"
    [ -f "$HOME/.zshrc" ] && rc_files="$rc_files $HOME/.zshrc"
    for rc in $rc_files; do
        [ -f "$rc" ] && grep -q 'netdns=cgo' "$rc" 2>/dev/null || shells_ok=no
    done
    if [ "$current" = "$desired" ] && [ "$shells_ok" = yes ]; then
        ok "WSL2 Go DNS workaround is configured (GODEBUG=netdns=cgo)"
        return 0
    fi
    if [ "$CHECK_ONLY" = yes ]; then
        todo "WSL2 Go DNS workaround (GODEBUG=netdns=cgo) is not configured for herdr.service / shells; setup would add it"
        return 0
    fi
    if [ "$current" != "$desired" ]; then
        mkdir -p "$dropin_dir"
        printf '%s\n' "$desired" > "$dropin"
        chmod 600 "$dropin"
        [ -d /run/systemd/system ] && systemctl --user daemon-reload >/dev/null 2>&1 || true
        changed=yes
    fi
    for rc in $rc_files; do
        if [ ! -f "$rc" ] || ! grep -q 'netdns=cgo' "$rc" 2>/dev/null; then
            printf '\n# Whistle WSL2: use glibc DNS resolver for Go CLIs (e.g. agy)\nexport GODEBUG=netdns=cgo\n' >> "$rc"
            changed=yes
        fi
    done
    if [ "$changed" = yes ]; then
        did "Configured WSL2 Go DNS workaround (GODEBUG=netdns=cgo in herdr.service.d/godebug.conf and shell profiles)"
    fi
}
ensure_wsl_go_dns
ensure_linux_herdr_service

# If a prior tailscale-setup.sh was interrupted before its rollback ran, relay.env can hold a stale
# HERDR_TAILSCALE_PORT with no service installed, blocking retries with "already set up".
clear_stale_tailscale_port() {
    local env_file="$HERDR_PLUGIN_CONFIG_DIR/relay.env" tmp
    [ -f "$env_file" ] && grep -q '^HERDR_TAILSCALE_PORT=' "$env_file" || return 0
    if [ "$OS" = Darwin ]; then
        [ ! -f "$HOME/Library/LaunchAgents/com.herdr-mobile-relay.service.plist" ] || return 0
    else
        [ ! -f "$HOME/.config/systemd/user/herdr-mobile-relay.service" ] || return 0
    fi
    tmp="$(mktemp "$HERDR_PLUGIN_CONFIG_DIR/.relay.env.XXXXXX")"
    grep -v '^HERDR_TAILSCALE_PORT=' "$env_file" > "$tmp" || true
    chmod 600 "$tmp"
    mv -f "$tmp" "$env_file"
}

# Persist Windows host tailscale.exe into relay.env on WSL2 so the background systemd relay can
# run tailscale whois (needed for incoming agent-mail sender verification on port 8442).
persist_wsl_tailscale_bin() {
    [ "$IS_WSL" = yes ] && [ -n "${HERDR_TAILSCALE_BIN:-}" ] || return 0
    case "$HERDR_TAILSCALE_BIN" in *.exe) ;; *) return 0 ;; esac
    relay_plugin_env || return 0
    local env_file="$HERDR_PLUGIN_CONFIG_DIR/relay.env"
    [ -f "$env_file" ] || return 0
    if grep -q '^HERDR_TAILSCALE_BIN=' "$env_file"; then
        return 0
    fi
    printf "HERDR_TAILSCALE_BIN='%s'\n" "$HERDR_TAILSCALE_BIN" >> "$env_file"
    chmod 600 "$env_file"
    if [ "$OS" = Linux ] && systemctl --user is-active --quiet herdr-mobile-relay.service 2>/dev/null; then
        systemctl --user restart herdr-mobile-relay.service >/dev/null 2>&1 || true
        local waited=0
        while [ "$waited" -lt 15 ]; do
            curl -fsS --max-time 2 "http://127.0.0.1:${HERDR_RELAY_PORT:-8375}/readyz" >/dev/null 2>&1 && break
            sleep 1
            waited=$((waited + 1))
        done
    fi
    did "Saved Windows Tailscale path in relay.env for background mail verification"
}

# Configure the stateless APNs push gateway in relay.env so the phone receives notifications
# even when Whistle is closed (W32). Leaves any existing WHISTLE_APNS_GATEWAY value untouched,
# and skips when WHISTLE_APNS_GATEWAY=off or none.
persist_apns_gateway() {
    local gateway_url="${WHISTLE_APNS_GATEWAY:-$WHISTLE_DEFAULT_APNS_GATEWAY}"
    case "$gateway_url" in ''|off|none|false) return 0 ;; esac
    relay_plugin_env || return 0
    local env_file="$HERDR_PLUGIN_CONFIG_DIR/relay.env"
    [ -f "$env_file" ] || return 0
    if grep -q '^WHISTLE_APNS_GATEWAY=' "$env_file"; then
        return 0
    fi
    printf "WHISTLE_APNS_GATEWAY='%s'\n" "$gateway_url" >> "$env_file"
    if [ -n "${WHISTLE_APNS_GATEWAY_TOKEN:-}" ]; then
        printf "WHISTLE_APNS_GATEWAY_TOKEN='%s'\n" "$WHISTLE_APNS_GATEWAY_TOKEN" >> "$env_file"
    fi
    chmod 600 "$env_file"
    if [ "$OS" = Darwin ]; then
        launchctl kickstart -k "gui/$(id -u)/com.herdr-mobile-relay.service" >/dev/null 2>&1 || true
    elif [ "$OS" = Linux ] && systemctl --user is-active --quiet herdr-mobile-relay.service 2>/dev/null; then
        systemctl --user restart herdr-mobile-relay.service >/dev/null 2>&1 || true
    fi
    local waited=0
    while [ "$waited" -lt 15 ]; do
        curl -fsS --max-time 2 "http://127.0.0.1:${HERDR_RELAY_PORT:-8375}/readyz" >/dev/null 2>&1 && break
        sleep 1
        waited=$((waited + 1))
    done
    did "Configured remote push notifications (APNs gateway: $gateway_url)"
}

# Trigger Tailscale's initial Let's Encrypt certificate provisioning before showing the QR so the
# first phone connection does not time out waiting on cert issuance.
warm_tailscale_tls() {
    [ -x "$RELAY" ] || return 0
    local addr
    addr="$("$RELAY" tailscale address --port "${HERDR_TAILSCALE_PORT:-8443}" 2>/dev/null | tr -d '\r')" || return 0
    [ -n "$addr" ] || return 0
    quietly "Warming Tailscale HTTPS certificate" curl -fsS --max-time 30 "$addr/readyz" || true
}

# 3b. The relay running in the background, on Tailscale, for the main Herdr session.
if default_relay_running; then
    ok "The relay runs in the background"
    [ "$CHECK_ONLY" = no ] && persist_wsl_tailscale_bin
    [ "$CHECK_ONLY" = no ] && persist_apns_gateway
elif [ "$OS" = Linux ] && [ "$CHECK_ONLY" = no ] && [ -f "$HOME/.config/systemd/user/herdr-mobile-relay.service" ] \
    && systemctl --user start herdr-mobile-relay.service >/dev/null 2>&1; then
    waited=0
    while [ "$waited" -lt 15 ] && ! default_relay_running; do sleep 1; waited=$((waited + 1)); done
    if default_relay_running; then
        did "Started the background relay (herdr-mobile-relay.service)"
        persist_wsl_tailscale_bin
        persist_apns_gateway
    else
        todo "herdr-mobile-relay.service did not become ready; check: journalctl --user -u herdr-mobile-relay.service -n 40"
    fi
elif [ ! -x "$RELAY_SCRIPTS/tailscale-setup.sh" ] || [ "$TAILSCALE_READY" = no ]; then
    todo "The relay is not running yet; it starts once the relay is installed and Tailscale is signed in"
elif [ "$CHECK_ONLY" = yes ]; then
    todo "The relay is not running; setup would start it on Tailscale"
elif [ "$HAS_TTY" = no ]; then
    todo "The relay is not running. To start it on Tailscale, $OWN_TERMINAL"
elif relay_plugin_env && clear_stale_tailscale_port && quietly "Starting the relay in the background on Tailscale" answer_yes bash "$RELAY_SCRIPTS/tailscale-setup.sh"; then
    did "The relay runs in the background, on Tailscale"
    persist_wsl_tailscale_bin
    persist_apns_gateway
    warm_tailscale_tls
else
    todo "The relay did not start on Tailscale; see the lines above and $SETUP_LOG, then run the same command again"
fi

# 4. Claude Code: Herdr integration hook, session-sync companion hook, and Whistle's status line.
if command -v claude >/dev/null 2>&1 && command -v herdr >/dev/null 2>&1; then
    claude_hook="$(herdr integration status 2>/dev/null | grep -E '^claude:' || true)"
    if grep -q 'current' <<<"$claude_hook"; then
        ok "Claude Code has Herdr's integration hook"
    elif [ "$CHECK_ONLY" = yes ]; then
        todo "Claude Code has no current Herdr integration hook; setup would install it"
    elif herdr integration install claude >/dev/null 2>&1; then
        did "Claude Code: Herdr integration hook installed"
    else
        todo "Claude Code: could not install Herdr's integration hook (run: herdr integration install claude)"
    fi
fi

ensure_claude_session_hook() {
    local dir="$1" settings="$2" hook_dir="$1/hooks" hook_file="$1/hooks/whistle-claude-session.sh"
    local hook_cmd="sh '$hook_file'" desired current="" script_current=no wired=no tmp
    desired="$(cat <<'HOOK'
#!/bin/sh
# Installed by Whistle (whistle-setup.sh) beside Herdr's managed hook.
# Re-reports Claude Code's active session_id and transcript_path to Herdr on
# UserPromptSubmit and Stop so a session UUID rotated after SessionStart (for
# example after first-time folder trust) stays attached to its live transcript.
set -eu

[ "${HERDR_ENV:-}" = "1" ] || exit 0
[ -n "${HERDR_SOCKET_PATH:-}" ] || exit 0
[ -n "${HERDR_PANE_ID:-}" ] || exit 0
command -v python3 >/dev/null 2>&1 || exit 0

hook_input_file="$(mktemp "${TMPDIR:-/tmp}/whistle-claude-hook.XXXXXX")" || exit 0
trap 'rm -f "$hook_input_file"' EXIT HUP INT TERM
cat >"$hook_input_file" 2>/dev/null || true

WHISTLE_HOOK_INPUT_FILE="$hook_input_file" python3 - <<'PY'
import json
import os
import random
import socket
import time

pane_id = os.environ.get("HERDR_PANE_ID", "")
socket_path = os.environ.get("HERDR_SOCKET_PATH", "")
hook_input_file = os.environ.get("WHISTLE_HOOK_INPUT_FILE", "")
if not pane_id or not socket_path or not hook_input_file:
    raise SystemExit(0)

try:
    with open(hook_input_file, encoding="utf-8") as fh:
        raw = fh.read()
    hook_input = json.loads(raw) if raw.strip() else {}
except Exception:
    raise SystemExit(0)

if "CURSOR_VERSION" in os.environ or "cursor_version" in hook_input:
    raise SystemExit(0)
if hook_input.get("agent_id"):
    raise SystemExit(0)

session_id = hook_input.get("session_id")
transcript_path = hook_input.get("transcript_path")
if not isinstance(session_id, str) or not session_id:
    raise SystemExit(0)
if not isinstance(transcript_path, str) or not transcript_path:
    transcript_path = None

try:
    sock_stat = os.stat(socket_path)
    sock_token = f"{sock_stat.st_dev}:{sock_stat.st_ino}"
except OSError:
    sock_token = socket_path

safe_pane = "".join(c if c.isalnum() or c in "-_" else "_" for c in pane_id)
cache_path = os.path.join(
    os.environ.get("TMPDIR") or "/tmp",
    f"whistle-claude-session-{os.getuid()}-{safe_pane}",
)
cache_val = f"v2\n{sock_token}\n{session_id}\n{transcript_path or ''}"
try:
    with open(cache_path, encoding="utf-8") as fh:
        if fh.read() == cache_val:
            raise SystemExit(0)
except OSError:
    pass

# Herdr 0.9.5 ignores a replacement agent_session_id unless session_start_source is set.
params = {
    "pane_id": pane_id,
    "source": "herdr:claude",
    "agent": "claude",
    "seq": time.time_ns(),
    "agent_session_id": session_id,
    "session_start_source": "resume",
}
if transcript_path:
    params["agent_session_path"] = transcript_path

request = {
    "id": f"whistle:claude:{int(time.time() * 1000)}:{random.randrange(1_000_000):06d}",
    "method": "pane.report_agent_session",
    "params": params,
}

try:
    client = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    client.settimeout(0.5)
    client.connect(socket_path)
    client.sendall((json.dumps(request) + "\n").encode())
    raw_resp = b""
    try:
        raw_resp = client.recv(4096)
    except Exception:
        pass
    client.close()
    applied = False
    if raw_resp:
        try:
            reply = json.loads(raw_resp.decode("utf-8", "replace").splitlines()[0])
            applied = isinstance(reply, dict) and not reply.get("error") and (
                reply.get("type") == "ok" or reply.get("ok") is True or "result" in reply
            )
        except Exception:
            applied = False
    if applied:
        try:
            with open(cache_path, "w", encoding="utf-8") as fh:
                fh.write(cache_val)
        except OSError:
            pass
except Exception:
    pass
PY
HOOK
)"
    [ -f "$hook_file" ] && [ -x "$hook_file" ] && current="$(cat "$hook_file" 2>/dev/null || true)"
    [ "$current" = "$desired" ] && script_current=yes
    if [ -f "$settings" ] && jq -e --arg cmd "$hook_cmd" '
        ((.hooks.UserPromptSubmit // []) | any(.hooks[]? | .command == $cmd))
        and ((.hooks.Stop // []) | any(.hooks[]? | .command == $cmd))
    ' "$settings" >/dev/null 2>&1; then
        wired=yes
    fi

    if [ "$script_current" = yes ] && [ "$wired" = yes ]; then
        ok "Claude account $(basename "$dir") has Whistle's session-sync hook"
        return 0
    fi
    if [ "$CHECK_ONLY" = yes ]; then
        todo "Claude account $(basename "$dir") is missing Whistle's session-sync hook; setup would install it"
        return 0
    fi

    mkdir -p "$hook_dir"
    printf '%s\n' "$desired" > "$hook_file"
    chmod 755 "$hook_file"
    tmp="$(mktemp "$dir/.settings.XXXXXX")"
    if { [ -f "$settings" ] && cat "$settings" || printf '{}\n'; } | jq --arg cmd "$hook_cmd" '
        .hooks = (.hooks // {})
        | if ((.hooks.UserPromptSubmit // []) | any(.hooks[]? | .command == $cmd)) then .
          else .hooks.UserPromptSubmit = ((.hooks.UserPromptSubmit // []) + [{"hooks": [{"type": "command", "command": $cmd, "timeout": 5}]}])
          end
        | if ((.hooks.Stop // []) | any(.hooks[]? | .command == $cmd)) then .
          else .hooks.Stop = ((.hooks.Stop // []) + [{"hooks": [{"type": "command", "command": $cmd, "timeout": 5}]}])
          end
    ' > "$tmp" 2>/dev/null; then
        mv "$tmp" "$settings"
        did "Claude account $(basename "$dir"): Whistle's session-sync hook installed"
    else
        rm -f "$tmp"
        todo "Claude account $(basename "$dir"): could not register Whistle's session-sync hook in $settings"
    fi
}

if command -v jq >/dev/null 2>&1; then
    for dir in "$HOME/.claude" "$HOME"/.claude-*; do
        [ -d "$dir" ] || continue
        settings="$dir/settings.json"
        current="$( [ -f "$settings" ] && jq -r '.statusLine.command // empty' "$settings" 2>/dev/null)"
        # A settings file that cannot be read, or is not valid JSON, is reported and left alone:
        # writing a fresh one would lose everything else in it.
        if [ -f "$settings" ] && ! jq empty "$settings" >/dev/null 2>&1; then
            todo "Claude account $(basename "$dir"): could not read $settings (not readable, or not valid JSON); it is left alone"
            continue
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
        ensure_claude_session_hook "$dir" "$settings"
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

# 4b2. Codex CLI's Herdr integration hook, so the relay attaches its live rollout transcript.
if command -v codex >/dev/null 2>&1 && command -v herdr >/dev/null 2>&1; then
    codex_hook="$(herdr integration status 2>/dev/null | grep -E '^codex:' || true)"
    if grep -q 'current' <<<"$codex_hook"; then
        ok "Codex CLI has Herdr's integration hook"
    elif [ "$CHECK_ONLY" = yes ]; then
        todo "Codex CLI has no current Herdr integration hook; setup would install it"
    elif herdr integration install codex >/dev/null 2>&1; then
        did "Codex CLI: Herdr integration hook installed (approve in Codex /hooks if prompted)"
    else
        todo "Codex CLI: could not install Herdr's integration hook (run: herdr integration install codex)"
    fi
fi

# 4b3. Grok CLI's Herdr integration hook, so the relay attaches its live session transcript.
if command -v grok >/dev/null 2>&1 && command -v herdr >/dev/null 2>&1; then
    grok_hook="$(herdr integration status 2>/dev/null | grep -E '^grok:' || true)"
    if grep -q 'current' <<<"$grok_hook"; then
        ok "Grok CLI has Herdr's integration hook"
    elif [ "$CHECK_ONLY" = yes ]; then
        todo "Grok CLI has no current Herdr integration hook; setup would install it"
    elif herdr integration install grok >/dev/null 2>&1; then
        did "Grok CLI: Herdr integration hook installed"
    else
        todo "Grok CLI: could not install Herdr's integration hook (run: herdr integration install grok)"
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

# 4d. agent-mail: agents here message sessions on this computer and on your other computers.
# On by default; `whistle mail off` turns it off, and setup then leaves it off.
if [ -x "$HERE/agent-mail.sh" ]; then
    mail_state=0; mail_why="$("$HERE/agent-mail.sh" check)" || mail_state=$?
    if [ "$mail_state" -eq 2 ]; then
        ok "Messages between your computers (agent-mail) are off; turn them on with: whistle mail on"
    elif [ "$mail_state" -eq 0 ]; then
        ok "Agents here can message your other computers, and they can message this one (agent-mail); turn it off with: whistle mail off"
    elif [ "$CHECK_ONLY" = yes ]; then
        if [ "$mail_state" -eq 3 ]; then todo "Your other computers cannot deliver agent-mail here yet: $mail_why"
        else todo "agent-mail is not installed or not current; setup would install it"; fi
    else
        mail_state=0; "$HERE/agent-mail.sh" install && mail_why="$("$HERE/agent-mail.sh" check)" || mail_state=$?
        if [ "$mail_state" -eq 0 ]; then
            did "Agents here can message your other computers, and they can message this one (agent-mail); turn it off with: whistle mail off"
        elif [ "$mail_state" -eq 3 ]; then
            todo "agent-mail is installed, but your other computers cannot deliver here yet: $mail_why. Run whistle setup again once that is fixed"
        else
            todo "agent-mail could not be installed; see the lines above"
        fi
    fi
fi

# 4e. Herdr's question rules for Claude Code and Antigravity, widened where Herdr's own miss a
# question, so the phone hears of it (W81, W104). A rule file setup did not write is left alone;
# one it wrote is moved aside once Herdr ships a newer rule than the one it widens.
if command -v herdr >/dev/null 2>&1; then
    rules_dir="${XDG_CONFIG_HOME:-$HOME/.config}/herdr/agent-detection"
    manifests="$(herdr server agent-manifests 2>/dev/null || true)"
    for rule_agent in claude agy; do
        shipped="$HERE/herdr-rule-$rule_agent.toml"
        installed="$rules_dir/$rule_agent.toml"
        [ -f "$shipped" ] || { todo "The Herdr rule for $rule_agent is missing from $HERE; run whistle update"; continue; }
        base="$(sed -n 's/^# whistle-base: //p' "$shipped")"
        remote="$(printf '%s\n' "$manifests" | sed -n "s/^[! ] *$rule_agent .* remote \([0-9.]*\) .*/\1/p" | head -1)"
        newer=no
        if [ -n "$remote" ] && [ "$remote" != "$base" ] && [ "$(printf '%s\n%s\n' "$base" "$remote" | sort -V | tail -1)" = "$remote" ]; then
            newer=yes
        fi
        if [ -f "$installed" ] && ! grep -q '^# whistle-base: ' "$installed"; then
            ok "Herdr's $rule_agent rule is your own ($installed); setup leaves it"
        elif [ "$newer" = yes ]; then
            if [ ! -f "$installed" ]; then
                ok "Herdr's own $rule_agent rule ($remote) is newer than Whistle's; Herdr's is used"
            elif [ "$CHECK_ONLY" = yes ]; then
                todo "Herdr ships a newer $rule_agent rule ($remote); setup would move Whistle's aside"
            else
                mv -f "$installed" "$installed.whistle-retired"
                did "Herdr ships a newer $rule_agent rule ($remote); Whistle's is moved aside to $installed.whistle-retired"
            fi
        elif [ -f "$installed" ] && cmp -s "$shipped" "$installed"; then
            ok "Herdr's $rule_agent rule from Whistle is current"
        elif [ "$CHECK_ONLY" = yes ]; then
            todo "Herdr's $rule_agent rule from Whistle is not installed; setup would install it, so the phone hears every question"
        else
            mkdir -p "$rules_dir"
            cp "$shipped" "$installed.tmp" && mv -f "$installed.tmp" "$installed"
            did "Herdr's $rule_agent rule from Whistle installed, so the phone hears every question"
        fi
    done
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

# The phone's pairing code for the main Herdr session, rendered as a crisp PNG (never fragile ASCII).
# Works for both iOS and Android; single-use, valid for 10 minutes.
if [ "$PAIR_NOW" = yes ] && [ "$problems" -eq 0 ] && [ -n "$RUN_BY_AGENT" ]; then
    printf '\nThe pairing code is not shown here: this was run by %s, and what it runs goes into its conversation. To pair your phone (iOS or Android), run  whistle setup --pair  in your own terminal app.\n' "$RUN_BY_AGENT"
elif [ "$PAIR_NOW" = yes ] && [ "$problems" -eq 0 ]; then
    printf '\nOn your phone (iOS or Android): install Tailscale and sign in with the same account as here, then open Whistle and scan this QR code.\n\n'
    PAIR_OUT=""
    PAIR_RC=0
    PAIR_OUT="$( (relay_plugin_env && HERDR_SETUP_MENU=1 bash "$RELAY_SCRIPTS/plugin-setup-link.sh" </dev/null) 2>&1 )" || PAIR_RC=$?
    PAIR_LINK="$(printf '%s\n' "$PAIR_OUT" | grep -m1 -oE 'https://[^[:space:]]*setup=[^[:space:]]+' || true)"
    PAIR_CFG_DIR="$( (relay_plugin_env >/dev/null 2>&1 && printf '%s' "${HERDR_PLUGIN_CONFIG_DIR:-}") || true )"
    [ -n "$PAIR_CFG_DIR" ] || PAIR_CFG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/herdr/plugins/config/herdr-mobile-relay.events"
    PAIR_PNG="$PAIR_CFG_DIR/pair.png"
    if [ "$PAIR_RC" -ne 0 ] || printf '%s\n' "$PAIR_OUT" | grep -qi 'relay is not running'; then
        [ -n "$PAIR_OUT" ] && printf '%s\n' "$PAIR_OUT"
        printf 'The pairing code could not be shown. Run: whistle setup --pair\n'; problems=1
    elif [ -n "$PAIR_LINK" ] && [ "${OS:-}" = Darwin ] && command -v swift >/dev/null 2>&1; then
        mkdir -p "$(dirname "$PAIR_PNG")"
        if swift - "$PAIR_LINK" "$PAIR_PNG" <<'SWIFT'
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
        then
            chmod 600 "$PAIR_PNG"
            open "$PAIR_PNG"
            printf 'The pairing QR PNG is open on your screen (%s).\nIt pairs one phone (iOS or Android) within 10 minutes.\n' "$PAIR_PNG"
        else
            printf 'The pairing QR PNG could not be rendered. Run: whistle setup --pair\n'; problems=1
        fi
    elif [ -n "$PAIR_LINK" ] && command -v qrencode >/dev/null 2>&1; then
        mkdir -p "$(dirname "$PAIR_PNG")"
        if qrencode -t PNG -m 4 -s 14 -l M -o "$PAIR_PNG" -- "$PAIR_LINK"; then
            chmod 600 "$PAIR_PNG"
            printf 'Saved pairing QR PNG (%s).\nIt pairs one phone (iOS or Android) within 10 minutes.\n' "$PAIR_PNG"
            command -v xdg-open >/dev/null 2>&1 && xdg-open "$PAIR_PNG" >/dev/null 2>&1 || true
        else
            printf 'The pairing QR PNG could not be rendered with qrencode. Run: whistle setup --pair\n'; problems=1
        fi
    elif [ -n "$PAIR_OUT" ]; then
        printf '%s\n' "$PAIR_OUT"
    else
        printf 'The pairing code could not be shown. Run: whistle setup --pair\n'; problems=1
    fi
fi
[ "$problems" -eq 0 ]
