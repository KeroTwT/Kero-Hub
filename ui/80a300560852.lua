return (function(...)
return function(config,createLedger,createView)
local E=type(getgenv)=="function" and getgenv() or _G
local P=config.Player or game:GetService("Players").LocalPlayer
config.Player=P;config.Privacy=config.Privacy or {}
local RS,HTTP=game:GetService("RunService"),game:GetService("HttpService")
local C={Alive=true,Enabled=false,Nodes={},Connections={},GlobalConnections={},TextCache={},Hooks={},Cleanups={}}
local previous=E.__KeroBlackScreen
if previous and type(previous.Destroy)=="function" and previous.Destroy()==false then return previous end
E.__KeroBlackScreen=C;config.Owner.BlackScreenController=C;config.Owner.AFKDashboard=C
local root="KeroHub_AFK";local folder=root.."/"..tostring(game.GameId);local file=folder.."/"..tostring(P.UserId)..".json"
local fs=type(readfile)=="function" and type(writefile)=="function" and type(isfile)=="function" and type(makefolder)=="function" and type(isfolder)=="function"
if fs then local ok=pcall(function()if not isfolder(root)then makefolder(root)end;if not isfolder(folder)then makefolder(folder)end end);fs=ok end
local function read(path) if fs and isfile(path) then return HTTP:JSONDecode(readfile(path)) end end
local writing=false
C.Session=createLedger({UserId=P.UserId,UniverseId=game.GameId,Clock=os.clock,
Read=function()return read(file)end,ReadBackup=function()return read(file..".bak")end,
Write=function(data)
if not fs or writing then return false end
writing=true
local ok,reason=pcall(function()
local raw=HTTP:JSONEncode(data)
writefile(file..".pending",raw);assert(readfile(file..".pending")==raw,"Pending session verification failed")
if isfile(file) then
local oldOK,oldRaw=pcall(readfile,file)
if oldOK and type(oldRaw)=="string" and oldRaw~=raw and oldRaw:sub(1,1)=="{" then
writefile(file..".bak",oldRaw)
end
end
writefile(file,raw);assert(readfile(file)==raw,"Session verification failed")
end)
writing=false;if not ok then C.SaveError=tostring(reason):sub(1,300) end
return ok
end})
local function notify(message)
pcall(function()config.Library:Notify({Title="AFK Dashboard",Content=message,Duration=5})end)
end
local function failure(stage,reason)
local message=stage..": "..tostring(reason):sub(1,300)
if C.LastError~=message then C.LastError=message;warn("[AFK Dashboard/"..config.Key.."] "..message) end
end
function C.UI(fn,...)
local get=getthreadidentity or getidentity or get_thread_identity
local set=setthreadidentity or setidentity or set_thread_identity
local old,changed
if type(get)=="function" and type(set)=="function" then
local ok,id=pcall(get);if ok and type(id)=="number" and id~=8 and pcall(set,8)then old,changed=id,true end
end
local ok,value=pcall(fn,...);if changed then pcall(set,old)end
if not ok then failure("UI",value)end;return ok,value
end
local location=tostring(game.PlaceId).."/"..tostring(game.JobId)
local cursors=C.Session.Data.Cursors
local cursor=type(cursors[location])=="table" and cursors[location] or {Epoch=0}
if type(cursor.Epoch)~="number" or cursor.Epoch<0 then cursor={Epoch=0}end
cursors[location]=cursor
local cursorCount=0;for _ in pairs(cursors)do cursorCount=cursorCount+1 end
if cursorCount>24 then
for k in pairs(cursors)do
if k~=location then cursors[k]=nil;cursorCount=cursorCount-1;if cursorCount<=24 then break end end
end
end
local function round(snapshot)
local core=tostring(snapshot.Round or "")
local final=snapshot.Final==true
if cursor.Ended and not final and snapshot.Active==true then
cursor.Epoch=cursor.Epoch+1;cursor.Ended=false;cursor.Core=core;C.Observation=nil
elseif not cursor.Ended and cursor.Core and core~=cursor.Core and snapshot.Active==true then
cursor.Epoch=cursor.Epoch+1;cursor.Core=core;C.Observation=nil
end
cursor.Core=cursor.Core or core
if final then cursor.Ended=true end
C.RoundKey=location.."/"..tostring(cursor.Epoch)
return C.RoundKey
end
local observing=false
function C.Observe()
if not C.Alive or observing then return end
observing=true
local ok,snapshot=pcall(config.Read)
if not ok or type(snapshot)~="table" then observing=false;failure("Reader",snapshot);return end
C.Snapshot=snapshot
local key=round(snapshot)
if snapshot.Final==true then
local now=os.clock();local observation=C.Observation
if not observation or observation.Key~=key then observation={Key=key,At=now};C.Observation=observation end
local rewards=snapshot.Rewards or {}
local parts={};for name,amount in pairs(rewards)do parts[#parts+1]=tostring(name).."="..tostring(amount)end;table.sort(parts)
local signature=table.concat(parts,";")
if observation.Signature~=signature then observation.Signature=signature;observation.ChangedAt=now end
if observation.Outcome~=snapshot.Outcome then observation.Outcome=snapshot.Outcome;observation.OutcomeChangedAt=now end
local outcomeSettled=snapshot.TrustedOutcome~=false or now-observation.At>=.15 and now-(observation.OutcomeChangedAt or now)>=.1
local settled=snapshot.TrustedRewards==true or now-observation.At>=.8 and now-(observation.ChangedAt or now)>=.35
local changed=C.Session.Apply(key,outcomeSettled and snapshot.Outcome or nil,settled and rewards or nil)
if changed then C.Persist()end
end
observing=false
end
local lastWrittenAt=0
function C.Persist(force)
local nowClock=os.clock()
if force~=true and not C.Session.Dirty and nowClock-lastWrittenAt<60 then return true end
C.Session.Data.Diagnostic={Build="windui-afk-v2-1",Key=config.Key,LastError=C.LastError,SaveError=C.SaveError,
RoundKey=C.RoundKey,PlaceId=game.PlaceId,JobId=game.JobId,SavedAt=os.time()}
local ok=C.Session.Save()
if ok then lastWrittenAt=os.clock() elseif fs then failure("Save",C.SaveError or "Retrying") end
return ok
end
function C.Save()C.Observe();return C.Persist(true)end
function C.DisconnectView()
for _,connection in ipairs(C.Connections)do pcall(function()connection:Disconnect()end)end;C.Connections={}
end
local syncing=false
function C.SyncToggle(value)
if C.Toggle and not syncing then syncing=true;pcall(function()C.Toggle:Set(value)end);syncing=false end
end
function C.Remember(value)
if not C.Cleaning and config.Preference and config.Preference.Get()~=value then config.Preference.Set(value)end
end
local function text(key,value)
local node=C.Nodes[key];value=tostring(value or "—")
if node and C.TextCache[key]~=value then node.Text=value;C.TextCache[key]=value end
end
local function number(value,sign)
if type(value)~="number"then return "—"end
local t=tostring(math.floor(value)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
return (sign and "+" or "")..t
end
local function timer(value)
value=math.floor(value);return string.format("%02d:%02d:%02d",math.floor(value/3600),math.floor(value/60)%60,value%60)
end
function C.Update()
if not C.Gui then return end
local s=C.Snapshot or {};local d=C.Session.Snapshot()
local hidden=config.Privacy.HideName==true or config.Privacy.HideUser==true
text("AccountName",hidden and "Hidden account" or P.DisplayName or P.Name)
text("AccountUser",hidden and "@Hidden" or "@"..P.Name)
C.Nodes.Avatar.Image=hidden and "rbxassetid://110505314175305" or C.AvatarImage or "rbxassetid://110505314175305"
text("Elapsed",timer(d.Elapsed));text("Render",C.RenderDisabled and "3D rendering paused" or "3D rendering active")
local heading=s.Final and "Match complete" or s.Lobby and "In lobby" or s.Recording and "Recording macro" or s.Playing and "Macro playing" or "In match"
text("Headline",heading);text("Detail",s.Status or "Waiting for game state")
text("StatusBadge",s.Final and "RESULT" or s.Playing and "PLAYING" or s.Recording and "RECORDING" or "IDLE")
text("MapLabel",s.Map and "Map" or "Selected map");text("Map",s.Map or s.SelectedMap)
text("ModeLabel",s.Mode and "Mode" or "Selected mode");text("Mode",s.Mode or s.SelectedMode)
text("Wave",s.Wave and "Wave "..tostring(s.Wave) or "Wave —")
text("Macro",s.Macro or "None");local count=tonumber(s.ActionTotal) or 0;local index=tonumber(s.ActionIndex) or 0
text("Action",count>0 and index.." / "..count or "—")
C.Nodes.ProgressFill.Size=UDim2.fromScale(count>0 and math.max(0,math.min(1,index/count))or 0,1)
text("Wins",number(d.Wins));text("Losses",number(d.Losses));text("WinRate",d.WinRate and string.format("%.1f%%",d.WinRate)or "—")
text("Completed",d.Completed..(d.Completed==1 and " match completed" or " matches completed"))
local names,seen={},{}
if config.AlwaysShowDefaults then for _,name in ipairs(config.DefaultRewards or {})do names[#names+1]=name;seen[name]=true end end
local extra={};for name in pairs(d.Totals)do if not seen[name]then extra[#extra+1]=name end end;table.sort(extra)
for _,name in ipairs(extra)do names[#names+1]=name end
if #names==0 then names=config.DefaultRewards or {}end
for i=1,32 do
C.Nodes["RewardRow"..i].Visible=names[i]~=nil
if names[i]then text("RewardName"..i,(config.RewardLabels or {})[names[i]]or names[i]);text("RewardValue"..i,number(d.Totals[names[i]],true));C.SetRewardIcon(i,names[i])end
end
local shown=math.min(32,#names)
if C.LastRewardShown~=shown then C.LastRewardShown=shown;C.LayoutRewards(shown)end
local latest=d.Latest;local result=latest and (latest.Outcome=="Win" and "Victory" or latest.Outcome=="Loss" and "Defeat" or latest.Outcome=="Draw" and "Draw" or "Awaiting result")
text("Latest",latest and result or "No completed matches yet")
text("RewardNote",not fs and "Session memory only · file APIs unavailable" or #names>32 and "Showing 32 reward types · all totals saved" or d.Pending>0 and "Awaiting explicit result · confirmed rewards only" or "Confirmed match rewards · this session")
end
C.Build=createView(C,config)
local function set(enabled)
if enabled and (not C.Alive or config.Owner.Running==false)then return false end
if not enabled then
if C.RenderDisabled and not pcall(RS.Set3dRenderingEnabled,RS,true)then notify("Could not restore 3D rendering; press Return to game to retry.");C.SyncToggle(true);return false end
C.RenderDisabled=false;C.Enabled=false;C.LastRewardShown=nil;C.Closing=true;C.DisconnectView()
local gui=C.Gui;C.Gui=nil;if gui then gui:Destroy()end;C.Closing=false
C.Remember(false);C.SyncToggle(false);C.Save();return true
end
if C.Enabled and C.Gui and C.Gui.Parent then return true end
if config.BeforeEnable and config.BeforeEnable()==false then return false end
C.LastRewardShown=nil
local ok,reason=pcall(C.Build)
if not ok then
C.Closing=true;if C.Gui then pcall(function()C.Gui:Destroy()end)end;C.Gui=nil;C.Closing=false;C.DisconnectView()
C.Remember(false);C.SyncToggle(false);notify("Dashboard unavailable: "..tostring(reason));return false
end
C.RenderDisabled=pcall(RS.Set3dRenderingEnabled,RS,false);C.Enabled=true;C.Remember(true);C.SyncToggle(true);C.Update();return true
end
function C.Set(value)local ok,result=C.UI(set,value==true);return ok and result==true end
function C.Destroy()
if not C.Alive then return true end
C.Cleaning=true;if not C.Set(false)then C.Cleaning=false;return false end
C.Alive=false
for _,connection in ipairs(C.GlobalConnections)do pcall(function()connection:Disconnect()end)end
for _,hook in ipairs(C.Hooks)do if hook.Target[hook.Name]==hook.Wrapper then hook.Target[hook.Name]=hook.Original end end
for _,cleanup in ipairs(C.Cleanups)do pcall(cleanup)end
if E.__KeroBlackScreen==C then E.__KeroBlackScreen=nil end
return true
end
local function hook(target,name,before,after)
local original=target and target[name];if type(original)~="function"then return end
local wrapper=function(...)
if C.Alive and before then pcall(before,...)end
local result=table.pack(original(...))
if C.Alive and after then pcall(after,...)end
return table.unpack(result,1,result.n)
end
target[name]=wrapper;C.Hooks[#C.Hooks+1]={Target=target,Name=name,Original=original,Wrapper=wrapper}
end
hook(config.Owner,"QueueTeleport",C.Save)
for _,name in ipairs({"EndStep","EndMatchStep"})do hook(config.Owner,name,C.Observe)end
for _,name in ipairs({"Destroy","Cleanup"})do hook(config.Owner,name,C.Save,C.Destroy)end
for _,name in ipairs({"OnMatchEnded","HandleMatchEnded","StateEvent","CheckEnd"})do hook(config.Owner,name,nil,C.Observe)end
if config.InstallHooks then config.InstallHooks(C,hook)end
local restoreEnabled=config.Preference and config.Preference.Get()==true
syncing=true
C.Toggle=config.Tab:Toggle({Title="AFK Dashboard",Desc="Account, match status and confirmed session rewards.",
Value=false,Callback=function(value)if not syncing then C.Set(value)end end})
syncing=false
config.Tab:Button({Title="Reset AFK Session",Callback=function()
C.Observe();C.Session.Reset(C.Snapshot and C.Snapshot.Final and C.RoundKey or nil);C.UI(C.Update)
end})
C.GlobalConnections[#C.GlobalConnections+1]=P.OnTeleport:Connect(function()C.Save()end)
if config.Subscribe then config.Subscribe(C,C.GlobalConnections)end
task.spawn(function()
while C.Alive do
if config.IsRunning and not config.IsRunning()or config.Owner.Running==false then C.Destroy();break end
C.Session.Tick()
local ok,why=pcall(C.Observe)
if not ok then observing=false;failure("Observe",why)end
C.Persist(false)
if C.Gui then C.UI(C.Update)end
task.wait(1)
end
end)
C.Observe()
if restoreEnabled then C.Set(true)end
return C
end
end)()