#!/data/data/com.termux/files/usr/bin/env bash

if [ "${1:-}" = "--version" ] || [ "${1:-}" = "-V" ] || [ "${1:-}" = "version" ]; then
    echo "extract.sh 1.0.0"
    exit 0
fi
if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ] || [ "${1:-}" = "help" ]; then
    cat <<USAGE
Usage:
  bash verify.sh    Verify the .7z archive's SHA256 against SHA256SUMS.txt (read-only)
  bash extract.sh    Extract to a temporary directory (TMPDIR, never into the repo)
                   Also accepts --version / -V / version.
  bash extract.sh --only alarms,ui
                     Verify everything, then keep only the named categories
                     (alarms, notifications, ringtones, ui)
  bash tests/audio_stats.sh   Re-derive the archive's file counts and sample
                    rates from the .7z and check them against the README

Environment:
  TMPDIR  Where the archive is extracted and temporary files are written
          (default: /data/data/com.termux/files/usr/tmp)
USAGE
    exit 0
fi

ONLY=""
ONLY_SET=0
while [ "$#" -gt 0 ]; do
    case "$1" in
        --only)   shift; ONLY="${1:-}"; ONLY_SET=1 ;;
        --only=*) ONLY="${1#*=}"; ONLY_SET=1 ;;
        *)        echo "unexpected argument: $1 (try --help)" >&2; exit 2 ;;
    esac
    shift
done
if [ "$ONLY_SET" = "1" ] && [ -z "$ONLY" ]; then
    echo "--only needs a category list" >&2
    exit 2
fi
CATS=$(printf '%s' "$ONLY" | tr ',' ' ')
if [ "$ONLY_SET" = "1" ] && [ -z "$CATS" ]; then
    echo "--only needs at least one category" >&2
    exit 2
fi
for cat in $CATS; do
    case "$cat" in
        alarms|notifications|ringtones|ui) ;;
        *) echo "unknown category: $cat (alarms, notifications, ringtones, ui)" >&2; exit 2 ;;
    esac
done
DEDUPED=""
for cat in $CATS; do
    case " $DEDUPED " in
        *" $cat "*) ;;
        *) DEDUPED="$DEDUPED $cat" ;;
    esac
done
CATS="${DEDUPED# }"
if [ "$ONLY_SET" = "1" ] && [ -z "$CATS" ]; then
    echo "--only needs at least one category" >&2
    exit 2
fi
# extract.sh — extract the archive and verify every file against the
# per-file checksums in SHA256SUMS-full.txt.
#
# The outer archive checksum (SHA256SUMS.txt, checked by verify.sh) proves the
# .7z is intact but says nothing about the files inside it; this proves all 217
# extracted files byte-for-byte. Reads/writes only under $TMPDIR — never
# extracts into the repo itself.
set -euo pipefail

# Prefer the caller's TMPDIR, then the Termux default, then any writable
# temp dir — CI runners have neither TMPDIR set nor the Termux path, and a
# hardcoded fallback made mkdir fail with "Permission denied".
if [ -n "${TMPDIR:-}" ] && [ -d "$TMPDIR" ] && [ -w "$TMPDIR" ]; then
    :
elif [ -d /data/data/com.termux/files/usr/tmp ] && [ -w /data/data/com.termux/files/usr/tmp ]; then
    TMPDIR=/data/data/com.termux/files/usr/tmp
else
    TMPDIR=$(mktemp -d 2>/dev/null) || { echo "ERROR: no writable temp directory found for extraction" >&2; exit 1; }
fi
export TMPDIR
mkdir -p "$TMPDIR"

ARCHIVE="audios from Android 9.7z"
SUMS="SHA256SUMS-full.txt"
WORK="$TMPDIR/android9-audios-extract"

if [[ ! -f "$ARCHIVE" ]]; then
    echo "ERROR: run this script from the repo root (missing: $ARCHIVE)" >&2
    exit 1
fi
if ! command -v 7z >/dev/null 2>&1; then
    echo "ERROR: 7z is required — install with 'pkg install 7zip'" >&2
    exit 1
fi

# Verify the outer archive hash BEFORE extracting — a tampered .7z can never
# pass this, so extra/malicious entries cannot reach $WORK.
if [[ ! -f "SHA256SUMS.txt" ]]; then
    echo "ERROR: SHA256SUMS.txt not found — refusing to extract an unverifiable archive" >&2
    exit 1
fi
expected_outer=$(awk '{print $1}' SHA256SUMS.txt)
actual_outer=$(sha256sum "$ARCHIVE" | awk '{print $1}')
if [[ "$expected_outer" != "$actual_outer" ]]; then
    echo "✗ SHA256 mismatch on the archive itself — refusing to extract" >&2
    exit 1
fi

rm -rf "$WORK"
mkdir -p "$WORK"
ROOT="$(pwd)"
echo "Extracting to $WORK ..."
7z x -y -o"$WORK" "$ARCHIVE" >/dev/null

# Defense in depth: the extracted tree must contain exactly the 217 checksummed
# files — no extras, no missing, no directories with unexpected entries.
expected_list=$(awk '{print $2}' "$SUMS" | LC_ALL=C sort)
actual_list=$(cd "$WORK" && find . -type f | sed 's|^\./||' | LC_ALL=C sort)
if [[ "$expected_list" != "$actual_list" ]]; then
    echo "✗ File list mismatch: archive does not hold exactly the 217 expected files" >&2
    rm -rf "$WORK"
    exit 1
fi
echo "Verifying 217 files against $SUMS ..."
if (cd "$WORK" && sha256sum -c "$ROOT/$SUMS" --quiet); then
    echo "✓ all files match SHA256SUMS-full.txt"
else
    echo "✗ checksum mismatch inside the archive" >&2
    exit 1
fi
if [ "$ONLY_SET" = "1" ]; then
    DEST="$TMPDIR/android9-audios-only"
    rm -rf "$DEST"
    mkdir -p "$DEST/audio"
    for cat in $CATS; do
        cp -a "$WORK/audio/$cat" "$DEST/audio/"
    done
    echo "Selected categories: $CATS"
    echo "Extracted tree: $DEST"
else
    echo "Extracted tree: $WORK"
fi
