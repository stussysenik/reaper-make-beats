# reaper-make-beats

A portable, free REAPER setup: five essentials, one demo song, one live project.
Keyboard and mouse, no plugin collecting.

## Quick start

- Install REAPER 7 on macOS, then run `bash setup.sh`
- Open `beat-lab.rpp` in REAPER — four tracks with waveforms and a stock master chain
- Press `Space` to play; `?` opens the action list

`setup.sh` installs ReaPack, three Valhalla plugins, Atlas, 80 JSFX, the iLogic
theme and seven Atlas presets. Every binary download is SHA-256 verified.
It prompts for `sudo` once for the Valhalla installers.

## Regenerate the song

```sh
python3 -m pip install numpy scipy
python3 make_demo.py
```

Seeded and deterministic: the same 30-second song and four stems come back.
`ffmpeg` is optional; it makes `demo.mp3` and `demo-spectrum.png`.

## What is in the repo

| Path | Role |
|---|---|
| `FAQ.md` | What is installed, why, and what is still missing |
| `JOURNAL.md` | Decisions, dated |
| `setup.sh` | Reproduces the stack on a fresh Mac |
| `make_demo.py` | Renders demo and four stems |
| `beat-lab.rpp` | Live REAPER project; media paths are relative |
| `stems/` | Drums, bass, pluck, pad |
| `build_project.lua` | Rebuilds the project from the stems inside REAPER |
| `fix_meter.lua`, `save_project.lua` | Small project helpers |

## Portability notes

- Project media paths are relative (`stems/drums.wav`), verified by loading the
  project in REAPER and reading back the resolved source filenames
- Lua scripts derive their folder from their own path — no hardcoded `/Users/...`
- Machine-level installs stay in `setup.sh`; no plugin binaries are committed
- Theme and community presets are downloaded from their authors' public links
- `CoolPiano.atp` is deliberately skipped: 1.1G of uncompressed piano samples

## Limits

Mixing and mastering work here. Distribution does not — it needs a distributor
account, artwork, metadata and rights clearance. See `FAQ.md`.
