-- Build the four-voice beat-lab project from the rendered stems.
-- Derives its own folder, so a clone works without editing paths.
local src = debug.getinfo(1, "S").source:match("^@(.*)$") or ""
local dir = src:match("^(.*)/[^/]+$") or "."

local names = { "Drums", "Bass", "Pluck", "Pad" }
local files = {
  "stems/drums.wav", "stems/bass.wav",
  "stems/pluck.wav", "stems/pad.wav",
}

for i = 1, 4 do
  reaper.InsertTrackAtIndex(i - 1, true)
  local track = reaper.GetTrack(0, i - 1)
  reaper.GetSetMediaTrackInfo_String(track, "P_NAME", names[i], true)

  local item = reaper.AddMediaItemToTrack(track)
  local take = reaper.AddTakeToMediaItem(item)
  local source = reaper.PCM_Source_CreateFromFile(dir .. "/" .. files[i])
  reaper.SetMediaItemTake_Source(take, source)
  reaper.SetMediaItemInfo_Value(item, "D_POSITION", 0)
  reaper.SetMediaItemInfo_Value(item, "D_LENGTH", 30)
  reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", names[i], true)
  reaper.UpdateItemInProject(item)
end

local master = reaper.GetMasterTrack(0)
local chain = {
  "VST: ReaEQ (Cockos)",
  "VST: ReaComp (Cockos)",
  "VST: ReaLimit (Cockos)",
  "JS: Loudness Meter Peak/RMS/LUFS (Cockos)",
}
for _, name in ipairs(chain) do
  if reaper.TrackFX_AddByName(master, name, false, -1) < 0 then
    reaper.ShowConsoleMsg("FX not found: " .. name .. "\n")
  end
end

reaper.GetSet_LoopTimeRange(true, false, 0, 30, false)
local project = dir .. "/beat-lab.rpp"
reaper.Main_SaveProjectEx(0, project, 0)

-- Keep the saved project portable: media paths relative to the .rpp.
local f = io.open(project, "r")
local text = f:read("*a")
f:close()
text = text:gsub(dir .. "/stems/", "stems/")
f = io.open(project, "w")
f:write(text)
f:close()
reaper.UpdateArrange()
