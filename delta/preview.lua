-- Run with ("xav"), ("silent") or ("aod"). Only the selected intro is cached.
local mode = ... or "xav"
local entries = {xav="KeroXavSound.lua", silent="KeroXav.lua", aod="KeroAOD.lua"}
assert(entries[mode], "Expected xav, silent or aod")
assert(readfile and writefile and (getcustomasset or getsynasset), "Local asset support required")
local base = "https://raw.githubusercontent.com/KeroTwT/Kero-Hub/refs/heads/codex/delta-preview/delta/"
local sizes = {
    ["KeroRacingV1.png"] = 689288,
    ["KeroAOD45_v3_1.png"] = 158622,
    ["KeroAOD45_v3_2.png"] = 197851,
    ["KeroAOD45_v3_3.png"] = 232662,
    ["KeroAOD45_v3_4.png"] = 331557,
    ["KeroAOD45_v3_5.png"] = 559195,
    ["KeroAOD45_v3_6.png"] = 605457,
    ["KeroAOD45_v3_7.png"] = 650819,
    ["KeroAOD45_v3_8.png"] = 355761,
    ["KeroXav4.ogg"] = 82945,
    ["KeroXav1_1.jpg"] = 222649,
    ["KeroXav1_2.jpg"] = 224137,
    ["KeroXav1_3.jpg"] = 224651,
    ["KeroXav1_4.jpg"] = 223995,
    ["KeroXav1_5.jpg"] = 226299,
    ["KeroXav1_6.jpg"] = 227139,
    ["KeroXav1_7.jpg"] = 223125,
    ["KeroXav1_8.jpg"] = 234872,
    ["KeroXav1_9.jpg"] = 234157,
    ["KeroXav1_10.jpg"] = 243661,
    ["KeroXav1_11.jpg"] = 214802,
    ["KeroXav1_12.jpg"] = 219441,
    ["KeroXav1_13.jpg"] = 208359,
    ["KeroXav1_14.jpg"] = 237567,
    ["KeroXav1_15.jpg"] = 252030,
    ["KeroXav1_16.jpg"] = 245637,
    ["KeroXav1_17.jpg"] = 245688,
    ["KeroXav1_18.jpg"] = 252839,
    ["KeroXav1_19.jpg"] = 231790,
    ["KeroXav1_20.jpg"] = 231041,
}
local function fetch(file)
    local ok, data = pcall(function() return readfile(file) end)
    if ok and type(data)=="string" and #data==sizes[file] then return end
    for attempt=1,3 do
        local success, bytes = pcall(function() return game:HttpGet(base..file) end)
        if success and type(bytes)=="string" and #bytes==sizes[file] then
            writefile(file, bytes)
            return
        end
        task.wait(attempt*.3)
    end
    error("Download failed for "..file)
end
local queue={"KeroRacingV1.png"}
if mode=="xav" then table.insert(queue,"KeroXav4.ogg") end
for i=1,(mode=="aod" and 8 or 20) do
    table.insert(queue, mode=="aod" and ("KeroAOD45_v3_"..i..".png") or ("KeroXav1_"..i..".jpg"))
end
local nextIndex, workers = 1,4
for i=1,4 do
    task.spawn(function()
        while nextIndex<=#queue do
            local file=queue[nextIndex]
            nextIndex=nextIndex+1
            local ok,err=pcall(fetch,file)
            if not ok then warn(err) end
        end
        workers=workers-1
    end)
end
local deadline=os.clock()+30
while workers>0 and os.clock()<deadline do task.wait() end
local source=game:HttpGet(base..entries[mode])
return assert(loadstring(source,entries[mode]))()
