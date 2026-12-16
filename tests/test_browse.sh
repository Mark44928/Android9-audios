#!/usr/bin/env bash
# Regression checks for browse.sh: modes, filters, category aliases, rc contracts.
# Read-only (7z listings only); writes nothing.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BR="$ROOT/browse.sh"
ARCHIVE="$ROOT/audios from Android 9.7z"

[ -f "$ARCHIVE" ] || { echo "archive missing: $ARCHIVE" >&2; exit 1; }
command -v 7z >/dev/null 2>&1 || { echo "7z is required" >&2; exit 1; }

fail() { echo "browse regression: $1" >&2; exit 1; }

# grouped listing: rc 0, every category header + a 217-track total
out=$(bash "$BR")
for label in "Alarms — 23 tracks" "Notifications — 75 tracks" "Ringtones — 102 tracks" \
             "UI Sounds — 17 tracks" "Total — 217 tracks"; do
    grep -qF -- "$label" <<<"$out" || fail "grouped output missing '$label'"
done

# --counts: one line per category plus the Total line
out=$(bash "$BR" --counts)
[ "$(grep -c tracks <<<"$out")" -eq 5 ] || fail "--counts must print 5 lines (4 categories + total)"
grep -qF -- "Total           217 tracks" <<<"$out" || fail "--counts total wrong"

# --paths: exactly 217 archive-internal ogg paths, one per line
n=$(bash "$BR" --paths | grep -c '^audio/[^/]*/[^/]*\.ogg$')
[ "$n" -eq 217 ] || fail "--paths printed $n paths, expected 217"

# filter + category combined (singular alias "ringtone" + name filter)
out=$(bash "$BR" -c ringtone alarm)
grep -qF -- 'Showing 2 of 217 tracks, category Ringtones, matching "alarm"' <<<"$out" \
    || fail "filter + singular category alias header wrong"
grep -qF -- "MildlyAlarming.ogg" <<<"$out" || fail "filter missed MildlyAlarming.ogg"
grep -qF -- "VeryAlarmed.ogg" <<<"$out" || fail "filter missed VeryAlarmed.ogg"
grep -qF -- "Argon.ogg" <<<"$out" && fail "ringtones-only filter leaked a non-ringtones track"

# --category= form behaves like -c
out=$(bash "$BR" --category=notifications vega)
grep -qF -- "Vega.ogg" <<<"$out" || fail "--category= form missed Vega.ogg"
grep -qF -- "vega.ogg" <<<"$out" || fail "--category= form missed vega.ogg"

# no-match exits 1 in every mode (rc contract, matches the old script)
for args in "zzznope" "-c ui zzznope" "--counts zzznope" "--paths zzznope"; do
    # shellcheck disable=SC2086
    if bash "$BR" $args >/dev/null 2>&1; then
        fail "no-match for '$args' should exit 1, got 0"
    fi
done
bash "$BR" --counts zzznope >/dev/null 2>&1 && fail "--counts no-match should exit 1"

# bad usage exits 2
rc=0; bash "$BR" --bogus >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] || fail "--bogus should exit 2, got $rc"
rc=0; bash "$BR" a b >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] || fail "two filters should exit 2, got $rc"
rc=0; bash "$BR" -c >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] || fail "-c without a value should exit 2, got $rc"
rc=0; bash "$BR" -c bogus >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] || fail "bad category should exit 2, got $rc"
rc=0; bash "$BR" --counts --paths >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] || fail "--counts + --paths together should exit 2, got $rc"

# `--` ends option parsing; the next positional is still the filter
a=$(bash "$BR" vega)
b=$(bash "$BR" -- vega)
[ "$a" = "$b" ] || fail "'-- vega' should behave like 'vega'"

# --help exits 0
bash "$BR" --help >/dev/null || fail "--help should exit 0"

echo "browse regression checks OK"