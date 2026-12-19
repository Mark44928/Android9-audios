<h1 align="center">Android 9 Audio Files</h1>

[![CI](https://github.com/Mark44928/Android9-audios/actions/workflows/ci.yml/badge.svg)](https://github.com/Mark44928/Android9-audios/actions/workflows/ci.yml)
[![Pages](https://github.com/Mark44928/Android9-audios/actions/workflows/pages.yml/badge.svg)](https://github.com/Mark44928/Android9-audios/actions/workflows/pages.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<p align="center">
  <b>📦 217 stock ringtones, alarms, notifications, and UI sounds extracted from Android 9 (Pie) — all in .ogg format.</b>
</p>

<p align="center">
  <a href="https://github.com/Mark44928/Android9-audios/stargazers"><img src="https://img.shields.io/github/stars/Mark44928/Android9-audios?color=f0bd00" alt="Stars"/></a>
  <a href="https://github.com/Mark44928/Android9-audios/network/members"><img src="https://img.shields.io/github/forks/Mark44928/Android9-audios?color=00b8d9" alt="Forks"/></a>
  <a href="https://github.com/Mark44928/Android9-audios/issues"><img src="https://img.shields.io/github/issues/Mark44928/Android9-audios?color=ff6b6b" alt="Issues"/></a>
  <a href="https://github.com/Mark44928/Android9-audios/blob/main/LICENSE"><img src="https://img.shields.io/github/license/Mark44928/Android9-audios?color=blue" alt="License"/></a>
  <img src="https://img.shields.io/badge/Android-9%20(Pie)-green" alt="Android Version"/>
  <img src="https://img.shields.io/badge/files-217-blue" alt="File Count"/>
  <img src="https://img.shields.io/badge/list%20version-v1.2.0-blue" alt="Version"/>
  <img src="https://img.shields.io/badge/size-~8.3MiB-orange" alt="Size"/>
</p>

---

> **What is this?** A collection of 217 stock `.ogg` audio files extracted from Android 9 (Pie). Use them to restore default ringtones, alarms, notifications, and system sounds on custom ROMs, or as production-ready audio assets in your Android app projects.

<p align="center"><img src="docs/screenshot-catalog.png" width="720" alt="Android9-audios searchable catalog"></p>

<p align="center"><img src="docs/screenshot-browse.png" width="720" alt="Browsing the archive without extracting"></p>

**Keywords:** android, audio, ringtones, alarms, notifications, ui-sounds, ogg, sound-assets, android-9, android-pie, custom-rom, android-development, media-files, stock-sounds

## Table of Contents

- [What's Inside](#whats-inside)
- [Perfect For](#perfect-for)
- [Download](#download)
  - [How verification works](#how-verification-works)
  - [Browse, play, and pick a track](#browse-play-and-pick-a-track)
- [Installation](#installation)
- [File Listing](#file-listing)
- [Contributing](#contributing)
- [Changelog](#changelog)
- [License](#license)

---

## What's Inside

| Category | Count | Description |
|:---|:---|:---|
| **Alarms** | 23 | Wake-up tones — Beep, Argon, Carbon, Helium, Neon, and more |
| **Notifications** | 75 | Alert sounds — Adara, Beat Box, Cricket, Vega, and more |
| **Ringtones** | 102 | Call tones — ANDROMEDA, Backroad, CrazyDream, Hydra, and more |
| **UI Sounds** | 17 | System tones — Dock, Lock, Camera Click, Wireless Charging, and more |
| **Total** | **217** | All files in `.ogg` (Vorbis) format — 190 at 44.1 kHz and 27 at 48 kHz |

---

## Perfect For

- **Custom ROM developers** restoring stock Android 9 audio assets
- **App developers** needing production-ready `.ogg` notification and alarm sounds
- **Theming enthusiasts** rebuilding system sound packages
- **AOSP contributors** working on media and audio integration

---

## Download

[Download the archive (8.3 MiB)](https://github.com/Mark44928/Android9-audios/raw/main/audios%20from%20Android%209.7z)

Verify the download (optional):

```bash
sha256sum "audios from Android 9.7z"
# 8f175277be1444a6b7b79f288d14ae9302f7b34f55a0bbba5f80d13ea6973742
```

The checksum is also in [`SHA256SUMS.txt`](SHA256SUMS.txt).

Extract the archive with 7-Zip (`pkg install 7zip` on Termux, `7z x` on Linux/Windows):

```bash
7z x "audios from Android 9.7z"
# creates audio/alarms, audio/notifications, audio/ringtones, audio/ui
```

Or use the bundled extract-and-verify script — it extracts into `$TMPDIR` and
checks **every one of the 217 files** against the per-file checksums in
[`SHA256SUMS-full.txt`](SHA256SUMS-full.txt) (the outer `SHA256SUMS.txt` only
proves the `.7z` itself is intact; the full list proves the contents are):

```bash
bash extract.sh
# keep only some categories (all 217 files are still verified first)
bash extract.sh --only alarms,ui
```

> **Heads-up — 10 filenames collide case-insensitively.** Ten basenames exist
> twice in the archive (e.g. `Argon` in both *alarms* and *notifications*;
> `ANDROMEDA`/`Andromeda`, `Hydra`/`hydra`, `Perseus`/`PERSEUS`, `Vega`/`vega`,
> `Arcturus`/`arcturus`, `UrsaMinor`/`ursaminor`, `CanisMajor`/`CANISMAJOR`,
> `Helium`/`helium`, `Krypton`/`krypton`). Extracting to a case-insensitive
> filesystem (Windows, macOS default, exFAT/FAT) silently overwrites one of the
> pair. Extract on Linux/ext4, or extract into two separate folders, if you
> need both variants.

Verify the download any time with the bundled checker (it checks the SHA-256
**and** that the archive still holds all 217 files):

```bash
bash verify.sh
```

### How verification works

Three independent layers, all re-derived from the committed archive itself —
nothing is trusted from memory, and no script ever writes into the repo
(extraction always lands under `$TMPDIR`):

1. **Outer archive** — `verify.sh` checks the `.7z`'s SHA-256 against
   [`SHA256SUMS.txt`](SHA256SUMS.txt) and asserts it still holds exactly 217
   `.ogg` files, so a truncated or re-packed archive fails loudly.
2. **Inner files** — `extract.sh` verifies the outer hash *before* extracting,
   then checks all 217 extracted files byte-for-byte against
   [`SHA256SUMS-full.txt`](SHA256SUMS-full.txt) — the outer checksum alone
   cannot detect corruption inside the archive.
3. **Documented stats** — `tests/audio_stats.sh` re-extracts the archive and
   re-derives every number this README advertises (file counts, sample rates),
   so the docs cannot drift from the payload; `gen-catalog.sh --check` does
   the same for `catalog.html`.

Make targets wrap the same scripts:

```bash
make check         # layers 1 + 3 (SHA-256 + file count, stats re-derivation)
make test          # fast regression tests (playlist export, catalog drift)
make extract       # layer 2 (extract to $TMPDIR, verify all 217 files)
make catalog       # regenerate catalog.html from the archive listing
make browse        # grouped listing of the archive contents
make clean         # remove $TMPDIR leftovers
```

### Browse, play, and pick a track

Want to see what's inside without unpacking anything? `browse.sh` is a
read-only listing — it writes nothing:

```bash
bash browse.sh                  # grouped listing: category, count, size, total
bash browse.sh alarm            # case-insensitive name filter
bash browse.sh -c ui            # only one category (alarms|notifications|ringtones|ui)
bash browse.sh --counts         # category summary only
bash browse.sh --paths          # one archive path per line (pipe-friendly)
bash browse.sh --page           # page the listing through $PAGER
```

Playing these on a desktop player? `export-m3u.sh` writes an `.m3u`
playlist of every track in archive order (paths, no extraction), so you can
hand it straight to VLC/mpv after `extract.sh`:

```bash
bash export-m3u.sh                 # -> $TMPDIR/android9-audios.m3u (217 tracks; paths point into the default extraction tree)
bash export-m3u.sh ~/my-list.m3u   # custom destination (paths stay archive-relative)
bash export-m3u.sh --shuffle       # randomised track order
```

Need just one? `random.sh` picks a random track from the archive; `--extract`
copies that single file to `$TMPDIR/android9-random` (nothing is written into
the repo):

```bash
bash random.sh                # prints one track path
bash random.sh --category alarms   # only alarm tones
bash random.sh --category ringtones --count 5  # five unique ringtones
bash random.sh --list --category notifications   # show matching paths
bash random.sh --extract      # prints it and extracts just that file
```

Prefer a browser? [`catalog.html`](catalog.html) is a searchable, fully
offline catalog of all 217 tracks grouped by category — filter by name, jump
to a category, sort by size, and watch per-category totals. No audio files
are hosted there; the page only lists the archive's internal paths (durations
aren't stored in the archive listing, so none are shown). It is generated
from the archive itself, drift-checked in CI, and deployed with GitHub Pages:

```bash
bash gen-catalog.sh           # regenerate catalog.html from `7z l -slt`
bash gen-catalog.sh --check   # exit 0 if catalog.html is up to date (CI)
```

---

## Installation

### On a rooted Android device

1. Extract the `.7z` archive (see above) — it lands in `$TMPDIR/android9-audios-extract/`
2. Push the files to your system partition:

```bash
# Remount system as read-write
adb root
adb remount

# Push all audio files (from the extracted tree — extract.sh prints its path; default below)
cd /data/data/com.termux/files/usr/tmp/android9-audios-extract
adb push audio/alarms/ /system/media/audio/alarms/
adb push audio/notifications/ /system/media/audio/notifications/
adb push audio/ringtones/ /system/media/audio/ringtones/
adb push audio/ui/ /system/media/audio/ui/

# Reboot
adb reboot
```

### On a custom ROM

1. Extract the `.7z` archive
2. Copy the desired files to your ROM's `system/media/audio/` directory before flashing

### As a developer

Use these `.ogg` files as placeholder or default sounds in your Android app projects.

---

## File Listing

<details>
<summary><b>Alarms (23 files)</b></summary>

Alarm_Beep_01.ogg, Alarm_Beep_02.ogg, Alarm_Beep_03.ogg, Alarm_Buzzer.ogg, Alarm_Classic.ogg, Alarm_Rooster_02.ogg, Argon.ogg, Barium.ogg, Carbon.ogg, Cesium.ogg, Fermium.ogg, Hassium.ogg, Helium.ogg, Krypton.ogg, Neon.ogg, Neptunium.ogg, Nobelium.ogg, Osmium.ogg, Oxygen.ogg, Platinum.ogg, Plutonium.ogg, Promethium.ogg, Scandium.ogg

</details>

<details>
<summary><b>Notifications (75 files)</b></summary>

Adara.ogg, Aldebaran.ogg, Altair.ogg, Alya.ogg, Antares.ogg, Antimony.ogg, Arcturus.ogg, Argon.ogg, Beat_Box_Android.ogg, Bellatrix.ogg, Beryllium.ogg, Betelgeuse.ogg, CaffeineSnake.ogg, Canopus.ogg, Capella.ogg, Castor.ogg, CetiAlpha.ogg, Cobalt.ogg, Cricket.ogg, DearDeer.ogg, Deneb.ogg, Doink.ogg, DontPanic.ogg, Drip.ogg, Electra.ogg, F1_MissedCall.ogg, F1_New_MMS.ogg, F1_New_SMS.ogg, Fluorine.ogg, Fomalhaut.ogg, Gallium.ogg, Heaven.ogg, Helium.ogg, Highwire.ogg, Hojus.ogg, Iridium.ogg, Krypton.ogg, KzurbSonar.ogg, Lalande.ogg, Merope.ogg, Mira.ogg, OnTheHunt.ogg, Palladium.ogg, Plastic_Pipe.ogg, Polaris.ogg, Pollux.ogg, Procyon.ogg, Proxima.ogg, Radon.ogg, Rubidium.ogg, Selenium.ogg, Shaula.ogg, Sirrah.ogg, SpaceSeed.ogg, Spica.ogg, Strontium.ogg, Syrma.ogg, TaDa.ogg, Talitha.ogg, Tejat.ogg, Thallium.ogg, Tinkerbell.ogg, Upsilon.ogg, Vega.ogg, Voila.ogg, Xenon.ogg, Zirconium.ogg, arcturus.ogg, moonbeam.ogg, pixiedust.ogg, pizzicato.ogg, regulus.ogg, sirius.ogg, tweeters.ogg, vega.ogg

</details>

<details>
<summary><b>Ringtones (102 files)</b></summary>

ANDROMEDA.ogg, Andromeda.ogg, Aquila.ogg, ArgoNavis.ogg, Atria.ogg, BOOTES.ogg, Backroad.ogg, BeatPlucker.ogg, BentleyDubs.ogg, Big_Easy.ogg, BirdLoop.ogg, Bollywood.ogg, BussaMove.ogg, CANISMAJOR.ogg, CASSIOPEIA.ogg, Cairo.ogg, Calypso_Steel.ogg, CanisMajor.ogg, CaribbeanIce.ogg, Carina.ogg, Centaurus.ogg, Champagne_Edition.ogg, Club_Cubano.ogg, CrayonRock.ogg, CrazyDream.ogg, CurveBall.ogg, Cygnus.ogg, DancinFool.ogg, Ding.ogg, DonMessWivIt.ogg, Draco.ogg, DreamTheme.ogg, Eastern_Sky.ogg, Enter_the_Nexus.ogg, Eridani.ogg, EtherShake.ogg, FreeFlight.ogg, FriendlyGhost.ogg, Funk_Yall.ogg, GameOverGuitar.ogg, Gimme_Mo_Town.ogg, Girtab.ogg, Glacial_Groove.ogg, Growl.ogg, HalfwayHome.ogg, Hydra.ogg, InsertCoin.ogg, Kuma.ogg, LoopyLounge.ogg, LoveFlute.ogg, Lyra.ogg, Machina.ogg, MidEvilJaunt.ogg, MildlyAlarming.ogg, Nairobi.ogg, Nassau.ogg, NewPlayer.ogg, No_Limits.ogg, Noises1.ogg, Noises2.ogg, Noises3.ogg, OrganDub.ogg, Orion.ogg, PERSEUS.ogg, Paradise_Island.ogg, Pegasus.ogg, Perseus.ogg, Playa.ogg, Pyxis.ogg, Rasalas.ogg, Revelation.ogg, Rigel.ogg, Ring_Classic_02.ogg, Ring_Digital_02.ogg, Ring_Synth_02.ogg, Ring_Synth_04.ogg, Road_Trip.ogg, RomancingTheTone.ogg, Safari.ogg, Savannah.ogg, Scarabaeus.ogg, Sceptrum.ogg, Seville.ogg, Shes_All_That.ogg, SilkyWay.ogg, SitarVsSitar.ogg, Solarium.ogg, SpringyJalopy.ogg, Steppin_Out.ogg, Terminated.ogg, Testudo.ogg, Themos.ogg, Third_Eye.ogg, Thunderfoot.ogg, TwirlAway.ogg, URSAMINOR.ogg, UrsaMinor.ogg, VeryAlarmed.ogg, Vespa.ogg, World.ogg, Zeta.ogg, hydra.ogg

</details>

<details>
<summary><b>UI Sounds (17 files)</b></summary>

Dock.ogg, Effect_Tick.ogg, KeypressDelete.ogg, KeypressInvalid.ogg, KeypressReturn.ogg, KeypressSpacebar.ogg, KeypressStandard.ogg, Lock.ogg, LowBattery.ogg, Trusted.ogg, Undock.ogg, Unlock.ogg, VideoRecord.ogg, VideoStop.ogg, WirelessChargingStarted.ogg, camera_click.ogg, camera_focus.ogg

</details>

---

## Contributing

Found a missing file or want to add audio from another Android version? Open a PR or [submit an issue](https://github.com/Mark44928/Android9-audios/issues). All contributors follow the [Code of Conduct](CODE_OF_CONDUCT.md).

---

## Changelog

### v1.2.0
- **Catalog overhaul**: `catalog.html` now shows track names with sizes (full
  archive path on hover), per-category and running size totals, a name/size
  sort control, and an accessible live result count — restyled to match the
  homepage's paper/ink palette. The archive's byte size is injected at
  generation time instead of being hardcoded
- **`browse.sh` upgrade**: grouped listing with per-category counts and sizes,
  `-c/--category` filter, `--counts` summary mode, `--paths` machine-readable
  mode (the old output format), `--page` pager support, and `--help`
- `tests/audio_stats.sh` now removes its temporary extraction tree on exit
- New Makefile targets: `make test`, `make catalog`, `make catalog-check`,
  `make browse`

### v1.1.0
- `verify.sh` now asserts the archive still holds **217** files (a truncated or
  re-packed archive fails loudly instead of shipping half the sounds)
- **Per-file checksums**: new [`SHA256SUMS-full.txt`](SHA256SUMS-full.txt) with
  the SHA-256 of every one of the 217 files, and `extract.sh` to extract +
  verify them (the outer checksum cannot detect inner-file corruption)
- Corrected the "all files at 44.1 kHz" claim: the real distribution is
  **190 files at 44.1 kHz and 27 at 48 kHz**
- Documented the 10 case-insensitive basename collisions and clarified AOSP
  (Apache-2.0) vs repo-file (MIT) licensing
- CI verifies archive integrity, file count, per-file checksums, and every
  README stat against the archive itself

---

## 🛠️ More from Mark44928

Tiny tools from the same family:

- [Pythonator](https://github.com/Mark44928/Pythonator) — Python rewrite of Plusalator — stdlib-only, `--eval`/`--json`
- [Solvamath](https://github.com/Mark44928/Solvamath) — terminal math puzzle game — seven puzzle types, daily seed, achievements
- [Bluney](https://github.com/Mark44928/Bluney) — blue-injected theme family — dark + light, single palette.json
- [Fluffless Prompt](https://github.com/Mark44928/FlufflessPrompt) — quiet Oh My Zsh theme — Git state, exit codes, clock
- [Weatui](https://github.com/Mark44928/Weatui) — friendly Open-Meteo weather TUI — saved cities, forecasts, no API key
- [Yellen](https://github.com/Mark44928/Yellen) — golden-yellow theme family — dark + light, single palette.json
- [Mark44928](https://github.com/Mark44928) — profile and project index
- [plusafetch](https://github.com/Mark44928/plusafetch) — C++23 fetch for Termux — ~23 ms, zero subprocesses on the default path
- [Plusalator](https://github.com/Mark44928/Plusalator) — C++17 calculator REPL — Qalculate-flavored, ghost autosuggest, 19 themes
- [GrubBlastersHTML](https://github.com/Mark44928/GrubBlastersHTML) — Turn-based artillery in one HTML file — 73 weapons, fully destructible terrain
- [SnakTUI](https://github.com/Mark44928/SnakTUI) — Snake game for the terminal — Textual + Python
- [Easy-Termux-Package-Manager](https://github.com/Mark44928/Easy-Termux-Package-Manager) — fzf-driven package manager for Termux — snapshots, audit, 194 tests
- [NoNameOS](https://github.com/Mark44928/NoNameOS) — OS simulation in a single C++17 file — virtual FS, real shell
- [Greenit](https://github.com/Mark44928/Greenit) — green-injected theme family — dark + light, single palette.json
- [CalculaHTML](https://github.com/Mark44928/CalculaHTML) — static HTML calculator — 16 themes + System mode, zero deps
- [android12-fastfetch](https://github.com/Mark44928/android12-fastfetch) — fastfetch config for Android 12 + native X11 Termux desktops
- [debloat-android-tv](https://github.com/Mark44928/debloat-android-tv) — ADB debloat for rooted Android 9+ TV sticks & boxes

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

> **Note on licensing:** The audio files themselves are stock AOSP assets
> (covered by the Apache License 2.0 in the Android source tree); this repo's
> MIT license covers the repository files (`verify.sh`, docs, checksums) — not
> the audio payload. Respect the AOSP terms when redistributing the sounds.

---

<p align="center">
  <i>Classic Android 9 sounds, preserved and organized.</i>
</p>

---

<div align="center">
<img width="100%" src="https://api.star-history.com/svg?repos=Mark44928/Android9-audios&amp;type=Date" alt="Star history" />
</div>

---

**More projects:** [Mark44928's hub](https://mark44928.github.io/Mark44928/) — a family of mostly small tools for Termux, Linux, and the terminal; a few TUIs lean on Textual or FTXUI.
