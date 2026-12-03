#!/usr/bin/env sh
# Installs the `whistle` command on a laptop: Whistle's setup scripts, kept in one place so the
# status line Claude is told to run stays where it was put.
#
#   curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh
#
# Every file is checked against the published SHA256SUMS before anything is replaced. Run it
# again at any time to update. It installs nothing else: `whistle setup` then checks Herdr, the
# relay and Tailscale and says what is missing.
set -eu
umask 022

BASE_URL="${WHISTLE_BASE_URL:-https://nel349.github.io/whistle-docs/setup}"
HOME_DIR="${WHISTLE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/whistle}"
BIN_DIR="${WHISTLE_BIN_DIR:-$HOME/.local/bin}"
FILES="whistle whistle-setup.sh add-herdr-session.sh statusline.sh VERSION"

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
chmod 755 "$HOME_DIR/whistle" "$HOME_DIR/whistle-setup.sh" "$HOME_DIR/add-herdr-session.sh" "$HOME_DIR/statusline.sh"
ln -sf "$HOME_DIR/whistle" "$BIN_DIR/whistle"

say "Installed whistle $(cat "$HOME_DIR/VERSION") in $HOME_DIR"
case ":$PATH:" in
    *":$BIN_DIR:"*) say "Next: run  whistle setup" ;;
    *) say "Add $BIN_DIR to your PATH, then run  whistle setup  (or run  $BIN_DIR/whistle setup  now)" ;;
esac
