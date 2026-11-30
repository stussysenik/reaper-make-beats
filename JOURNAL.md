# Journal — beat lab

## 2026-11-30

- Made stem paths relative in `beat-lab.rpp`. Absolute `/Users/s3nik/...` paths made the project unusable on another machine. Verified REAPER resolves `stems/drums.wav` back to the full path at load by reading source filenames from the four tracks.
- Made `make_demo.py` and all Lua helpers derive their folder from their own file path. Similar reason: a clone must not need edits.
- Added `setup.sh` with SHA-256 checks for ReaPack, three Valhalla DMGs and Atlas. The Valhalla hashes match the current Homebrew casks; Atlas matches the GitHub release digest.
- Kept the iLogic WC theme rather than the configured variant. WC means no config import, so stock shortcuts stay intact — the intuitive goal.
- Skipped `CoolPiano.atp` in the setup script. At 1.1G of uncompressed samples it contradicts the lightweight brief; seven small genre presets cover the same creative role.
- Created this repo for portability. Remote creation is owner-authorized in the request.
