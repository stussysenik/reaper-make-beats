# FAQ — beat lab

Install record and answers, 2026-11-30. Paths are on this Mac (`arm64`, macOS `26.3`).

## Q: What is installed?

- REAPER at `/Applications/REAPER.app`, resource folder `~/Library/Application Support/REAPER`
- ReaPack v1.2.6 ARM extension at `~/Library/Application Support/REAPER/UserPlugins/reaper_reapack-arm64.dylib`
- `reapack.ini` with 10 curated repos — ReaTeam Scripts, ReaTeam JSFX, ReaTeam Extensions, X-Raym, ReaperTips, reaper-keys, Tilr, Saike, Tukan, ReaPack
- Valhalla Supermassive `6.0.1v2`, FreqEcho `1.2.8`, SpaceModulator `1.2.8` — VST3 and AU in `~/Library/Audio/Plug-Ins/`
- Atlas `v2.0.0.5` VST3 at `~/Library/Audio/Plug-Ins/VST3/Atlas.vst3` — free, open source, keyboard-first wavetable synth
- 80 free JSFX files in `~/Library/Application Support/REAPER/Effects/Community-tilr` and `Community-Saike`
- 7 genre presets in `~/Documents/Blind Producers Plugins/Atlas/Community/Banks/Beatbox`
- 1 multisample bank — `CoolPiano.atp`, a Salamander Grand Piano zip, `1.1G`

## Q: How do I know the downloads are real?

- Supermassive SHA-256 `a300c8b4…ee8a8`, FreqEcho `7e8681bd…bd9424ea9cbfc53a9bdc`, SpaceMod `12033f7f…358598` — match Homebrew cask values
- Atlas SHA-256 `d653c6c8…b4b38e00ed33` — matches the GitHub release API digest
- ReaPack dylib copied byte-for-byte — `cmp` returned OK
- Five ReaPack repo indexes returned HTTP `200`

## Q: Can I build any song in modern history?

- Not literally — an exact record needs its original stems, sounds, vocals and rights
- Yes for a convincing version — genre comes from arrangement, sound selection and mixing
- The five tools cover synthesis, drums, FX and the master chain
- Real vocals, acoustic multisamples and licensed audio still need a source

## Q: Can I mix, master and distribute it?

- Mix — yes, with ReaEQ, ReaComp, ReaGate, ReaVerb and Supermassive
- Master — yes, with ReaEQ → ReaComp → optional ReaXcomp → ReaLimit → JS Loudness Meter
- Loudness targets — house and techno `-7` to `-5 LUFS`, hip-hop and trap `-9` to `-6`, pop `-10` to `-8`, true peak `-1 dBTP`
- Distribute — no, this needs a distributor account, artwork, metadata, rights clearance and delivery

## Q: Where is the live project?

- `beat-lab.rpp` — four tracks, stem items, master chain, 30-second time selection
- `stems/` — Drums, Bass, Pluck, Pad, all 16-bit 44.1 kHz
- `build_project.lua` — rebuilds the project from the stems after any REAPER restart

## Q: What are the five essentials?

- REAPER — timeline, mixer, stock ReaEQ/ReaComp/ReaLimit, ReaScript, actions
- Atlas — one synth for wavetable, FM, sample, granular, spectral, noise and speech
- 80 JSFX — tilr and Saike cover additive, physical modelling and odd effects
- Supermassive — reverb and delay for space
- One preset bank — genre starting points, not a library to collect

## Q: Where is the demo song?

- `make_demo.py` — 16 bars, 128 BPM, 30 seconds, seeded
- `demo.wav` and `demo.mp3` — playable render
- `demo-spectrum.png` and `demo-wave.png` — visual proof of the arrangement
- Four voices only: drums, bass, pluck, pad; one master chain
- Structure: 4-bar intro, 8-bar full, 4-bar strip-back

## Q: Can I make Skrillex sounds?

- Yes — Atlas brostep bank has Classic Brostep 01, Crazy Growl 01, The OG Growl and Brostep Time
- Growls, wobbles and FM bass come from Atlas wavetable/FM oscillators plus tilr `JSModulator`
- Punch and scream come from Atlas distortion, multiband dynamics and limiter, then ReaLimit on the master

## Q: Can I make Avicii sounds?

- Yes — noisy bigroom lead preset, Atlas trance gate effect, unison Analog/wavetable for supersaws
- Supermassive and ReaVerb supply the large reverb, ReaComp and ReaXcomp the glue

## Q: Can I make Fred again.. sounds?

- Partly - `Books_That_Smell_of_Leather.atp` and Atlas OpenWurli cover the intimate keyboard bed
- `CoolPiano.atp` is a 1.1G Salamander Grand Piano multisample bank, not a light preset
- Vocal chops need real vocal audio; Atlas Speech, Granular and Spectral oscillators can reshape a source, but they do not replace a recorded vocal
- Add a free vocal sample pack later if vocals become central

## Q: Any genre, no creativity limit?

- Genre comes from arrangement, sound selection and mixing, not the DAW
- This stack covers synthesis, FX, drums from JSFX and Atlas Macro models, and a full stock master chain
- Acoustic realism — real drums, strings, brass — still needs samples

## Q: Can I do it all with keyboard and mouse?

- REAPER actions list has thousands of bindable commands, plus custom-action macros and Lua/EEL2 ReaScript
- reaper-keys repo is configured for shortcut maps; MIDI/OSC learn is built in
- Atlas has no graphical panels — every control is keyboard navigable; Option K plays notes on the computer keyboard

## Q: How is it set up to feel easy?

- `I Logic V3 WC.ReaperThemeZip` installed in `~/Library/Application Support/REAPER/ColorThemes`
- Selected with `lasttheme` in `reaper.ini` — WC means no config import, so stock shortcuts stay intact
- Theme is 3.0 MB, by Blankfiles, free from the creator's public Dropbox link
- Vim-style reaper-keys is available in ReaPack but deliberately not installed — it fights the intuitive goal
- Shortcut starter: `Space` play/stop, `?` action list, `Cmd+T` new track, `Cmd+M` mixer, `S` split item, `Cmd+Z` undo

## Q: What do I still need to do?

- Restart REAPER so it scans the new VST3 and AU plugins
- In REAPER: Extensions → ReaPack → Synchronize packages, then browse and install scripts
- If macOS blocks Atlas on first load: System Settings → Privacy & Security → Open Anyway

## Q: Why is one preset 1.1G?

- `/Users/s3nik/Documents/Blind Producers Plugins/Atlas/Community/Banks/Beatbox/Keys/CoolPiano.atp` is a zip with 643 files
- It holds the full Salamander Grand Piano multisample set — 44.1 kHz, 16 bit, uncompressed WAV
- Atlas can load it, but it is the opposite of lightweight
- Removal needs your explicit yes, so I left it in place

## Q: How do I move this to another Mac?

- Clone the repo, then run `bash setup.sh` — it installs the whole stack with checksum-verified downloads
- `beat-lab.rpp` uses relative stem paths, so it opens right after the clone
- `make_demo.py` and the Lua helpers find their own folder; nothing is hardcoded to this machine
- Plugin binaries are not committed; `setup.sh` pulls them from their official sources

## Q: What did I skip and why?

- Official Vital — free but account-gated; Atlas is the same engine, no account, plus arpeggiator
- DSP-Ports-JSFX — 1.9 GB of sample dependencies, too heavy for the lightweight brief
- Paid sample libraries and third-party EQs/compressors — REAPER stock FX and Atlas cover the job
