# Android9-audios — Makefile
# Audio archive verification repo. No build step: the payload is a committed
# .7z. Every script works under TMPDIR and never extracts into the repo.
#
#   make check         verify SHA256 + file count, re-derive stats (extracts to TMPDIR)
#   make test          fast regression tests, no extraction (playlist export, catalog drift)
#   make extract       extract the archive to TMPDIR (never into the repo)
#   make catalog       regenerate catalog.html from the archive listing
#   make catalog-check exit 0 if catalog.html matches the archive (CI)
#   make browse        list the archive contents grouped by category
#   make clean         remove any TMPDIR leftovers this Makefile created

# Respect $TMPDIR when set; fall back to Termux path on Android, /tmp on Linux.
TMPDIR ?= $(shell if [ -n "$$TERMUX_VERSION" ]; then echo "/data/data/com.termux/files/usr/tmp"; else echo "/tmp"; fi)
export TMPDIR

.PHONY: check test extract catalog catalog-check browse clean

check:
	bash verify.sh
	bash tests/audio_stats.sh

# Fast tests only — the heavy stats extraction lives in `check` so the two
# can be run independently without paying for extraction twice.
test:
	bash tests/test_export_m3u.sh
	bash tests/test_browse.sh
	bash gen-catalog.sh --check

extract:
	bash extract.sh

catalog:
	bash gen-catalog.sh

catalog-check:
	bash gen-catalog.sh --check

browse:
	bash browse.sh

clean:
	@test -n "$$TMPDIR" || { echo "ERROR: TMPDIR is empty — refusing to clean" >&2; exit 1; }
	rm -rf "$$TMPDIR/android9-audios-extract" "$$TMPDIR/android9-audios-only" "$$TMPDIR/a9-stats"
