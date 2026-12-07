#!/usr/bin/env bash
# Copies Whistle's laptop setup files from the whistle repo into public/, where the site serves
# them: public/install.sh, and public/setup/ with the `whistle` command, its scripts, SHA256SUMS
# and VERSION. Only committed files are published, so unfinished work never goes out.
#
#   scripts/sync-setup.sh            from the whistle repo's HEAD
#   WHISTLE_REF=<commit> scripts/sync-setup.sh
#   WHISTLE_REF=worktree scripts/sync-setup.sh   from the files on disk, for a local test only
set -euo pipefail

SITE="$(cd "$(dirname "$0")/.." && pwd)"
REPO="${WHISTLE_REPO:-$SITE/../whistle}"
REF="${WHISTLE_REF:-HEAD}"
OUT="$SITE/public/setup"

read_file() {
    if [ "$REF" = worktree ]; then cat "$REPO/setup/$1"; else git -C "$REPO" show "$REF:setup/$1"; fi
}

# The files are the ones install.sh downloads, read from it, so the two never differ: a list kept
# here as well once left out agent-mail-whoami, and every laptop's update failed on it (5 Dec 2026).
# VERSION is written here, not copied.
FILES=()
for file in $(read_file install.sh | sed -n 's/^FILES="\(.*\)"$/\1/p'); do
    [ "$file" = VERSION ] || FILES+=("$file")
done
[ "${#FILES[@]}" -gt 0 ] || { echo "install.sh lists no FILES; nothing was published" >&2; exit 1; }

rm -rf "$OUT.tmp" && mkdir -p "$OUT.tmp"
for file in "${FILES[@]}"; do read_file "$file" > "$OUT.tmp/$file"; done
read_file install.sh > "$SITE/public/install.sh"
if [ "$REF" = worktree ]; then
    echo "worktree $(git -C "$REPO" rev-parse --short HEAD)+" > "$OUT.tmp/VERSION"
else
    echo "$(git -C "$REPO" rev-parse --short "$REF") $(git -C "$REPO" show -s --format=%cs "$REF")" > "$OUT.tmp/VERSION"
fi
(cd "$OUT.tmp" && shasum -a 256 "${FILES[@]}" VERSION > SHA256SUMS)
rm -rf "$OUT" && mv "$OUT.tmp" "$OUT"
echo "Published setup files from whistle $(cat "$OUT/VERSION") into public/"
