#!/usr/bin/env sh
# Sets up a laptop for Whistle in one line:
#
#   curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh
#
# It installs the `whistle` command, then runs `whistle setup --pair`: that installs Herdr, the
# relay and Tailscale if they are missing, waits while the person signs in to Tailscale, starts
# the relay on Tailscale, and ends with the phone's pairing code. Signing in is the person's own
# step. Run the line again at any time: what is right is left alone.
#
# Every file is checked against the published SHA256SUMS before anything is replaced.
# WHISTLE_INSTALL_ONLY=1 installs or updates the command and stops there.
set -eu
umask 022

BASE_URL="${WHISTLE_BASE_URL:-https://nel349.github.io/whistle-docs/setup}"
HOME_DIR="${WHISTLE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/whistle}"
BIN_DIR="${WHISTLE_BIN_DIR:-$HOME/.local/bin}"
FILES="whistle whistle-setup.sh add-herdr-session.sh statusline.sh herdr-rule-claude.toml herdr-rule-agy.toml agent-mail.sh agent-mail-send agent-mail-receive agent-mail-watch agent-mail-next agent-mail-whoami agent-mail-names agent-mail-pick agent-mail-tailscale-cli agent-mail-SKILL.md VERSION"

say() { printf '%s\n' "$*"; }
fail() { printf 'whistle install: %s\n' "$*" >&2; exit 1; }

case "$(uname -s)" in
    Darwin|Linux) ;;
    *) fail "unsupported system $(uname -s). On Windows, run this inside WSL2 (Ubuntu)." ;;
esac
command -v curl >/dev/null 2>&1 || fail "curl is required"

if command -v shasum >/dev/null 2>&1; then
    sha256() { shasum -a 256 "$1" | awk '{print $1}'; }
elif command -v sha256sum >/dev/null 2>&1; then
    sha256() { sha256sum "$1" | awk '{print $1}'; }
else
    fail "shasum or sha256sum is required to check the download"
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT INT TERM

fetch() { curl -fsSL --retry 2 --max-time 60 "$BASE_URL/$1" -o "$WORK/$1" || fail "could not download $BASE_URL/$1"; }

fetch SHA256SUMS
for file in $FILES; do
    fetch "$file"
    expected="$(awk -v f="$file" '$2 == f {print $1}' "$WORK/SHA256SUMS")"
    [ -n "$expected" ] || fail "$file is not listed in SHA256SUMS"
    [ "$(sha256 "$WORK/$file")" = "$expected" ] || fail "$file does not match its checksum; nothing was changed"
done

mkdir -p "$HOME_DIR" "$BIN_DIR"
for file in $FILES; do
    mv -f "$WORK/$file" "$HOME_DIR/$file"
done
chmod 755 "$HOME_DIR/whistle" "$HOME_DIR/whistle-setup.sh" "$HOME_DIR/add-herdr-session.sh" "$HOME_DIR/statusline.sh" "$HOME_DIR/agent-mail.sh" "$HOME_DIR"/agent-mail-send "$HOME_DIR"/agent-mail-receive "$HOME_DIR"/agent-mail-watch "$HOME_DIR"/agent-mail-next "$HOME_DIR"/agent-mail-whoami "$HOME_DIR"/agent-mail-names "$HOME_DIR"/agent-mail-pick "$HOME_DIR"/agent-mail-tailscale-cli
ln -sf "$HOME_DIR/whistle" "$BIN_DIR/whistle"

say "Installed whistle $(cat "$HOME_DIR/VERSION") in $HOME_DIR"
case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) say "Add $BIN_DIR to your PATH to run  whistle  by name (until then: $BIN_DIR/whistle)" ;;
esac
[ "${WHISTLE_INSTALL_ONLY:-}" = 1 ] && exit 0

say ""
# Piped from curl, this script's input is the download itself: setup asks its questions on the
# terminal instead, when the person sees it. Under a coding agent the output is captured, so
# setup asks nothing and says which steps need the person's own terminal.
if [ -t 1 ] && (exec </dev/tty) 2>/dev/null; then
    WHISTLE_SETUP_FRESH=1 exec "$HOME_DIR/whistle" setup --pair </dev/tty
fi
WHISTLE_SETUP_FRESH=1 exec "$HOME_DIR/whistle" setup
