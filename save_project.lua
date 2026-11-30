local src = debug.getinfo(1, "S").source:match("^@(.*)$") or ""
local dir = src:match("^(.*)/[^/]+$") or "."
reaper.Main_SaveProjectEx(0, dir .. "/beat-lab.rpp", 0)
