#!/data/data/com.termux/files/usr/bin/env bash
# browse.sh — browse what's inside the archive without extracting anything.
#
# Read-only: this is just a `7z l` listing — no files are written anywhere.
#
# Usage:
#   bash browse.sh                grouped listing: category, count, size, total
#   bash browse.sh alarm          case-insensitive name filter
#   bash browse.sh -c ui          only one category (alarms|notifications|ringtones|ui)
#   bash browse.sh -c ui ring     category + name filter together
#   bash browse.sh --counts       category summary only (counts + sizes)
#   bash browse.sh --paths        machine-readable: one archive path per line
#   bash browse.sh --page         pipe the listing through $PAGER (or less)
set -euo pipefail
cd "$(dirname "$0")"

ARCHIVE="audios from Android 9.7z"

usage() {
    cat <<'EOF'
Usage: bash browse.sh [options] [filter]

List what's inside the archive without extracting anything (read-only —
nothing is written anywhere; this is just a 7z listing).

Options:
  filter           case-insensitive substring match against archive paths
  -c, --category C show only one category (alarms, notifications, ringtones, ui;
                   singular aliases alarm, notification, ringtone also accepted)
  --counts         print only the category summary (counts + sizes)
  --paths          machine-readable output: one archive path per line
  --page           pipe the listing through $PAGER (or less)
  -h, --help       this help

Examples:
  bash browse.sh                 grouped listing of all tracks
  bash browse.sh alarm           only names containing "alarm"
  bash browse.sh -c ui           only the UI sounds
  bash browse.sh --counts        category summary
EOF
}

FILTER=""
CATEGORY=""
MODE="grouped"   # grouped | counts | paths
PAGE=0

while [ "$#" -gt 0 ]; do
    case "$1" in
        -h|--help)      usage; exit 0 ;;
        --counts)       [ "$MODE" = grouped ] || { echo "ERROR: choose only one of --counts or --paths" >&2; exit 2; }; MODE=counts ;;
        --paths)        [ "$MODE" = grouped ] || { echo "ERROR: choose only one of --counts or --paths" >&2; exit 2; }; MODE=paths ;;
        --page)         PAGE=1 ;;
        -c|--category)
            [ $# -ge 2 ] || { echo "ERROR: --category needs alarms, notifications, ringtones or ui" >&2; exit 2; }
            CATEGORY="$2"; shift ;;
        --category=*)   CATEGORY="${1#--category=}" ;;
        --)
            # Everything after `--` is positional: first arg is the filter.
            shift
            while [ "$#" -gt 0 ]; do
                [ -z "$FILTER" ] || { echo "ERROR: only one filter may be given" >&2; exit 2; }
                FILTER="$1"; shift
            done
            break ;;
        -*)             echo "ERROR: unknown option: $1 (try --help)" >&2; exit 2 ;;
        *)
            [ -z "$FILTER" ] || { echo "ERROR: only one filter may be given" >&2; exit 2; }
            FILTER="$1" ;;
    esac
    shift
done

case "$(printf '%s' "$CATEGORY" | tr '[:upper:]' '[:lower:]')" in
    "")                                ;;
    alarms|alarm)                      CATEGORY=alarms ;;
    notifications|notification)        CATEGORY=notifications ;;
    ringtones|ringtone)                CATEGORY=ringtones ;;
    ui)                                CATEGORY=ui ;;
    *)  echo "ERROR: --category must be alarms, notifications, ringtones or ui" >&2; exit 2 ;;
esac

command -v 7z >/dev/null 2>&1 || {
    echo "ERROR: 7z is required — install with 'pkg install 7zip'" >&2
    exit 1
}
[ -f "$ARCHIVE" ] || {
    echo "ERROR: archive not found: $ARCHIVE (run this script from the repo root, e.g. cd Android9-audios && bash browse.sh)" >&2
    exit 1
}

# Parse `7z l -slt` into "<size>\t<path>" rows for regular .ogg files.
# -slt keys are fixed English; directory entries carry "Attributes = D ...",
# the archive header block carries neither Size nor Attributes.
if ! LISTING=$(7z l -slt "$ARCHIVE" 2>/dev/null | awk '
    /^Path = /       { if (p != "" && s != "" && a !~ /^D/ && p ~ /\.ogg$/) print s "\t" p
                       p = substr($0, 8); s = ""; a = "" }
    /^Size = /       { s = substr($0, 8) }
    /^Attributes = / { a = substr($0, 14) }
    END              { if (p != "" && s != "" && a !~ /^D/ && p ~ /\.ogg$/) print s "\t" p }
'); then
    echo "ERROR: could not list $ARCHIVE" >&2
    exit 1
fi
[ -n "$LISTING" ] || { echo "ERROR: no audio files found in the archive" >&2; exit 1; }

if ! OUT=$(printf '%s\n' "$LISTING" | BROWSE_FILTER="$FILTER" BROWSE_CAT="$CATEGORY" awk -v mode="$MODE" '
BEGIN { FS = "\t"
    name["alarms"] = "Alarms"; name["notifications"] = "Notifications"
    name["ringtones"] = "Ringtones"; name["ui"] = "UI Sounds"
    order[1] = "alarms"; order[2] = "notifications"; order[3] = "ringtones"; order[4] = "ui"
    filter = tolower(ENVIRON["BROWSE_FILTER"])
    wantcat = ENVIRON["BROWSE_CAT"]
}
function hum(n) {
    if (n < 1024) return n " B"
    if (n < 1048576) return sprintf("%.1f KiB", n / 1024)
    return sprintf("%.2f MiB", n / 1048576)
}
{
    seen++
    size = $1 + 0
    path = $2
    if (filter != "" && index(tolower(path), filter) == 0) next
    split(path, parts, "/")
    c = parts[2]
    if (wantcat != "" && c != wantcat) next
    cnt[c]++; tot[c] += size; grand += size; all++
    if (mode == "paths") { plist[++np] = path; next }
    body[c] = body[c] sprintf("  %10s  %s\n", hum(size), parts[3])
}
END {
    if (mode == "paths") { for (i = 1; i <= np; i++) print plist[i]; exit }
    if (all == 0) exit  # nothing matched: print nothing so the caller errors out (rc 1)
    if (mode == "counts") {
        for (i = 1; i <= 4; i++) { c = order[i]
            if (cnt[c]) printf "%-14s %4d tracks %10s\n", name[c], cnt[c], hum(tot[c]) }
        printf "%-14s %4d tracks %10s\n", "Total", all, hum(grand)
        exit
    }
    if (filter != "" || wantcat != "")
        printf "Showing %d of %d tracks%s%s\n\n", all, seen,
            (wantcat != "" ? ", category " name[wantcat] : ""),
            (filter != "" ? ", matching \"" filter "\"" : "")
    for (i = 1; i <= 4; i++) {
        c = order[i]
        if (!cnt[c]) continue
        printf "%s — %d tracks, %s\n", name[c], cnt[c], hum(tot[c])
        printf "%s", body[c]
    }
    printf "Total — %d tracks, %s\n", all, hum(grand)
}
'); then
    echo "ERROR: failed to render listing" >&2
    exit 1
fi

if [ -z "$OUT" ]; then
    if [ -n "$FILTER" ] && [ -n "$CATEGORY" ]; then
        echo "ERROR: no tracks match name filter '$FILTER' in category '$CATEGORY'" >&2
    elif [ -n "$FILTER" ]; then
        echo "ERROR: no tracks match name filter '$FILTER'" >&2
    elif [ -n "$CATEGORY" ]; then
        echo "ERROR: category '$CATEGORY' has no tracks" >&2
    else
        echo "ERROR: no audio files found in the archive" >&2
    fi
    exit 1
fi

if [ "$PAGE" = 1 ]; then
    pager="${PAGER:-less}"
    command -v "$pager" >/dev/null 2>&1 || pager="cat"
    { printf '%s\n' "$OUT" | "$pager"; } || true
else
    printf '%s\n' "$OUT"
fi
