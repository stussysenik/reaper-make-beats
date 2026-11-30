local src = debug.getinfo(1, "S").source:match("^@(.*)$") or ""
local dir = src:match("^(.*)/[^/]+$") or "."

local master = reaper.GetMasterTrack(0)
local idx = reaper.TrackFX_AddByName(
  master, "JS: Loudness Meter Peak/RMS/LUFS (Cockos)", false, -1
)
if idx < 0 then
  reaper.ShowConsoleMsg("loudness meter not found\n")
end
reaper.Main_SaveProjectEx(0, dir .. "/beat-lab.rpp", 0)
