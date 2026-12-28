local MacLib=(function(...)
local MacLib = {
Options = {},
Folder = "Maclib",
GetService = function(service)
local svc
local ok = pcall(function() svc = game:GetService(service) end)
if not ok or not svc then
pcall(function() svc = game:FindService(service) end)
end
if svc and cloneref then
local ok2, cloned = pcall(cloneref, svc)
if ok2 and cloned then return cloned end
end
return svc
end
}
local UIThread = {
get = getthreadidentity or get_thread_identity or getidentity or (syn and syn.get_thread_identity),
set = setthreadidentity or set_thread_identity or setidentity or (syn and syn.set_thread_identity),
}
function UIThread.callback(callback)
if type(callback) ~= "function" then return callback end
return function(...)
local previous, changed
if type(UIThread.get) == "function" and type(UIThread.set) == "function" then
local ok, identity = pcall(UIThread.get)
if ok and type(identity) == "number" then
previous = identity
if identity ~= 8 then
local set, reason = pcall(UIThread.set, 8)
if not set then error("UI context unavailable: " .. tostring(reason), 0) end
changed = true
end
end
end
local result = table.pack(xpcall(callback, function(reason)
return debug and type(debug.traceback) == "function" and debug.traceback(tostring(reason), 2) or tostring(reason)
end, ...))
if changed then
local restored, reason = pcall(UIThread.set, previous)
if not restored then error("Could not restore UI thread context: " .. tostring(reason), 0) end
end
if not result[1] then error(result[2], 0) end
return table.unpack(result, 2, result.n)
end
end
local nativeTask = task
local task = setmetatable({
spawn = function(callback, ...) return nativeTask.spawn(UIThread.callback(callback), ...) end,
defer = function(callback, ...) return nativeTask.defer(UIThread.callback(callback), ...) end,
delay = function(seconds, callback, ...) return nativeTask.delay(seconds, UIThread.callback(callback), ...) end,
}, {__index = nativeTask})
local TweenService = MacLib.GetService("TweenService")
local RunService = MacLib.GetService("RunService")
local HttpService = MacLib.GetService("HttpService")
local ContentProvider = MacLib.GetService("ContentProvider")
local UserInputService = MacLib.GetService("UserInputService")
local Lighting = MacLib.GetService("Lighting")
local Players = MacLib.GetService("Players")
local Workspace = MacLib.GetService("Workspace")
local isStudio = RunService:IsStudio()
local LocalPlayer = Players.LocalPlayer
local windowState
local acrylicBlur
local hasGlobalSetting
local tabIndex = 0
local unloaded = false
local serviceConnections = {}
local function ConnectService(signal, callback)
local connection = signal:Connect(function(...)
if not unloaded then return callback(...) end
end)
serviceConnections[#serviceConnections + 1] = connection
return connection
end
local function disconnectServices()
for _, connection in ipairs(serviceConnections) do pcall(function() connection:Disconnect() end) end
serviceConnections = {}
end
local searchRegistry = {}
local function _sd(fn)
return function(...)
local args = {...}
task.spawn(function() fn(table.unpack(args)) end)
end
end
local assets = {
interFont = "rbxassetid://12187365364",
userInfoBlurred = "rbxassetid://18824089198",
toggleBackground = "rbxassetid://18772190202",
togglerHead = "rbxassetid://18772309008",
buttonImage = "rbxassetid://10709791437",
searchIcon = "rbxassetid://86737463322606",
colorWheel = "rbxassetid://2849458409",
colorTarget = "rbxassetid://73265255323268",
grid = "rbxassetid://121484455191370",
globe = "rbxassetid://108952102602834",
transform = "rbxassetid://90336395745819",
dropdown = "rbxassetid://18865373378",
sliderbar = "rbxassetid://18772615246",
sliderhead = "rbxassetid://18772834246",
}
local Themes = {
["Dark"] = {
base         = Color3.fromRGB(13,  13,  13),
baseTrans    = 0.04,
acrylicTint  = "Institutional white",
acrylicTrans = 0.98,
stroke       = Color3.fromRGB(255, 255, 255),
searchBg     = Color3.fromRGB(18,  18,  18),
strokeTrans  = 0.80,
gradientStart= 0.72,
},
["Void"] = {
base         = Color3.fromRGB(10,  6,   22),
baseTrans    = 0.05,
acrylicTint  = "Alder",
acrylicTrans = 0.96,
stroke       = Color3.fromRGB(160, 80,  255),
searchBg     = Color3.fromRGB(14,  9,   32),
strokeTrans  = 0.52,
gradientStart= 0.22,
},
["Ocean"] = {
base         = Color3.fromRGB(4,   18,  34),
baseTrans    = 0.07,
acrylicTint  = "Bright blue",
acrylicTrans = 0.94,
stroke       = Color3.fromRGB(0,   215, 235),
searchBg     = Color3.fromRGB(6,   24,  44),
strokeTrans  = 0.54,
gradientStart= 0.24,
},
["Ember"] = {
base         = Color3.fromRGB(26,  5,   3),
baseTrans    = 0.06,
acrylicTint  = "Bright red",
acrylicTrans = 0.93,
stroke       = Color3.fromRGB(255, 60,  20),
searchBg     = Color3.fromRGB(34,  7,   4),
strokeTrans  = 0.48,
gradientStart= 0.20,
},
["Forest"] = {
base         = Color3.fromRGB(4,   20,  8),
baseTrans    = 0.07,
acrylicTint  = "Bright green",
acrylicTrans = 0.93,
stroke       = Color3.fromRGB(30,  240, 100),
searchBg     = Color3.fromRGB(6,   26,  12),
strokeTrans  = 0.54,
gradientStart= 0.24,
},
["Rose"] = {
base         = Color3.fromRGB(28,  4,   18),
baseTrans    = 0.06,
acrylicTint  = "Hot pink",
acrylicTrans = 0.92,
stroke       = Color3.fromRGB(255, 50,  160),
searchBg     = Color3.fromRGB(36,  6,   24),
strokeTrans  = 0.50,
gradientStart= 0.22,
},
["Gold"] = {
base         = Color3.fromRGB(22,  14,  2),
baseTrans    = 0.06,
acrylicTint  = "Bright yellow",
acrylicTrans = 0.94,
stroke       = Color3.fromRGB(255, 200, 20),
searchBg     = Color3.fromRGB(28,  20,  3),
strokeTrans  = 0.50,
gradientStart= 0.22,
},
["Halloween"] = {
base         = Color3.fromRGB(18, 13, 10),
baseTrans    = 0.06,
acrylicTint  = "Bright orange",
acrylicTrans = 0.96,
stroke       = Color3.fromRGB(255, 132, 47),
searchBg     = Color3.fromRGB(33, 24, 17),
strokeTrans  = 0.52,
gradientStart= 0.30,
panel        = Color3.fromRGB(37, 28, 22),
text         = Color3.fromRGB(255, 242, 226),
accent       = Color3.fromRGB(255, 132, 47),
},
["Arctic"] = {
base         = Color3.fromRGB(7,   14,  30),
baseTrans    = 0.04,
acrylicTint  = "Medium blue",
acrylicTrans = 0.95,
stroke       = Color3.fromRGB(150, 210, 255),
searchBg     = Color3.fromRGB(10,  18,  40),
strokeTrans  = 0.60,
gradientStart= 0.34,
},
}
local function resolveTheme(Settings)
if type(Settings.Theme) == "table" then
local t = Settings.Theme
return {
base         = t.base         or Themes["Dark"].base,
baseTrans    = t.baseTrans    or Themes["Dark"].baseTrans,
acrylicTint  = t.acrylicTint  or Themes["Dark"].acrylicTint,
acrylicTrans = t.acrylicTrans or Themes["Dark"].acrylicTrans,
stroke       = t.stroke       or Themes["Dark"].stroke,
searchBg     = t.searchBg     or Themes["Dark"].searchBg,
strokeTrans  = t.strokeTrans  or Themes["Dark"].strokeTrans,
gradientStart= t.gradientStart or Themes["Dark"].gradientStart,
panel        = t.panel,
text         = t.text,
accent       = t.accent,
accentEnd    = t.accentEnd,
gradients    = t.gradients,
wallpaper    = t.wallpaper,
icon         = t.icon,
wallpaperDim = t.wallpaperDim,
wallpaperZoom = t.wallpaperZoom,
wallpaperX   = t.wallpaperX,
wallpaperY   = t.wallpaperY,
sidebar      = t.sidebar,
header       = t.header,
pattern      = t.pattern,
patternStrength = t.patternStrength,
weatherMode  = t.weatherMode,
weatherIcon  = t.weatherIcon,
weatherCount = t.weatherCount,
weatherSize  = t.weatherSize,
}
end
local name = (type(Settings.Theme) == "string") and Settings.Theme or "Dark"
return Themes[name] or Themes["Dark"]
end
do
local accents = {
Dark = {"A1B1C5", "D9E4F0"},
Void = {"B695FF", "7289FA"},
Ocean = {"65DADF", "6F9EFF"},
Ember = {"FF725E", "FFBD74"},
Forest = {"6ADBB1", "C5E985"},
Rose = {"F794CC", "BD92F6"},
Gold = {"FFD27B", "F4955E"},
Arctic = {"97CDFF", "A9ADF7"},
Halloween = {"FF842F", "FFC36A"},
}
for name, pair in pairs(accents) do
Themes[name].accent = Color3.fromHex(pair[1])
Themes[name].accentEnd = Color3.fromHex(pair[2])
end
for name, colors in pairs({
Afterglow = {"1D1524", "2C2033", "FFB0AE", "D9A9FF", "FFF2F8"},
["Tidal Glass"] = {"0B2025", "153239", "75E5CC", "6EADE9", "EDF9F7"},
["Copper Circuit"] = {"1C1916", "2B2420", "EBA16F", "EFCE92", "F9F0E6"},
}) do
local theme = table.clone(Themes.Dark)
theme.base = Color3.fromHex(colors[1])
theme.panel = Color3.fromHex(colors[2])
theme.accent = Color3.fromHex(colors[3])
theme.accentEnd = Color3.fromHex(colors[4])
theme.text = Color3.fromHex(colors[5])
theme.stroke = theme.accent
theme.searchBg = theme.panel
Themes[name] = theme
end
for name, look in pairs({
Afterglow = {sidebar = "281B32", header = "3B2540", pattern = "Diagonal", strength = 0.15},
["Tidal Glass"] = {sidebar = "0D2930", header = "1B4650", pattern = "Stripes", strength = 0.17},
["Copper Circuit"] = {sidebar = "30231B", header = "443021", pattern = "Grid", strength = 0.20},
Halloween = {sidebar = "241711", header = "392216", pattern = "Diagonal", strength = 0.17},
Void = {sidebar = "150D26", header = "1D143B", pattern = "Grid", strength = 0.12},
}) do
local theme = Themes[name]
theme.sidebar = Color3.fromHex(look.sidebar)
theme.header = Color3.fromHex(look.header)
theme.pattern = "None"
theme.patternStrength = look.strength
end
end
MacLib.Themes = Themes
local lucide = {
module = nil,
ready = false,
pending = {},
}
local function directImage(value)
if type(value) == "number" then
return "rbxassetid://" .. tostring(value)
end
if type(value) ~= "string" then
return nil
end
if value:match("^%d+$") then
return "rbxassetid://" .. value
end
if value:match("^rbxasset") or value:match("^https?://") then
return value
end
return nil
end
local function setTabIcon(image, value)
local source = directImage(value)
if source then
image.Image = source
image.Visible = true
return
end
if type(value) ~= "string" or value == "" then
return
end
if lucide.module then
local ok = pcall(lucide.module.SetIcon, lucide.module, image, value)
image.Visible = ok and image.Image ~= ""
elseif not lucide.ready then
table.insert(lucide.pending, { image = image, name = value })
end
end
task.spawn(function()
local ok, source = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/dvorfkar6-lab/uis/d31e0a7f8352c78f8b0e9c992c4272cd9fcaa7c1/Icons.luau")
local module
if ok and type(source) == "string" and type(loadstring) == "function" then
local compiledOk, compiled = pcall(loadstring, source)
if compiledOk and type(compiled) == "function" then
local moduleOk, result = pcall(compiled)
if moduleOk and type(result) == "table" and type(result.SetIcon) == "function" then
module = result
end
end
end
lucide.module = module
lucide.ready = true
for _, request in ipairs(lucide.pending) do
if module and request.image and request.image.Parent then
local applied = pcall(module.SetIcon, module, request.image, request.name)
request.image.Visible = applied and request.image.Image ~= ""
end
end
lucide.pending = {}
end)
local function GetGui()
local GUI_NAME = "__KeroAnimeCrusadersXLocalGui"
local function destroyExisting(parent)
if not parent then return end
local existing = parent:FindFirstChild(GUI_NAME)
if existing then pcall(function() existing:Destroy() end) end
end
local newGui = Instance.new("ScreenGui")
newGui.Name = GUI_NAME
newGui.ScreenInsets = Enum.ScreenInsets.None
newGui.ResetOnSpawn = false
newGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
newGui.DisplayOrder = 2147483640
local function safeGetCoreGui()
local cg
pcall(function() cg = game:GetService("CoreGui") end)
if not cg then pcall(function() cg = game:FindService("CoreGui") end) end
return cg
end
local parentCandidates = {
{ "gethui",         function() return typeof(gethui) == "function" and gethui() or nil end },
{ "get_hidden_gui", function() return typeof(get_hidden_gui) == "function" and get_hidden_gui() or nil end },
{ "CoreGui",        function() return safeGetCoreGui() end },
{ "PlayerGui",      function()
local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if not pg then pcall(function() pg = LocalPlayer:WaitForChild("PlayerGui", 5) end) end
return pg
end },
}
pcall(function()
if syn and typeof(syn.protect_gui) == "function" then
syn.protect_gui(newGui)
elseif typeof(protectgui) == "function" then
protectgui(newGui)
end
end)
local function trySetParent(getParent)
local ok, parent = pcall(getParent)
if not ok or not parent then return false end
destroyExisting(parent)
pcall(function() newGui.Parent = parent end)
if newGui.Parent == nil then return false end
local inGame = false
pcall(function() inGame = newGui:IsDescendantOf(game) end)
if not inGame then
pcall(function() newGui.Parent = nil end)
return false
end
return true
end
local attached = false
for _ = 1, 30 do
for _, candidate in ipairs(parentCandidates) do
if trySetParent(candidate[2]) then
attached = true
break
end
end
if attached then break end
task.wait(0.1)
end
newGui:GetPropertyChangedSignal("Parent"):Connect(UIThread.callback(function()
if newGui.Parent == nil and not unloaded then
for _, candidate in ipairs(parentCandidates) do
if trySetParent(candidate[2]) then break end
end
end
end))
return newGui
end
local function Tween(instance, tweeninfo, propertytable)
local ok, tween = pcall(TweenService.Create, TweenService, instance, tweeninfo, propertytable)
if ok and tween then return tween end
local completed = {}
function completed:Wait()
return Enum.PlaybackState.Completed
end
function completed:Connect(callback)
if type(callback) == "function" then task.defer(callback, Enum.PlaybackState.Completed) end
return { Disconnect = function() end }
end
local fallback = { Completed = completed }
function fallback:Play()
for property, value in pairs(propertytable or {}) do
pcall(function() instance[property] = value end)
end
end
function fallback:Cancel() end
return fallback
end
local ThemeEditor = {
presets = {"Dark", "Afterglow", "Tidal Glass", "Copper Circuit", "Halloween", "Void", "Ocean", "Ember", "Forest", "Rose", "Gold", "Arctic"},
colors = {
{ key = "base", label = "Background" },
{ key = "panel", label = "Panels" },
{ key = "sidebar", label = "Sidebar" },
{ key = "header", label = "Header" },
{ key = "text", label = "Text" },
{ key = "accent", label = "Accent" },
{ key = "accentEnd", label = "Accent Blend" },
},
white = Color3.fromRGB(255, 255, 255),
defaultIcon = "rbxassetid://110505314175305",
patterns = {"None", "Diagonal", "Stripes", "Grid"},
weatherModes = {"Off", "Petals", "Rain", "Snow", "Custom"},
adjustments = {
{key = "wallpaperDim", label = "Wallpaper Dim", default = 0.70, min = 0, max = 1},
{key = "wallpaperZoom", label = "Zoom", default = 1, min = 1, max = 2.5},
{key = "wallpaperX", label = "Pan Left/Right", default = 0, min = -1, max = 1},
{key = "wallpaperY", label = "Pan Up/Down", default = 0, min = -1, max = 1},
{key = "weatherCount", label = "Weather Amount", default = 14, min = 4, max = 24, weather = true},
{key = "weatherSize", label = "Weather Size", default = 16, min = 8, max = 28, weather = true},
{key = "patternStrength", label = "Pattern Strength", default = 0.16, min = 0, max = 0.6},
},
}
function ThemeEditor.cleanName(value)
if type(value) ~= "string" then return nil end
local name = value:match("^%s*(.-)%s*$")
if #name == 0 or #name > 24 or not name:match("^[%w _%-]+$") then return nil end
for _, preset in ipairs(ThemeEditor.presets) do
if preset:lower() == name:lower() then return nil end
end
return name
end
function ThemeEditor.imageAsset(value)
if type(value) ~= "string" or #value > 2048 then return nil end
local url = value:match("^%s*(.-)%s*$")
local id = url:match("^rbxassetid://(%d+)$") or url:match("^(%d+)$")
or url:match("^rbxthumb://type=Asset&id=(%d+)&w=%d+&h=%d+$")
local host, path = url:match("^https://([^/%?#%s]+)(/[^%s]*)$")
if host then
host = host:lower()
if host == "www.roblox.com" or host == "roblox.com" then
id = path:match("^/asset/?%?id=(%d+)") or path:match("^/library/(%d+)")
or path:match("^/catalog/(%d+)")
elseif host == "create.roblox.com" then
id = path:match("^/store/asset/(%d+)")
elseif host == "assetdelivery.roblox.com" then
id = path:match("^/v1/asset/?%?id=(%d+)")
end
end
if id and id:find("[1-9]") then return "rbxassetid://" .. id end
end
function ThemeEditor.readTheme(entry, preset)
if type(entry) ~= "table" or type(entry.colors) ~= "table" then return nil end
local theme = preset and table.clone(preset) or {}
for _, field in ipairs(ThemeEditor.colors) do
local hex = entry.colors[field.key]
if type(hex) == "string" and hex:match("^%x%x%x%x%x%x$") then
theme[field.key] = Color3.fromHex(hex)
end
end
if not (theme.base and theme.panel and theme.text and theme.accent) then return nil end
theme.gradients = entry.gradients ~= false
theme.wallpaper = ThemeEditor.imageAsset(entry.wallpaper)
theme.icon = ThemeEditor.imageAsset(entry.icon)
theme.pattern = entry.pattern
theme.weatherMode = entry.weatherMode
theme.weatherIcon = ThemeEditor.imageAsset(entry.weatherIcon)
for _, field in ipairs(ThemeEditor.adjustments) do
theme[field.key] = entry[field.key]
end
return ThemeEditor.preview(theme)
end
function ThemeEditor.readThemes(raw)
local themes = {}
if type(raw) ~= "table" then return themes end
local names = {}
for name in pairs(raw) do
if ThemeEditor.cleanName(name) == name then names[#names + 1] = name end
end
table.sort(names)
local used = {}
local count = 0
for _, name in ipairs(names) do
if count == 32 then break end
local key = name:lower()
if not used[key] then
local theme = ThemeEditor.readTheme(raw[name])
if theme then
themes[name] = theme
used[key] = true
count += 1
end
end
end
return themes
end
function ThemeEditor.writeTheme(theme)
local colors = {}
for _, field in ipairs(ThemeEditor.colors) do
colors[field.key] = theme[field.key]:ToHex()
end
local data = {
colors = colors,
gradients = theme.gradients,
wallpaper = ThemeEditor.imageAsset(theme.wallpaper),
icon = ThemeEditor.imageAsset(theme.icon),
pattern = theme.pattern,
weatherMode = theme.weatherMode,
weatherIcon = ThemeEditor.imageAsset(theme.weatherIcon),
}
for _, field in ipairs(ThemeEditor.adjustments) do
data[field.key] = theme[field.key]
end
return data
end
function ThemeEditor.writeThemes(themes)
local data = {}
for name, theme in pairs(themes) do
data[name] = ThemeEditor.writeTheme(theme)
end
return data
end
function ThemeEditor.isGlobalFlag(flag)
return type(flag) == "string" and flag:sub(1, 9) == "__maclib_"
end
function ThemeEditor.palette(theme)
local ink = theme.text or Color3.fromRGB(241, 242, 248)
local accent = theme.accent or theme.stroke
local panel = theme.panel or theme.base:Lerp(ink, 0.065)
return {
ink = ink,
accent = accent,
accentEnd = theme.accentEnd or accent:Lerp(ink, 0.28),
panel = panel,
sidebar = theme.sidebar or theme.base:Lerp(panel, 0.45),
header = theme.header or panel:Lerp(accent, 0.13),
field = panel:Lerp(ink, 0.055),
hover = panel:Lerp(accent, 0.21),
line = panel:Lerp(ink, 0.16),
track = panel:Lerp(ink, 0.22),
}
end
function ThemeEditor.makeDraft(theme)
local draft = table.clone(theme)
local palette = ThemeEditor.palette(theme)
draft.panel = palette.panel
draft.sidebar = palette.sidebar
draft.header = palette.header
draft.text = palette.ink
draft.accent = palette.accent
draft.accentEnd = palette.accentEnd
draft.gradients = theme.gradients ~= false
draft.pattern = table.find(ThemeEditor.patterns, theme.pattern) and theme.pattern or "None"
draft.weatherMode = table.find(ThemeEditor.weatherModes, theme.weatherMode) and theme.weatherMode or "Off"
draft.weatherIcon = ThemeEditor.imageAsset(theme.weatherIcon)
for _, field in ipairs(ThemeEditor.adjustments) do
local value = theme[field.key]
draft[field.key] = type(value) == "number" and value == value and math.clamp(value, field.min, field.max) or field.default
end
return draft
end
function ThemeEditor.preview(draft)
local theme = ThemeEditor.makeDraft(draft)
theme.stroke = theme.accent
theme.searchBg = theme.panel
theme.baseTrans = theme.baseTrans or Themes.Dark.baseTrans
theme.acrylicTint = theme.acrylicTint or Themes.Dark.acrylicTint
theme.acrylicTrans = theme.acrylicTrans or Themes.Dark.acrylicTrans
theme.strokeTrans = theme.strokeTrans or Themes.Halloween.strokeTrans
theme.gradientStart = theme.gradientStart or Themes.Halloween.gradientStart
return theme
end
local WallpaperLocal=(function(...)
return function(ThemeEditor)
local M={Sizes={},Resolved={}}
local original=ThemeEditor.imageAsset
local function urlKind(url)
local host,path=url:match("^https://([^/%?#]+)(/[^#]*)$")
if not host then return end
host=host:lower()
if host=="i.pinimg.com" then return "image",host,path end
if host=="pin.it" or host=="pinterest.com" or host=="www.pinterest.com"
or host=="pinterest.co.uk" or host=="www.pinterest.co.uk"
or host=="pinterest.fr" or host=="www.pinterest.fr"
or host=="pinterest.de" or host=="www.pinterest.de" then return "page",host,path end
end
function M.Normalize(value)
local existing=original(value)
if existing then return existing end
if type(value)~="string" or #value>2048 then return end
local url=value:match("^%s*(.-)%s*$")
if url:find("[%c%s<>]") then return end
if urlKind(url) then return url end
end
ThemeEditor.imageAsset=M.Normalize
local function u16(s,i) local a,b=s:byte(i,i+1);return a and b and a*256+b end
local function u32(s,i) local a,b,c,d=s:byte(i,i+3);return a and d and ((a*256+b)*256+c)*256+d end
function M.Dimensions(body)
if type(body)~="string" then return end
if body:sub(1,8)==string.char(137,80,78,71,13,10,26,10) and body:sub(13,16)=="IHDR" then
return u32(body,17),u32(body,21),"png"
end
if body:sub(1,2)~=string.char(255,216) then return end
local i=3
while i<#body do
if body:byte(i)~=255 then return end
repeat i=i+1 until body:byte(i)~=255
local marker=body:byte(i);i=i+1
if not marker or marker==217 or marker==218 then return end
if marker~=0 and marker~=216 and not (marker>=208 and marker<=215) then
local n=u16(body,i);if not n or n<2 or i+n-1>#body then return end
if (marker>=192 and marker<=195) or (marker>=197 and marker<=199)
or (marker>=201 and marker<=203) or (marker>=205 and marker<=207) then
return u16(body,i+5),u16(body,i+3),"jpg"
end
i=i+n
end
end
end
local function checked(body)
assert(type(body)=="string" and #body>0 and #body<=12*1024*1024,"Image must be under 12 MB")
local w,h,ext=M.Dimensions(body)
assert(w and h and w>0 and h>0 and w<=8192 and h<=8192,"Use a PNG or JPG image (up to 8192 pixels per side)")
return w,h,ext
end
local function fetch(url)
local send=request or http_request or (type(http)=="table" and http.request)
or (type(syn)=="table" and syn.request)
local body
if type(send)=="function" then
local result=send({Url=url,Method="GET",Headers={Accept="image/png,image/jpeg,text/html;q=0.8,*/*;q=0.5"}})
if type(result)=="table" then
local status=tonumber(result.StatusCode or result.Status)
assert(status and status>=200 and status<300,"Download failed (HTTP "..tostring(status)..")")
body=result.Body or result.body
else body=result end
else body=game:HttpGet(url) end
assert(type(body)=="string" and #body>0 and #body<=12*1024*1024,"Empty or oversized response")
return body
end
function M.PinImage(html)
local function unescape(s)
return (s:gsub("&amp;","&"):gsub("&#47;","/"):gsub("&#x2[Ff];","/")
:gsub("&quot;",string.char(34)):gsub("\\/","/"))
end
for tag in html:gmatch("<[^>]+>") do
if tag:lower():match("^<meta[%s>]") then
local attrs={}
for key,quote,value in tag:gmatch("([%w:_%-]+)%s*=%s*([\"'])(.-)%2") do attrs[key:lower()]=value end
if (attrs.property=="og:image" or attrs.name=="og:image") and attrs.content then
local url=unescape(attrs.content)
if urlKind(url)=="image" then return url end
end
end
end
end
local function cacheKey(url)
local a,b=0,17
for i=1,#url do local n=url:byte(i);a=(a*131+n)%2147483647;b=(b*137+n)%2147483629 end
return string.format("%d_%d",a,b)
end
function M.Resolve(source)
source=M.Normalize(source)
assert(source,"Enter a Roblox asset or Pinterest image/pin link")
if not urlKind(source) then return source end
local custom=getcustomasset or getsynasset
assert(type(custom)=="function" and type(writefile)=="function","This executor needs writefile and getcustomasset")
if M.ResolveGif then local gif=M.ResolveGif(source);if gif then return gif end end
if M.Resolved[source] then return M.Resolved[source] end
local folder="AetherWallpaperCache"
if type(isfolder)=="function" and type(makefolder)=="function" and not isfolder(folder) then makefolder(folder) end
local stem=folder.."/v2_"..cacheKey(source)
local body
if type(isfile)=="function" and type(readfile)=="function" then
local ok,hit=pcall(function()
if isfile(stem..".txt") and readfile(stem..".txt")==source then
for _,ext in ipairs({"png","jpg"}) do if isfile(stem.."."..ext) then return readfile(stem.."."..ext) end end
end
end)
if ok and hit and pcall(checked,hit) then body=hit end
end
if not body then
local url=source
if urlKind(url)=="page" then
url=M.PinImage(fetch(url))
assert(url,"Pinterest blocked this pin or provided no image. Use Copy image address (i.pinimg.com)")
end
local originalUrl=url:gsub("^(https://i%.pinimg%.com/)[^/]+/","%1originals/")
if originalUrl~=url then
local ok,original=pcall(fetch,originalUrl)
if ok and pcall(checked,original) then body=original end
end
if not body then body=fetch(url) end
end
local w,h,ext=checked(body)
local file=stem.."."..ext
writefile(file,body)
pcall(writefile,stem..".txt",source)
local asset=custom(file)
assert(type(asset)=="string" and asset~="","getcustomasset returned no usable image")
M.Sizes[asset]={X=w,Y=h};M.Resolved[source]=asset
return asset
end
function M.WindowSize(w,h,vx,vy,scale,requestedWidth)
local ratio=w/h
local maxW=math.max(320,math.min(1280,(vx-24)/scale))
local maxH=math.max(240,math.min(900,(vy-40)/scale))
local width=math.min(requestedWidth or 1000,maxW)
local height=width/ratio
local minimum=math.max(600/width,400/height,1)
local maximum=math.min(maxW/width,maxH/height)
local factor=math.min(minimum,maximum)
return width*factor,height*factor
end
function M.Adapt(state,asset)
local size=M.Sizes[asset]
if not size then pcall(function()size=state.wallpaper.ContentImageSize end) end
if size and size.X>0 and size.Y>0 and state.FitWallpaper then state.FitWallpaper(size.X,size.Y) end
if M.StartGif then M.StartGif(state,asset) end
end
return M
end
end)()(ThemeEditor)
local ThemeShare=(function(...)
return function(Editor,HTTP)
local Share={}
local function cleanImage(value)
if value==nil or value=="" then return nil end
assert(type(value)=="string" and #value<=2048,"Invalid theme image")
assert(not value:lower():match("%.gif[%?#]?") ,"Use a static PNG/JPG wallpaper for this test")
local image=Editor.imageAsset(value)
assert(image,"Theme images must be Roblox assets or Pinterest links")
return image
end
function Share.Decode(raw)
assert(type(raw)=="string" and #raw>0 and #raw<=32768,"Paste a theme code under 32 KB")
raw=raw:match("^%s*(.-)%s*$")
if raw:sub(1,3)=="```" then raw=raw:gsub("^```[jJ][sS][oO][nN]%s*",""):gsub("^```%s*",""):gsub("%s*```$","") end
local value=HTTP:JSONDecode(raw)
assert(type(value)=="table" and value.Format=="KeroTheme" and value.Version==1,"Unsupported theme code")
local source=value.Theme
assert(type(source)=="table" and type(source.colors)=="table","Theme colors are missing")
local data={colors={}}
for _,field in ipairs(Editor.colors) do
local hex=source.colors[field.key]
assert(type(hex)=="string" and hex:match("^%x%x%x%x%x%x$"),"Invalid color: "..field.key)
data.colors[field.key]=hex
end
assert(source.gradients==nil or type(source.gradients)=="boolean","Invalid gradient setting")
data.gradients=source.gradients~=false
assert(table.find(Editor.patterns,source.pattern),"Invalid pattern")
assert(table.find(Editor.weatherModes,source.weatherMode),"Invalid weather effect")
data.pattern=source.pattern;data.weatherMode=source.weatherMode
for _,field in ipairs(Editor.adjustments) do
local n=source[field.key]
if n~=nil then
assert(type(n)=="number" and n==n and n>=field.min and n<=field.max,"Invalid setting: "..field.key)
data[field.key]=n
end
end
data.wallpaper=cleanImage(source.wallpaper);data.icon=cleanImage(source.icon);data.weatherIcon=cleanImage(source.weatherIcon)
local theme=assert(Editor.readTheme(data),"Invalid theme")
local name=type(value.Name)=="string" and Editor.cleanName(value.Name) or nil
return theme,name or "Imported Theme"
end
function Share.Encode(theme,name)
local data=Editor.writeTheme(Editor.preview(theme))
data.wallpaper=cleanImage(data.wallpaper);data.icon=cleanImage(data.icon);data.weatherIcon=cleanImage(data.weatherIcon)
return HTTP:JSONEncode({Format="KeroTheme",Version=1,Name=name or "Shared Theme",Theme=data})
end
function Share.AutoSave(state)
if state.autoSaveTheme==false then return end
local new=state.custom["Auto Save"]==nil
state.custom["Auto Save"]=Editor.preview(state.draft)
state.selected="Auto Save"
if new then Editor.refreshOptions(state) end
if state.dropdown then state.dropdown:UpdateSelection("Auto Save",true) end
end
local remember=Editor.remember
Editor.remember=function(state,window,save,debounce)
if state.autoSaveTheme==false then return end
Share.AutoSave(state)
return remember(state,window,save,debounce)
end
function Share.Build(section,state,window,save)
local function notify(message)window:Notify({Title="Theme Sharing",Description=message,Duration=5})end
local input=section:Input({Name="Import Theme",Placeholder="Paste KeroTheme JSON",CharacterLimit=32768})
local pending,serial=nil,0
local function restore()
serial=serial+1
if pending then
local old=pending.Original
pending=nil;state.sharePreview=nil
window:SetTheme(old)
end
end
local initializing=true
state.autoSaveTheme=state.autoSaveTheme~=false
state.autoSaveControl=section:Toggle({Name="Auto Save Theme",Default=state.autoSaveTheme,Callback=function(value)
if initializing or state.autoSaveTheme==(value==true) then return end
restore();state.autoSaveTheme=value==true
if state.autoSaveTheme then Share.AutoSave(state);state.draftEdited=true end
if not save() then notify("Could not save theme settings on this device") end
end})
initializing=false
section:Button({Name="Copy Theme",Callback=function()
if pending then notify("Apply or cancel the preview before copying");return end
if state.pendingWallpaper or state.pendingIcon or state.pendingWeatherIcon then notify("Wait for the images to load");return end
local ok,raw=pcall(Share.Encode,state.draft,state.selected or "Shared Theme")
if not ok then notify(tostring(raw));return end
if type(setclipboard)~="function" then input:UpdateText(raw,true);notify("Clipboard unavailable; theme code is in Import Theme");return end
local copied,why=pcall(setclipboard,raw)
notify(copied and "Theme code copied" or tostring(why))
end})
section:Button({Name="Preview Theme",Callback=function()
local ok,theme,name=pcall(Share.Decode,input:GetInput())
if not ok then notify(tostring(theme));return end
if state.pendingWallpaper or state.pendingIcon or state.pendingWeatherIcon then notify("Wait for the current images to load");return end
serial=serial+1;local token=serial
local old=pending and pending.Original or Editor.preview(state.draft)
pending={Theme=theme,Name=name,Original=old,Ready=false};state.sharePreview=pending
window:SetTheme(theme,function(message)
if serial~=token or not pending then return end
if message then restore();notify("Preview failed: "..tostring(message));return end
pending.Ready=true;notify("Preview ready; Apply Theme to keep it")
end)
end})
section:Button({Name="Apply Theme",Callback=function()
if not pending or not pending.Ready then notify("Preview the theme and wait for it to load first");return end
if state.autoSaveTheme==false then
local count=0;for _ in pairs(state.custom)do count=count+1 end
if count>=32 and not state.custom[pending.Name] then notify("Delete a saved theme to make room");return end
end
local entry=pending;pending=nil;state.sharePreview=nil;serial=serial+1
state.draft=Editor.makeDraft(entry.Theme);state.draftEdited=true
if state.autoSaveTheme~=false then Share.AutoSave(state)
else
local name=entry.Name
state.custom[name]=Editor.preview(state.draft);state.selected=name;Editor.refreshOptions(state)
if state.dropdown then state.dropdown:UpdateSelection(name,true) end
end
window:SetTheme(entry.Theme)
if state.refreshEditor then state.refreshEditor() end
if state.refreshWeather then state.refreshWeather() end
local ok,result=pcall(save)
notify(ok and result~=false and "Theme applied and saved" or "Theme applied; device save failed")
end})
section:Button({Name="Cancel Preview",Callback=function()restore()end})
end
return Share
end
end)()(ThemeEditor,HttpService)
function ThemeEditor.preloadImage(source, isCurrent, callback, parent)
local finished = false
local cleanup
local function finish(asset, message)
if finished then return end
finished = true
if cleanup then cleanup() end
if isCurrent() then callback(asset, message) end
end
local resolved, asset = pcall(WallpaperLocal.Resolve, source)
if not resolved then finish(nil,tostring(asset));return end
if not asset then
finish(nil, "Enter a Roblox asset or Pinterest pin/image link.")
return
end
task.delay(18, function() finish(nil, "Roblox took too long to load this image.") end)
task.spawn(function()
local id = asset:match("^rbxassetid://(%d+)$")
local loadError = "Roblox could not load this asset. Check that it is an approved image or decal you can access."
local function attempt(uri, allowThumbnail)
if finished or not isCurrent() then return end
local candidate = Instance.new("ImageLabel")
candidate.Name = "ThemeImageCheck"
candidate.BackgroundTransparency = 1
candidate.ImageTransparency = 1
candidate.Size = UDim2.fromOffset(1, 1)
candidate.Image = uri
candidate.Parent = parent
local active = true
local loadedConnection
local function discard()
active = false
if loadedConnection then loadedConnection:Disconnect() end
candidate:Destroy()
end
cleanup = discard
local function settle(loaded)
if not active then return end
cleanup = nil
discard()
if not isCurrent() then return end
if loaded then
finish(uri)
elseif allowThumbnail then
local ok, info = pcall(function()
local marketplace = MacLib.GetService("MarketplaceService")
return marketplace:GetProductInfoAsync(tonumber(id), Enum.InfoType.Asset)
end)
if not isCurrent() or finished then return end
local assetType = ok and type(info) == "table" and info.AssetTypeId
if assetType == Enum.AssetType.Decal.Value or assetType == Enum.AssetType.Image.Value then
attempt("rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420", false)
else
finish(nil, assetType and "This asset is not a Roblox decal or image." or loadError)
end
else
finish(nil, loadError)
end
end
loadedConnection = candidate:GetPropertyChangedSignal("IsLoaded"):Connect(UIThread.callback(function()
if candidate.IsLoaded then settle(true) end
end))
task.delay(5, function()
if active then settle(candidate.IsLoaded) end
end)
if candidate.IsLoaded then
settle(true)
return
end
local status
pcall(ContentProvider.PreloadAsync, ContentProvider, {candidate}, function(_, result)
status = result
end)
if not active then return end
if status == Enum.AssetFetchStatus.Success or candidate.IsLoaded then
settle(true)
elseif status == Enum.AssetFetchStatus.Failure then
settle(false)
end
end
attempt(asset, id~=nil)
end)
end
function ThemeEditor.applyWallpaper(state, source, report)
local image = state.wallpaper
if source == state.wallpaperSource and (not report or image.Image ~= "") then
if report then report() end
return
end
state.WallpaperWidth=nil;state.WallpaperHeight=nil
state.wallpaperSource = source
state.wallpaperRequest += 1
local request = state.wallpaperRequest
image.Image = ""
image.Visible = false
if not source then if report then report() end;return end
ThemeEditor.preloadImage(source, function()
return state.wallpaperRequest == request and image.Parent ~= nil
end, function(asset, message)
if asset then
image.Image = asset
image.Visible = true
WallpaperLocal.Adapt(state,asset)
end
ThemeEditor.updateBackdrop(state)
if report then report(not asset and (message or "Could not load the wallpaper.") or nil) end
end, state.base)
end
function ThemeEditor.applyIcon(state, source, report)
if source == state.iconSource and (not report or state.iconAsset) then
if report then report() end
return
end
state.iconSource = source
state.iconRequest += 1
local request = state.iconRequest
local function show(asset)
state.iconAsset = asset
local image = asset or ThemeEditor.defaultIcon
if state.headerIcon then state.headerIcon.Image = image end
if state.minimizedIcon then state.minimizedIcon.Image = image end
if state.watermarkIcon then state.watermarkIcon.Image = image end
end
if not source or not report then show(nil) end
if not source then return end
state.iconAsset = nil
ThemeEditor.preloadImage(source, function()
return state.iconRequest == request and state.wallpaper.Parent ~= nil
end, function(asset, message)
if asset then show(asset) end
if report then report(not asset and (message or "Could not load the icon.") or nil) end
end, state.base)
end
function ThemeEditor.paintGlow(object, color)
local halo = object:FindFirstChild("ControlGlow")
if not color then
if halo then halo.Visible = false end
return
end
if not halo then
halo = Instance.new("Frame")
halo.Name = "ControlGlow"
halo.Size = UDim2.fromScale(1, 1)
halo.BackgroundTransparency = 1
halo.BorderSizePixel = 0
halo.ZIndex = 0
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0.5, 0)
corner.Parent = halo
for index, transparency in ipairs({0.62, 0.82, 0.93}) do
local stroke = Instance.new("UIStroke")
stroke.Thickness = 2 + (index - 1) * 4
stroke.Transparency = transparency
stroke.Parent = halo
end
halo.Parent = object
end
for _, stroke in ipairs(halo:GetChildren()) do
if stroke:IsA("UIStroke") then stroke.Color = color end
end
halo.Visible = true
end
function ThemeEditor.gradient(object, startColor, endColor, enabled)
local gradient = object:FindFirstChild("PaletteBlend")
if enabled then
if not gradient then
gradient = Instance.new("UIGradient")
gradient.Name = "PaletteBlend"
gradient.Parent = object
end
gradient.Color = ColorSequence.new(startColor, endColor)
end
if gradient then gradient.Enabled = enabled end
end
function ThemeEditor.animate(state, object, info, properties)
if state.reduceMotion then
for property, value in pairs(properties) do object[property] = value end
else
Tween(object, info, properties):Play()
end
end
function ThemeEditor.windowTransparency(theme, acrylic)
return acrylic and math.clamp(theme.baseTrans, 0, 0.12) or 0
end
function ThemeEditor.setAcrylic(state, enabled)
state.acrylic = enabled == true
for object, kind in pairs(state.styles) do
if object.Parent and (kind == "sidebar" or kind == "panel" or kind == "field" or kind == "action") then
ThemeEditor.style(state, object, kind)
end
end
end
function ThemeEditor.style(state, object, kind, hovered)
local palette = state.palette
if kind == "toggle" or kind == "slider" then
local enabled = kind == "slider" or object:GetAttribute("MacLibEnabled") == true
local blend = enabled and state.theme.gradients ~= false
local accent = enabled and palette.accent or palette.track
ThemeEditor.gradient(object, palette.accent, palette.accentEnd, blend)
if kind == "toggle" then
local highlight = state.hovered[object] == true
local target = blend and (highlight and Color3.fromRGB(245, 245, 255) or ThemeEditor.white)
or (highlight and accent:Lerp(palette.ink, 0.2) or accent)
local outline = object:FindFirstChild("ToggleOutline")
if outline then
outline.Color = palette.accent
local transparency = highlight and 0.25 or 1
if hovered then
ThemeEditor.animate(state, outline, TweenInfo.new(0.13, Enum.EasingStyle.Quad), {Transparency = transparency})
else
outline.Transparency = transparency
end
end
object.ImageColor3 = target
local head = object:FindFirstChild("TogglerHead")
if head then
head.ImageColor3 = enabled and Color3.fromRGB(27, 26, 32) or palette.ink
end
else
object.BackgroundColor3 = blend and ThemeEditor.white or accent
object.Visible = object.Size.X.Scale > 0
end
ThemeEditor.paintGlow(object, state.controlGlow and enabled and palette.accent)
elseif kind == "text" then
object.TextColor3 = object.Name == "Checkmark" and palette.accent or palette.ink
if object:IsA("TextBox") then object.PlaceholderColor3 = palette.ink:Lerp(palette.panel, 0.33) end
elseif kind == "icon" or kind == "track" then
object.ImageColor3 = kind == "icon" and palette.accent or palette.track
elseif kind == "line" then
if object:IsA("UIStroke") then
object.Color = palette.line
else
object.BackgroundColor3 = palette.line
end
elseif kind == "brandRing" then
local blend = state.theme.gradients ~= false
object.Color = blend and ThemeEditor.white or palette.accent
ThemeEditor.gradient(object, palette.accent, palette.accentEnd, blend)
elseif kind == "windowWash" then
object.BackgroundColor3 = palette.header
object.BackgroundTransparency = state.theme.gradients == false and 1 or 0.76
elseif kind == "sidebar" or kind == "panel" then
object.BackgroundColor3 = palette[kind]
if state.acrylic then
object.BackgroundTransparency = kind == "panel" and 0.08 or 0.10
else
object.BackgroundTransparency = state.theme.wallpaper and 0.10 or 0.04
end
elseif kind == "mark" then
object.BackgroundColor3 = palette.accent
elseif kind == "field" or kind == "action" or kind == "option" then
local isFocused = object:IsA("TextBox") and object:IsFocused()
local isHovered = state.hovered[object] == true or isFocused
local color = isHovered and palette.hover or palette.field
local fieldTransparency = state.acrylic and 0.08 or 0.04
local transparency = kind == "option" and (isHovered and 0.05 or 1) or fieldTransparency
local stroke = object:FindFirstChildWhichIsA("UIStroke")
if object:IsA("TextBox") then
object.TextColor3 = palette.ink
object.PlaceholderColor3 = palette.ink:Lerp(palette.panel, 0.33)
elseif object:IsA("TextButton") and kind == "action" then
object.TextColor3 = palette.ink
end
local transition = state.transitions[object]
if transition then transition:Cancel() end
if hovered and not state.reduceMotion then
transition = Tween(object, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {
BackgroundColor3 = color,
BackgroundTransparency = transparency,
})
state.transitions[object] = transition
transition:Play()
else
state.transitions[object] = nil
object.BackgroundColor3 = color
object.BackgroundTransparency = transparency
end
if stroke then stroke.Color = isHovered and palette.accent or palette.ink:Lerp(palette.panel, 0.65); stroke.Transparency = isHovered and 0.12 or 0.42 end
elseif kind == "navigation" then
object.BackgroundColor3 = palette.sidebar:Lerp(palette.accent, 0.34)
local stroke = object:FindFirstChildWhichIsA("UIStroke")
if stroke then stroke.Color = palette.accent end
end
end
function ThemeEditor.motion(state, button, surface, kind, press)
button.AutoButtonColor = false
if kind then
ThemeEditor.bind(state, surface, kind)
button.MouseEnter:Connect(UIThread.callback(function()
state.hovered[surface] = true
ThemeEditor.style(state, surface, kind, true)
end))
button.MouseLeave:Connect(UIThread.callback(function()
state.hovered[surface] = nil
ThemeEditor.style(state, surface, kind, true)
end))
end
if not press then return end
local scale = Instance.new("UIScale")
scale.Parent = surface
button.Activated:Connect(UIThread.callback(function()
if state.reduceMotion then return end
scale.Scale = 0.97
Tween(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quart), {Scale = 1}):Play()
end))
end
function ThemeEditor.frame(parent, name, radius)
local frame = Instance.new("Frame")
frame.Name = name
frame.BorderSizePixel = 0
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, radius)
corner.Parent = frame
frame.Parent = parent
return frame
end
function ThemeEditor.backdrop(parent, radius)
local clip = Instance.new("Frame")
clip.Name = "ThemeBackdrop"
clip.BackgroundTransparency = 1
clip.BorderSizePixel = 0
clip.ClipsDescendants = true
clip.Position = UDim2.fromOffset(0, 0)
clip.Size = UDim2.fromScale(1, 1)
clip.ZIndex = 0
clip.Parent = parent
local wallpaperMask = Instance.new("Frame")
wallpaperMask.Name = "WallpaperMask"
wallpaperMask.BackgroundTransparency = 1
wallpaperMask.BorderSizePixel = 0
wallpaperMask.Size = UDim2.fromScale(1, 1)
wallpaperMask.ZIndex = 0
wallpaperMask.Visible = false
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, radius)
corner.Parent = wallpaperMask
wallpaperMask.Parent = clip
local image = Instance.new("ImageLabel")
image.Name = "Wallpaper"
image.AnchorPoint = Vector2.new(0.5, 0.5)
image.BackgroundTransparency = 1
image.ScaleType = Enum.ScaleType.Fit
image.Visible = false
image.ZIndex = 0
image.Parent = wallpaperMask
local imageCorner=Instance.new("UICorner")
imageCorner.CornerRadius=UDim.new(0,14)
imageCorner.Parent=image
local pattern = Instance.new("Frame")
pattern.Name = "Pattern"
pattern.Size = UDim2.fromScale(1, 1)
pattern.BackgroundTransparency = 1
pattern.BorderSizePixel = 0
pattern.ZIndex = 0
pattern.Parent = clip
return image, pattern
end
function ThemeEditor.layoutWallpaper(image, theme)
local zoom = theme.wallpaperZoom
local travel = (zoom - 1) / 2
image.Size = UDim2.fromScale(zoom, zoom)
image.Position = UDim2.fromScale(0.5 + travel * theme.wallpaperX, 0.5 + travel * theme.wallpaperY)
image.ImageTransparency = theme.wallpaperDim
image.Parent.Visible = image.Visible
end
function ThemeEditor.drawPattern(container, theme, color)
local name = theme.pattern
local redraw = container:GetAttribute("Pattern") ~= name
if redraw then
container:ClearAllChildren()
container:SetAttribute("Pattern", name)
local function line(x, y, width, height, angle)
local mark = Instance.new("Frame")
mark.AnchorPoint = Vector2.new(0.5, 0.5)
mark.Position = UDim2.fromScale(x, y)
mark.Size = UDim2.new(width, width == 0 and 1 or 0, height, height == 0 and 1 or 0)
mark.Rotation = angle
mark.BorderSizePixel = 0
mark.ZIndex = 0
mark.Parent = container
end
if name ~= "None" then
for index = 0, 18 do
local step = index / 18
if name == "Diagonal" then
line(-0.5 + 2 * step, 0.5, 2.25, 0, -26)
else
line(0.5, step, 1, 0, 0)
if name == "Grid" then line(step, 0.5, 0, 1, 0) end
end
end
end
end
container.Visible = name ~= "None" and theme.patternStrength > 0
if not redraw and container:GetAttribute("PatternColor") == color
and container:GetAttribute("PatternStrength") == theme.patternStrength then return end
container:SetAttribute("PatternColor", color)
container:SetAttribute("PatternStrength", theme.patternStrength)
for _, mark in ipairs(container:GetChildren()) do
mark.BackgroundColor3 = color
mark.BackgroundTransparency = 1 - theme.patternStrength
end
end
function ThemeEditor.createSample(state, parent)
local frame = ThemeEditor.frame(parent, "ThemePreview", 10)
frame.Size = UDim2.new(1, 0, 0, 100)
frame.LayoutOrder = -2
frame.ClipsDescendants = true
local image, pattern = ThemeEditor.backdrop(frame, 5)
local panel = ThemeEditor.frame(frame, "SamplePanel", 8)
panel.Position = UDim2.fromOffset(12, 39)
panel.Size = UDim2.new(1, -24, 0, 49)
panel.ZIndex = 1
local border = Instance.new("UIStroke")
border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
border.Parent = panel
local sampleText = Instance.new("TextLabel")
sampleText.Name = "PreviewTitle"
sampleText.Position = UDim2.fromOffset(13, 9)
sampleText.Size = UDim2.new(1, -26, 0, 24)
sampleText.BackgroundTransparency = 1
sampleText.TextXAlignment = Enum.TextXAlignment.Left
sampleText.Text = "Live Preview"
sampleText.TextSize = 16
sampleText.FontFace = Font.new(assets.interFont, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
sampleText.ZIndex = 1
sampleText.Parent = frame
local toggle = ThemeEditor.frame(panel, "Toggle", 9)
toggle.Position = UDim2.fromOffset(9, 8)
toggle.Size = UDim2.fromOffset(35, 18)
local knob = ThemeEditor.frame(toggle, "Knob", 6)
knob.Position = UDim2.fromOffset(18, 3)
knob.Size = UDim2.fromOffset(12, 12)
knob.BackgroundColor3 = Color3.fromRGB(28, 27, 33)
local button = ThemeEditor.frame(panel, "Button", 6)
button.Position = UDim2.new(1, -9, 0, 8)
button.AnchorPoint = Vector2.new(1, 0)
button.Size = UDim2.fromOffset(58, 18)
local buttonText = Instance.new("TextLabel")
buttonText.Name = "SampleAction"
buttonText.Size = UDim2.fromScale(1, 1)
buttonText.BackgroundTransparency = 1
buttonText.Text = "Button"
buttonText.TextSize = 11
buttonText.FontFace = Font.new(assets.interFont)
buttonText.Parent = button
local track = ThemeEditor.frame(panel, "Track", 2)
track.Position = UDim2.fromOffset(9, 34)
track.Size = UDim2.new(1, -18, 0, 5)
local fill = ThemeEditor.frame(track, "Fill", 2)
fill.Size = UDim2.fromScale(0.62, 1)
state.renderSample = function(theme, palette)
frame.BackgroundColor3 = palette.header
sampleText.TextColor3 = palette.ink
panel.BackgroundColor3 = palette.panel
panel.BackgroundTransparency = state.wallpaper.Visible and 0.24 or 0.04
border.Color = palette.line
button.BackgroundColor3 = palette.hover
buttonText.TextColor3 = palette.ink
track.BackgroundColor3 = palette.track
local blend = theme.gradients ~= false
toggle.BackgroundColor3 = blend and ThemeEditor.white or palette.accent
fill.BackgroundColor3 = toggle.BackgroundColor3
ThemeEditor.gradient(toggle, palette.accent, palette.accentEnd, blend)
ThemeEditor.gradient(fill, palette.accent, palette.accentEnd, blend)
image.Image = state.wallpaper.Image
image.Visible = state.wallpaper.Visible
ThemeEditor.layoutWallpaper(image, theme)
ThemeEditor.drawPattern(pattern, theme, palette.accentEnd)
end
ThemeEditor.updateBackdrop(state)
end
function ThemeEditor.updateWeatherAnimation(state)
local weather = state.weather
local theme = state.backdropTheme
if not weather or not theme or weather.disposed then return end
local mode = theme.weatherMode
local asset = weather.asset
local active = mode ~= "Off" and (mode ~= "Custom" or asset ~= nil)
and state.base.Visible and (not weather.screen or weather.screen.Enabled)
and not state.reduceMotion and not state.resizing
weather.layer.Visible = active
if not active then
if weather.render then
weather.render:Disconnect()
weather.render = nil
end
return
end
local count = math.round(theme.weatherCount)
local size = theme.weatherSize
local accent = state.palette.accent
local secondary = state.palette.accentEnd
local pool = weather.pool
if weather.mode ~= mode or weather.count ~= count or weather.size ~= size
or weather.accent ~= accent or weather.secondary ~= secondary or weather.renderedAsset ~= asset then
weather.mode, weather.count, weather.size = mode, count, size
weather.accent, weather.secondary, weather.renderedAsset = accent, secondary, asset
for index = #pool + 1, count do
local particle = Instance.new("ImageLabel")
particle.Name = "WeatherIcon"
particle.AnchorPoint = Vector2.new(0.5, 0.5)
particle.BorderSizePixel = 0
particle.ScaleType = Enum.ScaleType.Fit
particle.Parent = weather.layer
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0.5, 0)
corner.Parent = particle
pool[index] = {gui = particle, corner = corner, x = 0.06 + math.random() * 0.88, y = math.random(), variance = math.random()}
end
for index, particle in ipairs(pool) do
local gui = particle.gui
gui.Visible = index <= count
if gui.Visible then
local width = size * (0.66 + particle.variance * 0.34)
local height = width
if mode == "Rain" then
width, height = math.max(2, width * 0.16), height * 1.15
elseif mode == "Snow" then
width, height = width * 0.4, height * 0.4
elseif mode == "Petals" then
height = height * 0.55
end
gui.Size = UDim2.fromOffset(width, height)
particle.corner.CornerRadius = UDim.new(mode == "Custom" and 0 or 0.5, 0)
gui.Rotation = mode == "Petals" and particle.variance * 100 - 50 or 0
gui.Position = UDim2.fromScale(particle.x, particle.y)
gui.BackgroundColor3 = accent:Lerp(secondary, particle.variance)
gui.BackgroundTransparency = mode == "Custom" and 1 or 0.34
gui.Image = mode == "Custom" and asset or ""
gui.ImageTransparency = 0.26
end
end
end
if weather.render then return end
local elapsed = 0
weather.render = ConnectService(RunService.RenderStepped, UIThread.callback(function(dt)
elapsed += dt
if elapsed < 1 / 30 then return end
local step = math.min(elapsed, 0.1)
elapsed = 0
local rain = weather.mode == "Rain"
local speed = rain and 0.48 or 0.10
for index = 1, weather.count do
local particle = pool[index]
particle.y += step * speed * (0.65 + particle.variance * 0.7)
if particle.y > 1.07 then
particle.y = -0.07
particle.x = 0.06 + math.random() * 0.88
end
local sway = rain and 0 or math.sin(particle.y * 8 + particle.variance * 6.28) * 0.035
particle.gui.Position = UDim2.fromScale(particle.x + sway, particle.y)
end
end))
end
function ThemeEditor.applyWeatherIcon(state, source, report)
local weather = state.weather
if source == weather.source and (not report or weather.asset) then
if report then report() end
return
end
weather.source = source
weather.asset = nil
weather.request += 1
local request = weather.request
if not source then return end
ThemeEditor.preloadImage(source, function()
return not weather.disposed and weather.request == request and weather.layer.Parent ~= nil
end, function(asset, message)
weather.asset = asset
if report then report(not asset and (message or "Could not load the weather icon.") or nil) end
ThemeEditor.updateWeatherAnimation(state)
end, state.base)
end
function ThemeEditor.updateBackdrop(state, draft)
local theme = draft or state.backdropTheme
if not theme then return end
state.backdropTheme = theme
local palette = state.palette
ThemeEditor.layoutWallpaper(state.wallpaper, theme)
ThemeEditor.drawPattern(state.pattern, theme, palette.accentEnd)
if theme.weatherMode == "Custom" then
ThemeEditor.applyWeatherIcon(state, state.pendingWeatherIcon or theme.weatherIcon)
else
ThemeEditor.applyWeatherIcon(state, nil)
end
ThemeEditor.updateWeatherAnimation(state)
if state.renderSample then state.renderSample(theme, palette) end
end
function ThemeEditor.addDiscordFooter(state, parent)
local button = Instance.new("TextButton")
button.Name = "DiscordFooter"
button.Text = ""
button.BorderSizePixel = 0
button.AnchorPoint = Vector2.new(0, 1)
button.Position = UDim2.fromScale(0, 1)
button.Size = UDim2.new(1, 0, 0, 44)
button.Parent = parent
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = button
local outline = Instance.new("UIStroke")
outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
outline.Transparency = 0.3
outline.Parent = button
ThemeEditor.motion(state, button, button, "action", true)
local icon = Instance.new("Frame")
icon.Name = "DiscordIcon"
icon.AnchorPoint = Vector2.new(0, 0.5)
icon.Position = UDim2.new(0, 12, 0.5, 0)
icon.Size = UDim2.fromOffset(24, 18)
icon.BackgroundTransparency = 1
icon.Parent = button
local glyph = {
".......##......##.......",
"....################....",
"...##################...",
"..####################..",
"..####################..",
".######################.",
".######################.",
".######################.",
"######....####....######",
"######....####....######",
"######....####....######",
"######....####....######",
"########################",
"########################",
"########################",
".######..######..######.",
"...####..........####...",
".....#............#.....",
}
for row, pixels in ipairs(glyph) do
for x, strip in pixels:gmatch("()(#+)") do
local fill = Instance.new("Frame")
fill.Position = UDim2.fromOffset(x - 1, row - 1)
fill.Size = UDim2.fromOffset(#strip, 1)
fill.BorderSizePixel = 0
fill.BackgroundColor3 = ThemeEditor.white
fill.Parent = icon
end
end
local label = Instance.new("TextLabel")
label.Name = "DiscordLabel"
label.Text = "Discord Invite"
label.FontFace = Font.new(assets.interFont, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
label.TextSize = 13
label.TextColor3 = ThemeEditor.white
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextTruncate = Enum.TextTruncate.AtEnd
label.BackgroundTransparency = 1
label.Position = UDim2.fromOffset(45, 0)
label.Size = UDim2.new(1, -77, 1, 0)
label.Parent = button
for _, offset in ipairs({0, 4}) do
local square = ThemeEditor.frame(button, "CopyOutline", 2)
square.BackgroundTransparency = 1
square.Position = UDim2.new(1, -24 + offset, 0.5, -7 + offset)
square.Size = UDim2.fromOffset(9, 9)
local edge = Instance.new("UIStroke")
edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
edge.Transparency = offset == 0 and 0.45 or 0.16
edge.Parent = square
ThemeEditor.bind(state, edge, "brandRing")
end
local status = false
button.Activated:Connect(UIThread.callback(function()
if status then return end
status = true
local clipboard = type(setclipboard) == "function" and setclipboard or toclipboard
local ok, result = pcall(clipboard, "https://discord.gg/6wEFzDAeYn")
label.Text = ok and result ~= false and "Invite copied" or "Copy unavailable"
task.delay(1.5, function()
if not button.Parent then return end
label.Text = "Discord Invite"
status = false
end)
end))
end
function ThemeEditor.resizeDimensions(viewport, origin, scale, startSize, delta)
local maxWidth = math.max(1, math.min(1280, math.floor((viewport.X - origin.X - 8) / scale)))
local maxHeight = math.max(1, math.min(900, math.floor((viewport.Y - origin.Y - 8) / scale)))
return Vector2.new(
math.clamp(math.round(startSize.X + delta.X / scale), math.min(600, maxWidth), maxWidth),
math.clamp(math.round(startSize.Y + delta.Y / scale), math.min(400, maxHeight), maxHeight)
)
end
function ThemeEditor.addResizeGrip(state, base, getViewport, applySize, save)
local grip = Instance.new("TextButton")
grip.Name = "ResizeGrip"
grip.Text = ""
grip.Active = true
grip.AnchorPoint = Vector2.new(1, 1)
grip.Position = UDim2.new(1, -5, 1, -5)
grip.Size = UDim2.fromOffset(30, 30)
grip.BackgroundTransparency = 1
grip.BorderSizePixel = 0
grip.ZIndex = 8
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 7)
corner.Parent = grip
for row = 0, 2 do
for column = 0, row do
local dot = ThemeEditor.frame(grip, "GripDot", 2)
dot.Size = UDim2.fromOffset(3, 3)
dot.Position = UDim2.fromOffset(20 - column * 5, 10 + row * 5)
dot.ZIndex = grip.ZIndex + 1
ThemeEditor.bind(state, dot, "mark")
end
end
grip.Parent = base
state.resizeGrip = grip
ThemeEditor.motion(state, grip, grip, "option", false)
local drag
local function update()
if not drag or not drag.pointer or not base.Visible then return end
local delta = drag.pointer - drag.start
if not drag.target and delta.Magnitude < 3 then return end
local size = ThemeEditor.resizeDimensions(getViewport(), drag.origin, drag.scale, drag.size, delta)
if size == (drag.target or drag.size) then return end
drag.target = size
applySize(size, drag.origin, drag.scale)
end
local function finish()
if not drag then return end
local previous = drag
drag = nil
state.resizing = nil
ThemeEditor.updateWeatherAnimation(state)
if previous.render then previous.render:Disconnect() end
if previous.target then save() end
end
grip.InputBegan:Connect(UIThread.callback(function(input)
local kind = input.UserInputType
if drag or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
local scale = base.BaseUIScale.Scale
if scale <= 0 or base.AbsoluteSize.X <= 0 then return end
drag = {
input = input,
touch = kind == Enum.UserInputType.Touch,
start = input.Position,
origin = base.AbsolutePosition - base.Parent.AbsolutePosition,
size = base.AbsoluteSize / scale,
scale = scale,
}
state.resizing = true
ThemeEditor.updateWeatherAnimation(state)
end))
local moved = ConnectService(UserInputService.InputChanged, UIThread.callback(function(input)
if not drag then return end
if drag.touch and input ~= drag.input then return end
if not drag.touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
drag.pointer = input.Position
if not drag.render then drag.render = ConnectService(RunService.RenderStepped, UIThread.callback(update)) end
end))
local ended = ConnectService(UserInputService.InputEnded, UIThread.callback(function(input)
if not drag then return end
if drag.touch and input ~= drag.input then return end
if not drag.touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
if input.UserInputState ~= Enum.UserInputState.Cancel then
if drag.touch then drag.pointer = input.Position end
update()
end
finish()
end))
base:GetPropertyChangedSignal("Visible"):Connect(UIThread.callback(function()
if not base.Visible then finish() end
end))
base.Destroying:Connect(UIThread.callback(function()
if drag and drag.render then drag.render:Disconnect() end
moved:Disconnect()
ended:Disconnect()
end))
end
function ThemeEditor.dragOverlay(root, widget, save, activate)
widget.Active = true
local function place(x, y)
local area = root.AbsoluteSize
local size = widget.AbsoluteSize
if area.X <= 0 or area.Y <= 0 or size.X <= 0 or size.Y <= 0 then return end
local margin = 8
local minX = math.min(margin, math.max(0, area.X - size.X))
local minY = math.min(margin, math.max(0, area.Y - size.Y))
local left = math.clamp(x, minX, math.max(minX, area.X - size.X - margin))
local top = math.clamp(y, minY, math.max(minY, area.Y - size.Y - margin))
if widget.Position.X.Offset ~= left or widget.Position.Y.Offset ~= top then
widget.Position = UDim2.fromOffset(left, top)
end
end
local function clamp()
if not widget.Parent then return end
place(widget.Position.X.Offset, widget.Position.Y.Offset)
end
local drag, touchPress
local suppressClick = false
widget.InputBegan:Connect(UIThread.callback(function(input)
local kind = input.UserInputType
if drag or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
drag = {
input = input,
touch = kind == Enum.UserInputType.Touch,
start = input.Position,
position = widget.Position,
}
touchPress = drag.touch and input or nil
suppressClick = false
end))
local moved = ConnectService(UserInputService.InputChanged, UIThread.callback(function(input)
if not drag or not widget.Visible then return end
if drag.touch and input ~= drag.input then return end
if not drag.touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
local delta = input.Position - drag.start
if not suppressClick and delta.Magnitude < 5 then return end
suppressClick = true
place(drag.position.X.Offset + delta.X, drag.position.Y.Offset + delta.Y)
end))
local ended = ConnectService(UserInputService.InputEnded, UIThread.callback(function(input)
if not drag then return end
if drag.touch and input ~= drag.input then return end
if not drag.touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
local start = drag.position
drag = nil
local position = widget.Position
if suppressClick and position ~= start then
save(position.X.Offset, position.Y.Offset)
end
end))
if activate then
widget.Activated:Connect(UIThread.callback(function(input)
local kind = input.UserInputType
if kind == Enum.UserInputType.Touch and input ~= touchPress then return end
local pointer = kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch
if not pointer or not suppressClick then activate() end
end))
end
local changed = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(UIThread.callback(clamp))
widget:GetPropertyChangedSignal("AbsoluteSize"):Connect(UIThread.callback(clamp))
widget.Destroying:Connect(UIThread.callback(function()
moved:Disconnect()
ended:Disconnect()
changed:Disconnect()
end))
task.defer(clamp)
return clamp
end
function ThemeEditor.bouncePage(state, page, reopening)
local current = state.pageMotion
if current then
current.tween:Cancel()
current.page.Position = UDim2.fromOffset(0, 0)
state.pageMotion = nil
end
if not page or state.reduceMotion then return end
page.Position = UDim2.fromOffset(0, reopening and 7 or 16)
local easing = reopening and Enum.EasingStyle.Quad or Enum.EasingStyle.Back
local duration = reopening and 0.14 or 0.24
local tween = Tween(page, TweenInfo.new(duration, easing, Enum.EasingDirection.Out), {
Position = UDim2.fromOffset(0, 0),
})
state.pageMotion = {page = page, tween = tween}
tween:Play()
end
function ThemeEditor.windowControls(state, disabled)
local frame = Instance.new("Frame")
frame.Name = "WindowControls"
frame.AnchorPoint = Vector2.new(1, 0.5)
frame.Position = UDim2.new(1, -14, 0.5, 0)
frame.Size = UDim2.fromOffset(0, 30)
frame.AutomaticSize = Enum.AutomaticSize.X
frame.BackgroundTransparency = 1
frame.BorderSizePixel = 0
frame.ZIndex = 3
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.FillDirection = Enum.FillDirection.Horizontal
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = frame
local buttons = {}
for index, entry in ipairs({{"Minimize", "−"}, {"Exit", "×"}}) do
local name, label = entry[1], entry[2]
local button = Instance.new("TextButton")
button.Name = name
button.Text = label
button.TextSize = 20
button.TextColor3 = ThemeEditor.white
button.FontFace = Font.new(assets.interFont, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
button.Size = UDim2.fromOffset(30, 30)
button.LayoutOrder = index
button.ZIndex = 3
button.BorderSizePixel = 0
button.Visible = not disabled or table.find(disabled, name) == nil
button.Parent = frame
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 7)
corner.Parent = button
ThemeEditor.motion(state, button, button, "action", true)
buttons[name] = button
end
return frame, buttons.Minimize, buttons.Exit
end
function ThemeEditor.swatches(parent, palette)
local strip = ThemeEditor.frame(parent, "PalettePreview", 4)
strip.Size = UDim2.fromOffset(42, 16)
strip.BackgroundColor3 = palette.sidebar
for index, color in ipairs({palette.header, palette.accent, palette.accentEnd}) do
local chip = ThemeEditor.frame(strip, "Swatch", 3)
chip.Position = UDim2.fromOffset(2 + (index - 1) * 13, 2)
chip.Size = UDim2.fromOffset(12, 12)
chip.BackgroundColor3 = color
end
local border = Instance.new("UIStroke")
border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
border.Color = palette.line
border.Parent = strip
return strip
end
function ThemeEditor.setControlGlow(state, enabled)
state.controlGlow = enabled == true
for object, kind in pairs(state.styles) do
if object.Parent and (kind == "toggle" or kind == "slider") then
ThemeEditor.style(state, object, kind)
end
end
end
function ThemeEditor.bind(state, object, kind)
local previous = object:GetAttribute("LixHubThemeRole")
object:SetAttribute("LixHubThemeRole", kind)
state.styles[object] = kind
ThemeEditor.style(state, object, kind)
if previous ~= kind and kind == "field" and object:IsA("TextBox") then
local function refresh()
ThemeEditor.style(state, object, kind, true)
end
object.Focused:Connect(UIThread.callback(refresh))
object.FocusLost:Connect(UIThread.callback(refresh))
end
end
function ThemeEditor.trackText(state, object)
if state.styles[object] then return end
local kind = object:GetAttribute("LixHubThemeRole")
if kind then
ThemeEditor.bind(state, object, kind)
elseif (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox"))
and object.TextColor3 == ThemeEditor.white then
ThemeEditor.bind(state, object, "text")
end
end
function ThemeEditor.apply(state, theme, report)
state.theme = theme
state.palette = ThemeEditor.palette(theme)
for object, kind in pairs(state.styles) do
if object.Parent then ThemeEditor.style(state, object, kind) end
end
state.backdropTheme = ThemeEditor.makeDraft(theme)
ThemeEditor.applyWallpaper(state, theme.wallpaper, report)
ThemeEditor.applyIcon(state, theme.icon)
ThemeEditor.updateBackdrop(state)
end
function ThemeEditor.create(base, theme, root)
local wallpaper, pattern = ThemeEditor.backdrop(base, 9)
root = root or base
local weatherLayer = Instance.new("Frame")
weatherLayer.Name = "WeatherLayer"
weatherLayer.BackgroundTransparency = 1
weatherLayer.BorderSizePixel = 0
weatherLayer.Position = UDim2.fromOffset(9, 0)
weatherLayer.Size = UDim2.new(1, -18, 1, 0)
weatherLayer.ClipsDescendants = true
weatherLayer.Visible = false
weatherLayer.ZIndex = 0
weatherLayer.Parent = pattern.Parent
local state = {
base = base,
theme = theme,
wallpaper = wallpaper,
pattern = pattern,
weather = {
layer = weatherLayer,
screen = root:IsA("ScreenGui") and root or nil,
request = 0,
pool = {},
},
palette = ThemeEditor.palette(theme),
wallpaperRequest = 0,
iconRequest = 0,
custom = {},
overlayPositions = {},
styles = {},
hovered = setmetatable({}, {__mode = "k"}),
transitions = setmetatable({}, {__mode = "kv"}),
}
root.DescendantAdded:Connect(UIThread.callback(function(object)
ThemeEditor.trackText(state, object)
end))
root.DescendantRemoving:Connect(UIThread.callback(function(object)
state.styles[object] = nil
state.hovered[object] = nil
local transition = state.transitions[object]
if transition then transition:Cancel() end
state.transitions[object] = nil
end))
local function updateWeather()
ThemeEditor.updateWeatherAnimation(state)
end
base:GetPropertyChangedSignal("Visible"):Connect(UIThread.callback(updateWeather))
if state.weather.screen then
state.weather.screen:GetPropertyChangedSignal("Enabled"):Connect(UIThread.callback(updateWeather))
end
base.Destroying:Connect(UIThread.callback(function()
state.weather.disposed = true
if state.weather.render then
state.weather.render:Disconnect()
state.weather.render = nil
end
end))
ThemeEditor.updateBackdrop(state, ThemeEditor.makeDraft(theme))
ThemeEditor.applyWallpaper(state, theme.wallpaper)
ThemeEditor.applyIcon(state, theme.icon)
return state
end
function ThemeEditor.refreshOptions(state)
local dropdown = state.dropdown
if not dropdown then return end
local names = {}
for name in pairs(state.custom) do names[#names + 1] = name end
table.sort(names)
local options = table.clone(ThemeEditor.presets)
for _, name in ipairs(names) do options[#options + 1] = name end
dropdown:ClearOptions()
dropdown:InsertOptions(options)
end
function ThemeEditor.remember(state, window, save, debounce)
state.draftEdited = true
if state.draftSave then
task.cancel(state.draftSave)
state.draftSave = nil
end
local function persist()
state.draftSave = nil
if not save() and not state.themeSaveWarning then
state.themeSaveWarning = true
window:Notify({Title = "Themes", Description = "Could not save this appearance to the device.", Duration = 4})
end
end
if debounce then
state.draftSave = task.delay(0.3, persist)
else
persist()
end
end
function ThemeEditor.build(section, state, window, save)
local function notify(message)
window:Notify({Title = "Themes", Description = message, Duration = 4})
end
local function remember(debounce)
ThemeEditor.remember(state, window, save, debounce)
end
local name = section:Input({Name = "Theme Name", Placeholder = "Name", CharacterLimit = 24})
local pickers = {}
local function preview()
local theme = ThemeEditor.preview(state.draft)
theme.wallpaper = state.pendingWallpaper or theme.wallpaper
theme.icon = state.pendingIcon or theme.icon
window:SetTheme(theme)
end
for _, field in ipairs(ThemeEditor.colors) do
local key = field.key
pickers[key] = section:Colorpicker({
Name = field.label,
Default = state.draft[key],
Callback = function(color)
state.draft[key] = color
preview()
remember(true)
end,
})
end
local gradients = section:Toggle({
Name = "Color Blends",
Default = state.draft.gradients,
Callback = function(enabled)
if state.draft.gradients == enabled then return end
state.draft.gradients = enabled
preview()
remember(false)
end,
})
local wallpaper = section:Input({Name = "Wallpaper", Placeholder = "Pinterest pin/image link or Roblox asset", CharacterLimit = 2048})
local adjustments = {}
local function slider(field)
local key = field.key
adjustments[key] = section:Slider({
Name = field.label,
Default = state.draft[key],
Minimum = field.min,
Maximum = field.max,
Precision = 2,
Callback = function(value)
state.draft[key] = value
ThemeEditor.updateBackdrop(state, state.draft)
remember(true)
end,
})
end
for _, field in ipairs(ThemeEditor.adjustments) do
if not field.weather and field.key ~= "patternStrength" then slider(field) end
end
section:Button({Name = "Reset Framing", Callback = function()
state.draft.wallpaperZoom = 1
state.draft.wallpaperX = 0
state.draft.wallpaperY = 0
adjustments.wallpaperZoom:UpdateValue(1)
adjustments.wallpaperX:UpdateValue(0)
adjustments.wallpaperY:UpdateValue(0)
ThemeEditor.updateBackdrop(state, state.draft)
remember(false)
end})
section:Button({Name = "Apply Wallpaper", Callback = function()
local source = ThemeEditor.imageAsset(wallpaper:GetInput())
if not source then
notify("Enter a Roblox asset or Pinterest pin/image link.")
return
end
state.pendingWallpaper = source
local theme = ThemeEditor.preview(state.draft)
theme.wallpaper = source
theme.icon = state.pendingIcon or theme.icon
window:SetTheme(theme, function(message)
if state.pendingWallpaper ~= source then return end
state.pendingWallpaper = nil
if message then
preview()
notify(message)
else
state.draft.wallpaper = source
remember(false)
end
end)
end})
section:Button({Name = "Clear Wallpaper", Callback = function()
wallpaper:UpdateText("")
state.pendingWallpaper = nil
state.draft.wallpaper = nil
preview()
remember(false)
end})
local pattern = section:Dropdown({
Name = "Pattern",
Options = table.clone(ThemeEditor.patterns),
Default = table.find(ThemeEditor.patterns, state.draft.pattern),
Required = true,
Callback = function(value)
if not value or state.draft.pattern == value then return end
state.draft.pattern = value
ThemeEditor.updateBackdrop(state, state.draft)
remember(false)
end,
})
slider(ThemeEditor.adjustments[#ThemeEditor.adjustments])
local icon = section:Input({Name = "Hub Icon", Placeholder = "Roblox image or decal ID", CharacterLimit = 2048})
section:Button({Name = "Apply Hub Icon", Callback = function()
local source = ThemeEditor.imageAsset(icon:GetInput())
if not source then
notify("Enter a Roblox asset or Pinterest pin/image link.")
return
end
state.pendingIcon = source
ThemeEditor.applyIcon(state, source, function(message)
if state.pendingIcon ~= source then return end
state.pendingIcon = nil
if message then
preview()
notify(message)
else
state.draft.icon = source
remember(false)
end
end)
end})
section:Button({Name = "Reset Hub Icon", Callback = function()
state.pendingIcon = nil
state.draft.icon = nil
icon:UpdateText("")
ThemeEditor.applyIcon(state, nil)
remember(false)
end})
section:Button({Name = "Save Theme", Callback = function()
if state.pendingWallpaper or state.pendingIcon or state.pendingWeatherIcon then
notify("Wait for the theme images to load.")
return
end
local selected = ThemeEditor.cleanName(name:GetInput())
if not selected then
notify("Use a new name with letters, numbers, spaces, hyphens or underscores.")
return
end
local count = 0
for existing in pairs(state.custom) do
if existing:lower() == selected:lower() then selected = existing end
count += 1
end
if count >= 32 and not state.custom[selected] then
notify("Delete a theme to make room for another.")
return
end
state.custom[selected] = ThemeEditor.preview(state.draft)
state.updatingDropdown = true
ThemeEditor.refreshOptions(state)
state.dropdown:UpdateSelection(selected)
state.updatingDropdown = false
if not save() then notify("Could not save your theme to this device.") end
end})
section:Button({Name = "Delete Theme", Callback = function()
if not state.custom[state.selected] then
notify("Choose a saved theme first.")
return
end
state.custom[state.selected] = nil
state.updatingDropdown = true
ThemeEditor.refreshOptions(state)
state.dropdown:UpdateSelection("Dark")
state.updatingDropdown = false
if not save() then notify("Could not update saved themes on this device.") end
end})
state.refreshEditor = function()
name:UpdateText(state.custom[state.selected] and state.selected or "")
wallpaper:UpdateText(state.draft.wallpaper or "")
icon:UpdateText(state.draft.icon or "")
for key, adjustment in pairs(adjustments) do
adjustment:UpdateValue(state.draft[key])
end
pattern:UpdateSelection(state.draft.pattern)
if gradients:GetState() ~= state.draft.gradients then gradients:UpdateState(state.draft.gradients) end
for key, picker in pairs(pickers) do
picker:SetColor(state.draft[key], true)
end
end
state.refreshEditor()
end
function ThemeEditor.buildWeather(section, state, window, save)
local function notify(message)
window:Notify({Title = "Weather", Description = message, Duration = 4})
end
local function apply(debounce)
ThemeEditor.updateBackdrop(state, state.draft)
ThemeEditor.remember(state, window, save, debounce)
end
local custom = {}
local function showCustom(mode)
for _, control in ipairs(custom) do control:SetVisibility(mode == "Custom") end
end
local mode = section:Dropdown({
Name = "Effect",
Options = table.clone(ThemeEditor.weatherModes),
Default = table.find(ThemeEditor.weatherModes, state.draft.weatherMode),
Required = true,
Callback = function(value)
showCustom(value)
if not value or state.draft.weatherMode == value then return end
state.pendingWeatherIcon = nil
state.draft.weatherMode = value
apply(false)
end,
})
local sliders = {}
for _, field in ipairs(ThemeEditor.adjustments) do
if field.weather then
local key = field.key
sliders[key] = section:Slider({
Name = field.label,
Minimum = field.min,
Maximum = field.max,
Default = state.draft[key],
DisplayMethod = "Round",
Precision = 0,
Callback = function(value)
state.draft[key] = math.round(value)
apply(true)
end,
})
end
end
local icon = section:Input({Name = "Weather Icon", Placeholder = "Roblox image or decal ID", CharacterLimit = 2048})
custom[1] = icon
custom[2] = section:Button({Name = "Apply Weather Icon", Callback = function()
local source = ThemeEditor.imageAsset(icon:GetInput())
if not source then
notify("Enter a Roblox asset or Pinterest pin/image link.")
return
end
state.pendingWeatherIcon = source
ThemeEditor.applyWeatherIcon(state, source, function(message)
if state.pendingWeatherIcon ~= source then return end
state.pendingWeatherIcon = nil
if message then
ThemeEditor.updateBackdrop(state, state.draft)
notify(message)
else
state.draft.weatherIcon = source
apply(false)
end
end)
ThemeEditor.updateWeatherAnimation(state)
end})
custom[3] = section:Button({Name = "Clear Weather Icon", Callback = function()
state.pendingWeatherIcon = nil
state.draft.weatherIcon = nil
icon:UpdateText("")
apply(false)
end})
state.refreshWeather = function()
mode:UpdateSelection(state.draft.weatherMode)
icon:UpdateText(state.draft.weatherIcon or "")
for key, slider in pairs(sliders) do
slider:UpdateValue(state.draft[key])
end
end
state.refreshWeather()
end
function MacLib:Window(Settings)
local WindowFunctions = {Settings = Settings}
local disableAutoExecute = Settings.DisableAutoExecute == true or Settings.disableAutoExecute == true
if Settings.AcrylicBlur ~= nil then
acrylicBlur = Settings.AcrylicBlur
else
acrylicBlur = true
end
local _autoExecEnabled  = false
local _autoExecQueued   = false
if disableAutoExecute then
getgenv().__KEROANIMECRUSADERSXLOCAL_AUTOEXEC_ENABLED = false
end
local _AUTO_EXEC_LOADER = [[
getgenv().__KEROANIMECRUSADERSXLOCAL_AUTOEXEC_QUEUED = nil
if getgenv().__KEROANIMECRUSADERSXLOCAL_AUTOEXEC_ENABLED ~= false then
	task.wait(2)
	loadstring(game:HttpGet("https://raw.githubusercontent.com/Lixtron/Hub/refs/heads/main/loader"))()
end]]
local function _autoExecQueueFunction()
if type(queue_on_teleport) == "function" then return queue_on_teleport end
if type(getgenv) == "function" then
local g = getgenv()
if type(g.queue_on_teleport) == "function" then return g.queue_on_teleport end
end
return nil
end
local function _autoExecApply(enabled)
_autoExecEnabled = enabled
getgenv().__KEROANIMECRUSADERSXLOCAL_AUTOEXEC_ENABLED = _autoExecEnabled
if not _autoExecEnabled then return end
if _autoExecQueued or (getgenv().__KEROANIMECRUSADERSXLOCAL_AUTOEXEC_QUEUED == true) then return end
local queueFn = _autoExecQueueFunction()
if not queueFn then
WindowFunctions:Notify({
Title = "Auto Execute",
Description = "Your executor does not expose queue_on_teleport.",
})
return
end
local ok, err = pcall(queueFn, _AUTO_EXEC_LOADER)
if ok then
_autoExecQueued = true
getgenv().__KEROANIMECRUSADERSXLOCAL_AUTOEXEC_QUEUED = true
else
WindowFunctions:Notify({
Title = "Auto Execute",
Description = "Failed to queue loader: " .. tostring(err),
})
end
end
local _autoRejoinEnabled  = false
local _autoRejoinConn     = nil
local function _findRejoinServer()
local hs = MacLib.GetService("HttpService")
local tp = MacLib.GetService("TeleportService")
local cursor = ""
for _ = 1, 5 do
local url = "https://games.roblox.com/v1/games/"
.. tostring(game.PlaceId)
.. "/servers/Public?sortOrder=Asc&limit=100"
if cursor ~= "" then
url = url .. "&cursor=" .. hs:UrlEncode(cursor)
end
local ok, resp = pcall(function()
return game:HttpGet(url)
end)
local body = ok and resp
if type(body) == "string" then
local dok, data = pcall(hs.JSONDecode, hs, body)
if dok and type(data) == "table" and type(data.data) == "table" then
for _, srv in ipairs(data.data) do
if type(srv) == "table"
and type(srv.id) == "string"
and srv.id ~= game.JobId
and tonumber(srv.playing)
and tonumber(srv.maxPlayers)
and tonumber(srv.playing) < tonumber(srv.maxPlayers)
then
return srv.id
end
end
cursor = type(data.nextPageCursor) == "string" and data.nextPageCursor or ""
if cursor == "" then break end
end
end
task.wait(0.5)
end
end
local _rejoinInProgress = false
local function _doRejoin()
if _rejoinInProgress then return end
_rejoinInProgress = true
task.wait(0.4)
local tp = MacLib.GetService("TeleportService")
local lp = MacLib.GetService("Players").LocalPlayer
local serverId = _findRejoinServer()
if serverId then
local ok = pcall(tp.TeleportToPlaceInstance, tp, game.PlaceId, serverId, lp)
if ok then return end
end
local ok2 = pcall(tp.Teleport, tp, game.PlaceId, lp)
if not ok2 then
_rejoinInProgress = false
end
end
local function _autoRejoinApply(enabled)
_autoRejoinEnabled = enabled
if _autoRejoinConn then
_autoRejoinConn:Disconnect()
_autoRejoinConn = nil
end
if not _autoRejoinEnabled then return end
local cg
pcall(function() cg = game:GetService("CoreGui") end)
if not cg then return end
_autoRejoinConn = cg.DescendantAdded:Connect(UIThread.callback(function(desc)
if desc.Name == "ErrorPrompt" and _autoRejoinEnabled then
task.wait(0.15)
task.spawn(_doRejoin)
end
end))
end
local theme = resolveTheme(Settings)
local macLib = GetGui()
macLib.Destroying:Connect(function()
unloaded = true
disconnectServices()
end)
local notifications = Instance.new("Frame")
notifications.Name = "Notifications"
notifications.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
notifications.BackgroundTransparency = 1
notifications.BorderColor3 = Color3.fromRGB(0, 0, 0)
notifications.BorderSizePixel = 0
notifications.Size = UDim2.fromScale(1, 1)
notifications.Parent = macLib
notifications.ZIndex = 2
local notificationsUIListLayout = Instance.new("UIListLayout")
notificationsUIListLayout.Name = "NotificationsUIListLayout"
notificationsUIListLayout.Padding = UDim.new(0, 10)
notificationsUIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
notificationsUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
notificationsUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
notificationsUIListLayout.Parent = notifications
local notificationsUIPadding = Instance.new("UIPadding")
notificationsUIPadding.Name = "NotificationsUIPadding"
notificationsUIPadding.PaddingBottom = UDim.new(0, 10)
notificationsUIPadding.PaddingLeft = UDim.new(0, 10)
notificationsUIPadding.PaddingRight = UDim.new(0, 10)
notificationsUIPadding.PaddingTop = UDim.new(0, 10)
notificationsUIPadding.Parent = notifications
local base = Instance.new("Frame")
base.Name = "Base"
base.Active = true
base.ClipsDescendants = true
base.AnchorPoint = Vector2.new(0.5, 0.5)
base.BackgroundColor3 = theme.base
base.BackgroundTransparency = ThemeEditor.windowTransparency(theme, acrylicBlur)
base.BorderColor3 = Color3.fromRGB(0, 0, 0)
base.BorderSizePixel = 0
base.Position = UDim2.fromScale(0.5, 0.5)
local _windowBaseSize = Settings.Size or UDim2.fromOffset(740, 560)
base.Size = _windowBaseSize
local baseUIScale = Instance.new("UIScale")
baseUIScale.Name = "BaseUIScale"
baseUIScale.Parent = base
local _manualScale = false
local autoScaleToggle,savedAutoScale
local _viewportConnection = nil
local compactGui = nil
local function getViewportSize()
local camera = Workspace and Workspace.CurrentCamera
return camera and camera.ViewportSize or Vector2.new(1280, 720)
end
local function calculateAutomaticScale()
local view=getViewportSize()
local preferred=Settings.DefaultScale
if type(preferred)~="number" then
preferred=1
if UserInputService.TouchEnabled and not (UserInputService.KeyboardEnabled and UserInputService.MouseEnabled) then
preferred=math.min(view.X,view.Y)>=600 and .7 or .6
end
end
local width=math.max(1,_windowBaseSize.X.Offset)
local height=math.max(1,_windowBaseSize.Y.Offset)
return math.max(.1,math.min(preferred,(view.X-24)/width,(view.Y-40)/height))
end
local _appliedScale = calculateAutomaticScale()
baseUIScale.Scale = _appliedScale
local function clampWindowToViewport()
local viewport = getViewportSize()
local width = (_windowBaseSize.X.Offset > 0 and _windowBaseSize.X.Offset or 740) * _appliedScale
local height = (_windowBaseSize.Y.Offset > 0 and _windowBaseSize.Y.Offset or 560) * _appliedScale
local halfWidth, halfHeight = width / 2, height / 2
local margin = 8
local currentCenter = base.AbsolutePosition - macLib.AbsolutePosition + base.AbsoluteSize / 2
if currentCenter.X == 0 and currentCenter.Y == 0 then
currentCenter = viewport / 2
end
local minX, maxX = halfWidth + margin, viewport.X - halfWidth - margin
local minY, maxY = halfHeight + margin, viewport.Y - halfHeight - margin
local x = minX > maxX and viewport.X / 2 or math.clamp(currentCenter.X, minX, maxX)
local y = minY > maxY and viewport.Y / 2 or math.clamp(currentCenter.Y, minY, maxY)
base.Position = UDim2.fromOffset(x, y)
end
local function applyAutomaticScale()
if _manualScale then return end
_appliedScale = calculateAutomaticScale()
baseUIScale.Scale = _appliedScale
local input=MacLib.Options["__maclib_uiscale"]
if input then input:UpdateText(tostring(math.floor(_appliedScale*100+.5)/100),true) end
task.defer(clampWindowToViewport)
end
local baseUICorner = Instance.new("UICorner")
baseUICorner.Name = "BaseUICorner"
baseUICorner.CornerRadius = UDim.new(0, 14)
baseUICorner.Parent = base
local baseUIStroke = Instance.new("UIStroke")
baseUIStroke.Name = "BaseUIStroke"
baseUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
baseUIStroke.Color = theme.stroke
baseUIStroke.Transparency = theme.strokeTrans or 0.80
baseUIStroke.Parent = base
local baseGradientFrame = Instance.new("Frame")
baseGradientFrame.Name = "BaseGradientFrame"
baseGradientFrame.Size = UDim2.fromScale(1, 1)
baseGradientFrame.BorderSizePixel = 0
baseGradientFrame.ZIndex = 0
baseGradientFrame.Parent = base
local baseGradientCorner = Instance.new("UICorner")
baseGradientCorner.CornerRadius = UDim.new(0, 14)
baseGradientCorner.Parent = baseGradientFrame
local baseGradient = Instance.new("UIGradient")
baseGradient.Name = "BaseGradient"
baseGradient.Rotation = 38
baseGradient.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0,    theme.gradientStart or 0.72),
NumberSequenceKeypoint.new(0.50, 1),
NumberSequenceKeypoint.new(1,    1),
})
baseGradient.Parent = baseGradientFrame
local appearance = ThemeEditor.create(base, theme, macLib)
appearance.FitWallpaper=function(w,h,requestedWidth)
appearance.WallpaperWidth=w;appearance.WallpaperHeight=h
local view=getViewportSize()
local width,height=WallpaperLocal.WindowSize(w,h,view.X,view.Y,_appliedScale,requestedWidth)
_windowBaseSize=UDim2.fromOffset(width,height)
base.Size=_windowBaseSize
if appearance.resizedSize then appearance.resizedSize=Vector2.new(width,height) end
applyAutomaticScale()
task.defer(clampWindowToViewport)
end
appearance.acrylic = acrylicBlur == true
ThemeEditor.bind(appearance, baseGradientFrame, "windowWash")
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sidebar.BackgroundTransparency = 1
sidebar.BorderColor3 = Color3.fromRGB(0, 0, 0)
sidebar.BorderSizePixel = 0
sidebar.Position = UDim2.fromScale(-3.52e-08, 4.69e-08)
sidebar.Size = UDim2.fromScale(0.26, 1)
ThemeEditor.bind(appearance, sidebar, "sidebar")
do
local corner = Instance.new("UICorner")
corner.CornerRadius = baseUICorner.CornerRadius
corner.Parent = sidebar
end
local divider = Instance.new("Frame")
divider.Name = "Divider"
divider.AnchorPoint = Vector2.new(1, 0)
divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
divider.BackgroundTransparency = 0.9
divider.BorderColor3 = Color3.fromRGB(0, 0, 0)
divider.BorderSizePixel = 0
divider.Position = UDim2.fromScale(1, 0)
divider.Size = UDim2.new(0, 1, 1, 0)
divider.Parent = sidebar
local dividerInteract = Instance.new("TextButton")
dividerInteract.Name = "DividerInteract"
dividerInteract.AnchorPoint = Vector2.new(0.5, 0)
dividerInteract.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dividerInteract.BackgroundTransparency = 1
dividerInteract.BorderColor3 = Color3.fromRGB(0, 0, 0)
dividerInteract.BorderSizePixel = 0
dividerInteract.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
dividerInteract.Position = UDim2.fromScale(0.5, 0)
dividerInteract.Size = UDim2.new(1, 6, 1, 0)
dividerInteract.Text = ""
dividerInteract.TextColor3 = Color3.fromRGB(0, 0, 0)
dividerInteract.TextSize = 14
dividerInteract.Parent = divider
local windowControls, minimize, exit = ThemeEditor.windowControls(appearance, Settings.DisabledWindowControls)
local information = Instance.new("Frame")
information.Name = "Information"
information.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
information.BackgroundTransparency = 1
information.BorderColor3 = Color3.fromRGB(0, 0, 0)
information.BorderSizePixel = 0
information.Position = UDim2.fromOffset(0, 0)
information.Size = UDim2.new(1, 0, 0, 63)
local divider2 = Instance.new("Frame")
divider2.Name = "Divider"
divider2.AnchorPoint = Vector2.new(0, 1)
divider2.BackgroundTransparency = 0.42
divider2.BorderColor3 = Color3.fromRGB(0, 0, 0)
divider2.BorderSizePixel = 0
divider2.Position = UDim2.fromScale(0, 1)
divider2.Size = UDim2.new(1, 0, 0, 1)
divider2.Parent = information
ThemeEditor.bind(appearance, divider2, "line")
local informationHolder = Instance.new("Frame")
informationHolder.Name = "InformationHolder"
informationHolder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
informationHolder.BackgroundTransparency = 1
informationHolder.BorderColor3 = Color3.fromRGB(0, 0, 0)
informationHolder.BorderSizePixel = 0
informationHolder.Position = UDim2.fromOffset(8, 6)
informationHolder.Size = UDim2.new(1, -16, 1, -13)
ThemeEditor.bind(appearance, informationHolder, "panel")
do
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = informationHolder
end
local informationHolderUIPadding = Instance.new("UIPadding")
informationHolderUIPadding.Name = "InformationHolderUIPadding"
informationHolderUIPadding.PaddingLeft = UDim.new(0, 7)
informationHolderUIPadding.PaddingRight = UDim.new(0, 5)
informationHolderUIPadding.Parent = informationHolder
local headerRow = Instance.new("Frame")
headerRow.Name = "HeaderRow"
headerRow.BackgroundTransparency = 1
headerRow.BorderSizePixel = 0
headerRow.Size = UDim2.fromScale(1, 1)
local headerRowLayout = Instance.new("UIListLayout")
headerRowLayout.FillDirection = Enum.FillDirection.Horizontal
headerRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
headerRowLayout.Padding = UDim.new(0, 8)
headerRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
headerRowLayout.Parent = headerRow
local lixLogo = Instance.new("ImageButton")
lixLogo.Name = "LixLogo"
lixLogo.AutoButtonColor = false
lixLogo.Active = true
lixLogo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
lixLogo.BackgroundTransparency = 1
lixLogo.BorderSizePixel = 0
lixLogo.Size = UDim2.fromOffset(41, 41)
lixLogo.Image = appearance.iconAsset or ThemeEditor.defaultIcon
lixLogo.ScaleType = Enum.ScaleType.Crop
appearance.headerIcon = lixLogo
lixLogo.LayoutOrder = 0
local lixLogoCorner = Instance.new("UICorner")
lixLogoCorner.CornerRadius = UDim.new(1, 0)
lixLogoCorner.Parent = lixLogo
local lixLogoStroke = Instance.new("UIStroke")
lixLogoStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
lixLogoStroke.Thickness = 1.5
lixLogoStroke.Transparency = 0.16
lixLogoStroke.Parent = lixLogo
ThemeEditor.bind(appearance, lixLogoStroke, "brandRing")
lixLogo.Parent = headerRow
local headerTextStack = Instance.new("Frame")
headerTextStack.Name = "HeaderTextStack"
headerTextStack.BackgroundTransparency = 1
headerTextStack.BorderSizePixel = 0
headerTextStack.LayoutOrder = 1
headerTextStack.Size = UDim2.new(1, -49, 0, 0)
headerTextStack.AutomaticSize = Enum.AutomaticSize.Y
local headerTextLayout = Instance.new("UIListLayout")
headerTextLayout.Padding = UDim.new(0, 1)
headerTextLayout.SortOrder = Enum.SortOrder.LayoutOrder
headerTextLayout.VerticalAlignment = Enum.VerticalAlignment.Center
headerTextLayout.Parent = headerTextStack
local title = Instance.new("TextLabel")
title.Name = "Title"
title.FontFace = Font.new(assets.interFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
title.Text = "Kero Hub"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 19
title.TextTransparency = 0.05
title.TextTruncate = Enum.TextTruncate.AtEnd
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextYAlignment = Enum.TextYAlignment.Top
title.AutomaticSize = Enum.AutomaticSize.Y
title.BackgroundTransparency = 1
title.BorderSizePixel = 0
title.LayoutOrder = 0
title.Size = UDim2.new(1, 0, 0, 0)
title.Parent = headerTextStack
local gameTitle = Instance.new("TextLabel")
gameTitle.Name = "GameTitle"
gameTitle.FontFace = Font.new(assets.interFont, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
gameTitle.Text = Settings.Title or ""
gameTitle.TextColor3 = ThemeEditor.white
gameTitle.TextSize = 12
gameTitle.TextTransparency = 0.28
gameTitle.TextTruncate = Enum.TextTruncate.AtEnd
gameTitle.TextXAlignment = Enum.TextXAlignment.Left
gameTitle.BackgroundTransparency = 1
gameTitle.LayoutOrder = 1
gameTitle.Size = UDim2.new(1, 0, 0, 15)
gameTitle.Visible = gameTitle.Text ~= ""
gameTitle.Parent = headerTextStack
headerTextStack.Parent = headerRow
headerRow.Parent = informationHolder
informationHolder.Parent = information
information.Parent = sidebar
local sidebarGroup = Instance.new("Frame")
sidebarGroup.Name = "SidebarGroup"
sidebarGroup.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sidebarGroup.BackgroundTransparency = 1
sidebarGroup.BorderColor3 = Color3.fromRGB(0, 0, 0)
sidebarGroup.BorderSizePixel = 0
sidebarGroup.Position = UDim2.fromOffset(0, 63)
sidebarGroup.Size = UDim2.new(1, 0, 1, -63)
local sidebarGroupUIPadding = Instance.new("UIPadding")
sidebarGroupUIPadding.Name = "SidebarGroupUIPadding"
sidebarGroupUIPadding.PaddingLeft = UDim.new(0, 10)
sidebarGroupUIPadding.PaddingRight = UDim.new(0, 10)
sidebarGroupUIPadding.PaddingTop = UDim.new(0, 10)
sidebarGroupUIPadding.PaddingBottom = UDim.new(0, 10)
sidebarGroupUIPadding.Parent = sidebarGroup
local tabSwitchers = Instance.new("Frame")
tabSwitchers.Name = "TabSwitchers"
tabSwitchers.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
tabSwitchers.BackgroundTransparency = 1
tabSwitchers.BorderColor3 = Color3.fromRGB(0, 0, 0)
tabSwitchers.BorderSizePixel = 0
tabSwitchers.Size = UDim2.new(1, 0, 1, -52)
local tabSwitchersScrollingFrame = Instance.new("ScrollingFrame")
tabSwitchersScrollingFrame.Name = "TabSwitchersScrollingFrame"
tabSwitchersScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabSwitchersScrollingFrame.BottomImage = ""
tabSwitchersScrollingFrame.CanvasSize = UDim2.new()
tabSwitchersScrollingFrame.ScrollBarImageTransparency = 0.8
tabSwitchersScrollingFrame.ScrollBarThickness = 1
tabSwitchersScrollingFrame.TopImage = ""
tabSwitchersScrollingFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
tabSwitchersScrollingFrame.BackgroundTransparency = 1
tabSwitchersScrollingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
tabSwitchersScrollingFrame.BorderSizePixel = 0
tabSwitchersScrollingFrame.Size = UDim2.fromScale(1, 1)
local tabSwitchersScrollingFrameUIListLayout = Instance.new("UIListLayout")
tabSwitchersScrollingFrameUIListLayout.Name = "TabSwitchersScrollingFrameUIListLayout"
tabSwitchersScrollingFrameUIListLayout.Padding = UDim.new(0, 17)
tabSwitchersScrollingFrameUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabSwitchersScrollingFrameUIListLayout.Parent = tabSwitchersScrollingFrame
local tabSwitchersScrollingFrameUIPadding = Instance.new("UIPadding")
tabSwitchersScrollingFrameUIPadding.Name = "TabSwitchersScrollingFrameUIPadding"
tabSwitchersScrollingFrameUIPadding.PaddingTop = UDim.new(0, 2)
tabSwitchersScrollingFrameUIPadding.Parent = tabSwitchersScrollingFrame
tabSwitchersScrollingFrame.Parent = tabSwitchers
tabSwitchers.Parent = sidebarGroup
local keyTimerInfoLabel = {UpdateName = function() end}
local settingsTabFunctions = nil
local content
function WindowFunctions:GetSettingsTab()
return settingsTabFunctions
end
sidebarGroup.Parent = sidebar
sidebar.Parent = base
content = Instance.new("Frame")
content.Name = "Content"
content.AnchorPoint = Vector2.new(1, 0)
content.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
content.BackgroundTransparency = 1
content.BorderColor3 = Color3.fromRGB(0, 0, 0)
content.BorderSizePixel = 0
content.Position = UDim2.fromScale(1, 4.69e-08)
content.Size = UDim2.fromScale(0.74, 1)
local resizingContent = false
local initialMouseX, initialSidebarWidth
local TweenSettings = {
DefaultTransparency = 0.9,
HoverTransparency = 0.85,
EasingStyle = Enum.EasingStyle.Sine
}
local function ChangeState(State)
Tween(divider, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
BackgroundTransparency = State == "Idle" and TweenSettings.DefaultTransparency or TweenSettings.HoverTransparency
}):Play()
end
dividerInteract.MouseEnter:Connect(UIThread.callback(function()
ChangeState("Hover")
end))
dividerInteract.MouseLeave:Connect(UIThread.callback(function()
ChangeState("Idle")
end))
dividerInteract.MouseButton1Down:Connect(UIThread.callback(function()
resizingContent = true
initialMouseX = UserInputService:GetMouseLocation().X
initialSidebarWidth = sidebar.AbsoluteSize.X
end))
ConnectService(UserInputService.InputEnded, UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 and resizingContent then
resizingContent = false
if appearance.sidebarRatio and appearance.persistUI then appearance.persistUI() end
end
end))
ConnectService(UserInputService.InputChanged, UIThread.callback(function(input)
if resizingContent and input.UserInputType == Enum.UserInputType.MouseMovement then
if type(initialMouseX) ~= "number" or type(initialSidebarWidth) ~= "number" then
resizingContent = false
return
end
local width = base.AbsoluteSize.X
if width <= 0 then return end
local delta = UserInputService:GetMouseLocation().X - initialMouseX
local fraction = (initialSidebarWidth + delta) / width
local ratio = math.abs(fraction - 0.26) < 0.02 and 0.26 or math.clamp(fraction, 0.20, 0.38)
if sidebar.Size.X.Scale == ratio then return end
appearance.sidebarRatio = ratio
sidebar.Size = UDim2.fromScale(ratio, 1)
content.Size = UDim2.fromScale(1 - ratio, 1)
end
end))
local topbar = Instance.new("Frame")
topbar.Name = "Topbar"
topbar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
topbar.BackgroundTransparency = 1
topbar.BorderColor3 = Color3.fromRGB(0, 0, 0)
topbar.BorderSizePixel = 0
topbar.Size = UDim2.new(1, 0, 0, 63)
local divider4 = Instance.new("Frame")
divider4.Name = "Divider"
divider4.AnchorPoint = Vector2.new(0, 1)
divider4.BackgroundTransparency = 0.42
divider4.BorderColor3 = Color3.fromRGB(0, 0, 0)
divider4.BorderSizePixel = 0
divider4.Position = UDim2.fromScale(0, 1)
divider4.Size = UDim2.new(1, 0, 0, 1)
divider4.Parent = topbar
ThemeEditor.bind(appearance, divider4, "line")
local elements = Instance.new("Frame")
elements.Name = "Elements"
elements.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
elements.BackgroundTransparency = 1
elements.BorderColor3 = Color3.fromRGB(0, 0, 0)
elements.BorderSizePixel = 0
elements.Size = UDim2.fromScale(1, 1)
local uIPadding2 = Instance.new("UIPadding")
uIPadding2.Name = "UIPadding"
uIPadding2.PaddingLeft = UDim.new(0, 20)
uIPadding2.PaddingRight = UDim.new(0, 20)
uIPadding2.Parent = elements
local moveIcon = Instance.new("ImageButton")
moveIcon.Name = "MoveIcon"
moveIcon.Image = assets.transform
moveIcon.ImageTransparency = 0.7
moveIcon.AnchorPoint = Vector2.new(1, 0.5)
moveIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
moveIcon.BackgroundTransparency = 1
moveIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
moveIcon.BorderSizePixel = 0
moveIcon.Position = UDim2.new(1, -221, 0.5, 0)
moveIcon.Size = UDim2.fromOffset(15, 15)
moveIcon.Parent = elements
moveIcon.Visible = Settings.DragStyle == 1
local interact = Instance.new("TextButton")
interact.Name = "Interact"
interact.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
interact.Text = ""
interact.TextColor3 = Color3.fromRGB(0, 0, 0)
interact.TextSize = 14
interact.AnchorPoint = Vector2.new(0.5, 0.5)
interact.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
interact.BackgroundTransparency = 1
interact.BorderColor3 = Color3.fromRGB(0, 0, 0)
interact.BorderSizePixel = 0
interact.Position = UDim2.fromScale(0.5, 0.5)
interact.Size = UDim2.fromOffset(40, 40)
interact.Parent = moveIcon
local function ChangemoveIconState(State)
if State == "Default" then
Tween(moveIcon, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
ImageTransparency = 0.7
}):Play()
elseif State == "Hover" then
Tween(moveIcon, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
ImageTransparency = 0.4
}):Play()
end
end
interact.MouseEnter:Connect(UIThread.callback(function()
ChangemoveIconState("Hover")
end))
interact.MouseLeave:Connect(UIThread.callback(function()
ChangemoveIconState("Default")
end))
do
local moveHandle = Settings.DragStyle == 1 and interact or base
local drag
local function contains(widget, point)
if not widget or not widget.Visible then return false end
local start = widget.AbsolutePosition
local size = widget.AbsoluteSize
return point.X >= start.X and point.X <= start.X + size.X
and point.Y >= start.Y and point.Y <= start.Y + size.Y
end
local function startDrag(input)
local kind = input.UserInputType
if drag or appearance.resizing or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
local point = input.Position
if contains(appearance.resizeGrip, point) then return end
local touch = kind == Enum.UserInputType.Touch
if touch then
if not contains(topbar, point) and not contains(information, point) then return end
if contains(appearance.searchBox, point) or contains(windowControls, point) or contains(lixLogo, point) then return end
end
drag = {input = input, touch = touch, start = point, position = base.Position}
end
moveHandle.InputBegan:Connect(UIThread.callback(startDrag))
if moveHandle ~= base then
base.InputBegan:Connect(UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.Touch then startDrag(input) end
end))
end
local moved = ConnectService(UserInputService.InputChanged, UIThread.callback(function(input)
if not drag or appearance.resizing or not base.Visible then return end
if drag.touch and input ~= drag.input then return end
if not drag.touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
local delta = input.Position - drag.start
if not drag.moved and delta.Magnitude < (drag.touch and 7 or 3) then return end
drag.moved = true
local start = drag.position
base.Position = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
end))
local ended = ConnectService(UserInputService.InputEnded, UIThread.callback(function(input)
if not drag then return end
if drag.touch and input ~= drag.input then return end
if not drag.touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
local finished = drag
drag = nil
if finished.moved then
task.defer(function()
if not base.Parent then return end
if finished.touch then clampWindowToViewport() end
appearance.windowMoved = true
if appearance.persistUI then appearance.persistUI() end
end)
end
end))
base:GetPropertyChangedSignal("Visible"):Connect(UIThread.callback(function()
if not base.Visible then drag = nil end
end))
base.Destroying:Connect(UIThread.callback(function()
moved:Disconnect()
ended:Disconnect()
end))
end
local currentTab = Instance.new("TextLabel")
currentTab.Name = "CurrentTab"
currentTab.FontFace = Font.new(assets.interFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
currentTab.RichText = true
currentTab.Text = ""
currentTab.RichText = true
currentTab.TextColor3 = Color3.fromRGB(255, 255, 255)
currentTab.TextSize = 23
currentTab.TextTransparency = 0.04
currentTab.TextTruncate = Enum.TextTruncate.AtEnd
currentTab.TextXAlignment = Enum.TextXAlignment.Left
currentTab.TextYAlignment = Enum.TextYAlignment.Top
currentTab.AnchorPoint = Vector2.new(0, 0.5)
currentTab.AutomaticSize = Enum.AutomaticSize.Y
currentTab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
currentTab.BackgroundTransparency = 1
currentTab.BorderColor3 = Color3.fromRGB(0, 0, 0)
currentTab.BorderSizePixel = 0
currentTab.Position = UDim2.fromScale(0, 0.5)
currentTab.Size = UDim2.new(1, Settings.DragStyle == 1 and -246 or -218, 0, 0)
currentTab.Parent = elements
local searchContainer = Instance.new("Frame")
searchContainer.Name = "SearchContainer"
searchContainer.AnchorPoint = Vector2.new(1, 0.5)
searchContainer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
searchContainer.BackgroundTransparency = 0.95
searchContainer.BorderColor3 = Color3.fromRGB(0, 0, 0)
searchContainer.BorderSizePixel = 0
searchContainer.Position = UDim2.new(1, -68, 0.5, 0)
searchContainer.Size = UDim2.fromOffset(134, 32)
searchContainer.Parent = elements
appearance.searchBox = searchContainer
local searchContainerUICorner = Instance.new("UICorner")
searchContainerUICorner.CornerRadius = UDim.new(0, 8)
searchContainerUICorner.Parent = searchContainer
local searchContainerUIStroke = Instance.new("UIStroke")
searchContainerUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
searchContainerUIStroke.Color = Color3.fromRGB(255, 255, 255)
searchContainerUIStroke.Transparency = 0.82
searchContainerUIStroke.Parent = searchContainer
ThemeEditor.bind(appearance, searchContainer, "field")
local searchIcon = Instance.new("ImageLabel")
searchIcon.Image = assets.searchIcon
searchIcon.ImageColor3 = Color3.fromRGB(158, 158, 158)
searchIcon.AnchorPoint = Vector2.new(0, 0.5)
searchIcon.BackgroundTransparency = 1
searchIcon.BorderSizePixel = 0
searchIcon.Position = UDim2.new(0, 7, 0.5, 0)
searchIcon.Size = UDim2.fromOffset(13, 13)
searchIcon.Parent = searchContainer
ThemeEditor.bind(appearance, searchIcon, "icon")
local searchInput = Instance.new("TextBox")
searchInput.Name = "SearchInput"
searchInput.FontFace = Font.new(assets.interFont, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
searchInput.PlaceholderText = "Search..."
searchInput.PlaceholderColor3 = Color3.fromRGB(112, 112, 112)
searchInput.Text = ""
searchInput.TextColor3 = Color3.fromRGB(218, 218, 218)
searchInput.TextSize = 13
searchInput.TextXAlignment = Enum.TextXAlignment.Left
searchInput.BackgroundTransparency = 1
searchInput.BorderSizePixel = 0
searchInput.ClearTextOnFocus = false
searchInput.AnchorPoint = Vector2.new(0, 0.5)
searchInput.Position = UDim2.new(0, 27, 0.5, 0)
searchInput.Size = UDim2.new(1, -33, 1, 0)
searchInput.Parent = searchContainer
ThemeEditor.bind(appearance, searchInput, "text")
searchInput.Focused:Connect(UIThread.callback(function()
searchContainerUIStroke.Color = appearance.palette.accent
end))
searchInput.FocusLost:Connect(UIThread.callback(function()
searchContainerUIStroke.Color = appearance.palette.line
end))
local searchResults = Instance.new("Frame")
searchResults.Name = "SearchResults"
searchResults.AnchorPoint = Vector2.new(1, 0)
searchResults.BackgroundColor3 = theme.searchBg
searchResults.BackgroundTransparency = 0.02
searchResults.BorderSizePixel = 0
searchResults.Position = UDim2.new(1, -88, 0, 64)
searchResults.Size = UDim2.fromOffset(215, 0)
searchResults.AutomaticSize = Enum.AutomaticSize.Y
searchResults.Visible = false
searchResults.ZIndex = 50
searchResults.ClipsDescendants = true
searchResults.Parent = content
local searchResultsUICorner = Instance.new("UICorner")
searchResultsUICorner.CornerRadius = UDim.new(0, 10)
searchResultsUICorner.Parent = searchResults
local searchResultsUIStroke = Instance.new("UIStroke")
searchResultsUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
searchResultsUIStroke.Color = Color3.fromRGB(255, 255, 255)
searchResultsUIStroke.Transparency = 0.84
searchResultsUIStroke.Parent = searchResults
ThemeEditor.bind(appearance, searchResultsUIStroke, "line")
local searchResultsUIPadding = Instance.new("UIPadding")
searchResultsUIPadding.PaddingTop = UDim.new(0, 8)
searchResultsUIPadding.PaddingBottom = UDim.new(0, 8)
searchResultsUIPadding.Parent = searchResults
local searchResultsLayout = Instance.new("UIListLayout")
searchResultsLayout.SortOrder = Enum.SortOrder.LayoutOrder
searchResultsLayout.Parent = searchResults
local searchEmptyLabel = Instance.new("TextLabel")
searchEmptyLabel.FontFace = Font.new(assets.interFont, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
searchEmptyLabel.Text = "No results found"
searchEmptyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
searchEmptyLabel.TextSize = 13
searchEmptyLabel.TextTransparency = 0.55
searchEmptyLabel.TextXAlignment = Enum.TextXAlignment.Center
searchEmptyLabel.BackgroundTransparency = 1
searchEmptyLabel.BorderSizePixel = 0
searchEmptyLabel.Size = UDim2.new(1, 0, 0, 30)
searchEmptyLabel.ZIndex = 51
searchEmptyLabel.Visible = false
searchEmptyLabel.Parent = searchResults
local activeFlashId = 0
local flashHighlights = {}
local function restoreHighlights()
for _, h in pairs(flashHighlights) do
if h.obj and h.obj.Parent then
h.obj.TextTransparency = h.origTransparency
h.obj.TextColor3 = h.origColor
end
end
flashHighlights = {}
end
local function clearResultEntries()
for _, child in pairs(searchResults:GetChildren()) do
if child:IsA("TextButton") then
child:Destroy()
end
end
searchEmptyLabel.Visible = false
end
local function closeResults()
searchResults.Visible = false
clearResultEntries()
end
local function navigateTo(entry)
closeResults()
searchInput.Text = ""
if entry.tabSelectFunc then
entry.tabSelectFunc()
end
local revealed = entry.revealFunc and entry.revealFunc()
if revealed then task.wait() end
if entry.scrollFrame and entry.element then
task.wait()
local elem = entry.element
local sf = entry.scrollFrame
local relY = elem.AbsolutePosition.Y - sf.AbsolutePosition.Y + sf.CanvasPosition.Y
local targetY = math.clamp(relY - sf.AbsoluteSize.Y / 3, 0, math.max(0, sf.AbsoluteCanvasSize.Y - sf.AbsoluteSize.Y))
sf.CanvasPosition = Vector2.new(0, targetY)
activeFlashId = activeFlashId + 1
local thisFlash = activeFlashId
restoreHighlights()
local toFlash = {}
for _, child in pairs(elem:GetDescendants()) do
if (child:IsA("TextLabel") or child:IsA("TextButton")) and child.TextTransparency < 0.9 then
table.insert(toFlash, {obj = child, origTransparency = child.TextTransparency, origColor = child.TextColor3})
end
end
flashHighlights = toFlash
local function setFlash(bright)
if thisFlash ~= activeFlashId then return end
for _, h in pairs(toFlash) do
if h.obj and h.obj.Parent then
h.obj.TextTransparency = bright and 0 or h.origTransparency
h.obj.TextColor3 = bright and Color3.fromRGB(195, 220, 255) or h.origColor
end
end
end
task.spawn(function()
for _ = 1, 3 do
setFlash(true)
task.wait(0.38)
setFlash(false)
task.wait(0.38)
end
if thisFlash == activeFlashId then
restoreHighlights()
end
end)
end
end
local function runSearch(query)
clearResultEntries()
if query == "" then
searchResults.Visible = false
return
end
local q = query:lower()
local matches = {}
for _, entry in ipairs(searchRegistry) do
if tostring(entry.name):lower():find(q, 1, true) then
table.insert(matches, entry)
if #matches >= 8 then break end
end
end
if #matches == 0 then
searchEmptyLabel.Visible = true
searchResults.Visible = true
return
end
for i, entry in ipairs(matches) do
local btn = Instance.new("TextButton")
btn.Text = ""
btn.AutoButtonColor = false
btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
btn.BackgroundTransparency = 1
btn.BorderSizePixel = 0
btn.Size = UDim2.new(1, 0, 0, 0)
btn.AutomaticSize = Enum.AutomaticSize.Y
btn.LayoutOrder = i
btn.ZIndex = 51
local btnPadding = Instance.new("UIPadding")
btnPadding.PaddingLeft = UDim.new(0, 14)
btnPadding.PaddingRight = UDim.new(0, 14)
btnPadding.PaddingTop = UDim.new(0, 7)
btnPadding.PaddingBottom = UDim.new(0, 7)
btnPadding.Parent = btn
local label = Instance.new("TextLabel")
label.FontFace = Font.new(assets.interFont, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
label.Text = tostring(entry.name) .. "  ·  " .. tostring(entry.tabName or "")
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextSize = 13
label.TextTransparency = 0.35
label.TextWrapped = true
label.TextXAlignment = Enum.TextXAlignment.Left
label.BackgroundTransparency = 1
label.BorderSizePixel = 0
label.Size = UDim2.new(1, 0, 0, 0)
label.AutomaticSize = Enum.AutomaticSize.Y
label.ZIndex = 51
label.Parent = btn
btn.MouseEnter:Connect(UIThread.callback(function()
label.TextTransparency = 0.02
btn.BackgroundTransparency = 0.9
end))
btn.MouseLeave:Connect(UIThread.callback(function()
label.TextTransparency = 0.35
btn.BackgroundTransparency = 1
end))
local clicked = false
btn.InputBegan:Connect(UIThread.callback(function(input)
if clicked then return end
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
clicked = true
navigateTo(entry)
end
end))
btn.Parent = searchResults
end
searchResults.Visible = true
end
local searchFocused = false
searchInput:GetPropertyChangedSignal("Text"):Connect(UIThread.callback(function()
runSearch(searchInput.Text)
end))
searchInput.Focused:Connect(UIThread.callback(function()
searchFocused = true
if searchInput.Text ~= "" then
runSearch(searchInput.Text)
end
end))
searchInput.FocusLost:Connect(UIThread.callback(function()
searchFocused = false
task.wait(0.18)
if not searchFocused then
closeResults()
end
end))
elements.Parent = topbar
topbar.Parent = content
windowControls.Parent = topbar
content.Parent = base
local globalSettings = Instance.new("Frame")
globalSettings.Name = "GlobalSettings"
globalSettings.AutomaticSize = Enum.AutomaticSize.XY
globalSettings.BackgroundColor3 = theme.base
globalSettings.BorderColor3 = Color3.fromRGB(0, 0, 0)
globalSettings.BorderSizePixel = 0
globalSettings.Position = UDim2.fromScale(0.298, 0.104)
local globalSettingsUIStroke = Instance.new("UIStroke")
globalSettingsUIStroke.Name = "GlobalSettingsUIStroke"
globalSettingsUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
globalSettingsUIStroke.Color = theme.stroke
globalSettingsUIStroke.Transparency = 0.82
globalSettingsUIStroke.Parent = globalSettings
local globalSettingsUICorner = Instance.new("UICorner")
globalSettingsUICorner.Name = "GlobalSettingsUICorner"
globalSettingsUICorner.CornerRadius = UDim.new(0, 10)
globalSettingsUICorner.Parent = globalSettings
local globalSettingsUIPadding = Instance.new("UIPadding")
globalSettingsUIPadding.Name = "GlobalSettingsUIPadding"
globalSettingsUIPadding.PaddingBottom = UDim.new(0, 10)
globalSettingsUIPadding.PaddingTop = UDim.new(0, 10)
globalSettingsUIPadding.Parent = globalSettings
local globalSettingsUIListLayout = Instance.new("UIListLayout")
globalSettingsUIListLayout.Name = "GlobalSettingsUIListLayout"
globalSettingsUIListLayout.Padding = UDim.new(0, 5)
globalSettingsUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
globalSettingsUIListLayout.Parent = globalSettings
local globalSettingsUIScale = Instance.new("UIScale")
globalSettingsUIScale.Name = "GlobalSettingsUIScale"
globalSettingsUIScale.Scale = 1e-07
globalSettingsUIScale.Parent = globalSettings
globalSettings.Parent = base
base.Parent = macLib
function WindowFunctions:UpdateTitle(NewTitle)
title.Text = NewTitle
end
local hovering
local toggled = globalSettingsUIScale.Scale == 1 and true or false
local function toggle()
if not toggled then
local intween = Tween(globalSettingsUIScale, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
Scale = 1
})
intween:Play()
intween.Completed:Wait()
toggled = true
elseif toggled then
local outtween = Tween(globalSettingsUIScale, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
Scale = 0
})
outtween:Play()
outtween.Completed:Wait()
toggled = false
end
end
globalSettings.MouseEnter:Connect(UIThread.callback(function()
hovering = true
end))
globalSettings.MouseLeave:Connect(UIThread.callback(function()
hovering = false
end))
ConnectService(UserInputService.InputEnded, UIThread.callback(function(inp)
if inp.UserInputType == Enum.UserInputType.MouseButton1 and toggled and not hovering then
toggle()
end
end))
local BlurTarget = base
local HS = HttpService
local camera = workspace.CurrentCamera
local MTREL = "Glass"
local binds = {}
local wedgeguid = HS:GenerateGUID(true)
local DepthOfField
for _,v in pairs(Lighting:GetChildren()) do
if not v:IsA("DepthOfFieldEffect") and v:HasTag(".") then
DepthOfField = Instance.new('DepthOfFieldEffect')
DepthOfField.FarIntensity = 0
DepthOfField.FocusDistance = 51.6
DepthOfField.InFocusRadius = 50
DepthOfField.NearIntensity = 1
DepthOfField.Name = HS:GenerateGUID(true)
DepthOfField:AddTag(".")
elseif v:IsA("DepthOfFieldEffect") and v:HasTag(".") then
DepthOfField = v
end
end
if not DepthOfField then
DepthOfField = Instance.new('DepthOfFieldEffect')
DepthOfField.FarIntensity = 0
DepthOfField.FocusDistance = 51.6
DepthOfField.InFocusRadius = 50
DepthOfField.NearIntensity = 1
DepthOfField.Name = HS:GenerateGUID(true)
DepthOfField:AddTag(".")
end
local frame = Instance.new('Frame')
frame.Parent = BlurTarget
frame.Size = UDim2.new(0.97, 0, 0.97, 0)
frame.Position = UDim2.new(0.5, 0, 0.5, 0)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundTransparency = 1
frame.Name = HS:GenerateGUID(true)
do
local function IsNotNaN(x)
return x == x
end
local continue = IsNotNaN(camera:ScreenPointToRay(0,0).Origin.x)
while not continue do
RunService.RenderStepped:Wait()
continue = IsNotNaN(camera:ScreenPointToRay(0,0).Origin.x)
end
end
local DrawQuad; do
local acos, max, pi, sqrt = math.acos, math.max, math.pi, math.sqrt
local sz = 0.2
local function DrawTriangle(v1, v2, v3, p0, p1)
local s1 = (v1 - v2).magnitude
local s2 = (v2 - v3).magnitude
local s3 = (v3 - v1).magnitude
local smax = max(s1, s2, s3)
local A, B, C
if s1 == smax then
A, B, C = v1, v2, v3
elseif s2 == smax then
A, B, C = v2, v3, v1
elseif s3 == smax then
A, B, C = v3, v1, v2
end
local para = ( (B-A).x*(C-A).x + (B-A).y*(C-A).y + (B-A).z*(C-A).z ) / (A-B).magnitude
local perp = sqrt((C-A).magnitude^2 - para*para)
local dif_para = (A - B).magnitude - para
local st = CFrame.new(B, A)
local za = CFrame.Angles(pi/2,0,0)
local cf0 = st
local Top_Look = (cf0 * za).lookVector
local Mid_Point = A + CFrame.new(A, B).lookVector * para
local Needed_Look = CFrame.new(Mid_Point, C).lookVector
local dot = Top_Look.x*Needed_Look.x + Top_Look.y*Needed_Look.y + Top_Look.z*Needed_Look.z
local ac = CFrame.Angles(0, 0, acos(dot))
cf0 = cf0 * ac
if ((cf0 * za).lookVector - Needed_Look).magnitude > 0.01 then
cf0 = cf0 * CFrame.Angles(0, 0, -2*acos(dot))
end
cf0 = cf0 * CFrame.new(0, perp/2, -(dif_para + para/2))
local cf1 = st * ac * CFrame.Angles(0, pi, 0)
if ((cf1 * za).lookVector - Needed_Look).magnitude > 0.01 then
cf1 = cf1 * CFrame.Angles(0, 0, 2*acos(dot))
end
cf1 = cf1 * CFrame.new(0, perp/2, dif_para/2)
if not p0 then
p0 = Instance.new('Part')
p0.FormFactor = 'Custom'
p0.TopSurface = 0
p0.BottomSurface = 0
p0.Anchored = true
p0.CanCollide = false
p0.CastShadow = false
p0.Material = MTREL
p0.Size = Vector3.new(sz, sz, sz)
p0.Name = HS:GenerateGUID(true)
local mesh = Instance.new('SpecialMesh', p0)
mesh.MeshType = 2
mesh.Name = wedgeguid
end
p0[wedgeguid].Scale = Vector3.new(0, perp/sz, para/sz)
p0.CFrame = cf0
if not p1 then
p1 = p0:clone()
end
p1[wedgeguid].Scale = Vector3.new(0, perp/sz, dif_para/sz)
p1.CFrame = cf1
return p0, p1
end
function DrawQuad(v1, v2, v3, v4, parts)
parts[1], parts[2] = DrawTriangle(v1, v2, v3, parts[1], parts[2])
parts[3], parts[4] = DrawTriangle(v3, v2, v4, parts[3], parts[4])
end
end
if binds[frame] then
return binds[frame].parts
end
local parts = {}
local parents = {}
do
local function add(child)
if child:IsA'GuiObject' then
parents[#parents + 1] = child
add(child.Parent)
end
end
add(frame)
end
local function IsVisible(instance)
while instance do
if instance:IsA("GuiObject") then
if not instance.Visible then
return false
end
elseif instance:IsA("ScreenGui") then
if not instance.Enabled then
return false
end
break
end
instance = instance.Parent
end
return true
end
local blurDisposed = false
DepthOfField.Destroying:Connect(function() blurDisposed = true end)
local function UpdateOrientation(fetchProps)
if blurDisposed or unloaded then return end
local liveCamera = workspace.CurrentCamera
if not liveCamera or not liveCamera.Parent then return end
if not IsVisible(frame) or not acrylicBlur or unloaded then
for _, pt in pairs(parts) do
if pt.Parent then pt.Parent = nil end
end
DepthOfField.Enabled = false
DepthOfField.Parent = nil
return
end
if frame.AbsoluteSize.X <= 0 or frame.AbsoluteSize.Y <= 0 then return end
if not DepthOfField.Parent then
DepthOfField.Parent = Lighting
end
if not DepthOfField.Enabled then DepthOfField.Enabled = true end
local applyMaterial = fetchProps == true or not parts[1] or parts[1].Parent ~= liveCamera
local zIndex = 1 - 0.05*frame.ZIndex
local tl, br = frame.AbsolutePosition, frame.AbsolutePosition + frame.AbsoluteSize
local tr, bl = Vector2.new(br.x, tl.y), Vector2.new(tl.x, br.y)
do
local rot = 0;
for _, v in ipairs(parents) do
rot = rot + v.Rotation
end
if rot ~= 0 and rot%180 ~= 0 then
local mid = tl:lerp(br, 0.5)
local s, c = math.sin(math.rad(rot)), math.cos(math.rad(rot))
local vec = tl
tl = Vector2.new(c*(tl.x - mid.x) - s*(tl.y - mid.y), s*(tl.x - mid.x) + c*(tl.y - mid.y)) + mid
tr = Vector2.new(c*(tr.x - mid.x) - s*(tr.y - mid.y), s*(tr.x - mid.x) + c*(tr.y - mid.y)) + mid
bl = Vector2.new(c*(bl.x - mid.x) - s*(bl.y - mid.y), s*(bl.x - mid.x) + c*(bl.y - mid.y)) + mid
br = Vector2.new(c*(br.x - mid.x) - s*(br.y - mid.y), s*(br.x - mid.x) + c*(br.y - mid.y)) + mid
end
end
DrawQuad(
liveCamera:ScreenPointToRay(tl.x, tl.y, zIndex).Origin,
liveCamera:ScreenPointToRay(tr.x, tr.y, zIndex).Origin,
liveCamera:ScreenPointToRay(bl.x, bl.y, zIndex).Origin,
liveCamera:ScreenPointToRay(br.x, br.y, zIndex).Origin,
parts
)
if applyMaterial then
local tint = BrickColor.new(theme.acrylicTint)
local transparency = appearance.acrylicTransparency or theme.acrylicTrans
for _, pt in pairs(parts) do
pt.Transparency = transparency
pt.BrickColor = tint
pt.Parent = liveCamera
end
end
end
UpdateOrientation(true)
do
local render = ConnectService(RunService.RenderStepped, UIThread.callback(function() UpdateOrientation(false) end))
macLib.Destroying:Connect(UIThread.callback(function()
render:Disconnect()
for _, part in pairs(parts) do part:Destroy() end
if not blurDisposed then DepthOfField.Enabled = false; DepthOfField.Parent = nil end
end))
end
function WindowFunctions:SetTheme(newTheme, wallpaperReport)
local t = resolveTheme({ Theme = appearance.custom[newTheme] or newTheme })
theme = t
base.BackgroundColor3       = t.base
base.BackgroundTransparency = ThemeEditor.windowTransparency(t, acrylicBlur)
baseUIStroke.Color          = t.stroke
baseUIStroke.Transparency   = t.strokeTrans or 0.80
if baseGradient then
baseGradient.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0,    t.gradientStart or 0.72),
NumberSequenceKeypoint.new(0.50, 1),
NumberSequenceKeypoint.new(1,    1),
})
end
globalSettings.BackgroundColor3 = t.base
globalSettingsUIStroke.Color     = t.stroke
searchResults.BackgroundColor3 = t.searchBg
ThemeEditor.apply(appearance, t, wallpaperReport)
if appearance.paintOverlay then appearance.paintOverlay() end
UpdateOrientation(true)
end
function WindowFunctions:GlobalSetting(Settings)
hasGlobalSetting = true
local GlobalSettingFunctions = {}
local globalSetting = Instance.new("TextButton")
globalSetting.Name = "GlobalSetting"
globalSetting.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
globalSetting.Text = ""
globalSetting.TextColor3 = Color3.fromRGB(0, 0, 0)
globalSetting.TextSize = 14
globalSetting.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
globalSetting.BackgroundTransparency = 1
globalSetting.BorderColor3 = Color3.fromRGB(0, 0, 0)
globalSetting.BorderSizePixel = 0
globalSetting.Size = UDim2.fromOffset(200, 30)
local globalSettingToggleUIPadding = Instance.new("UIPadding")
globalSettingToggleUIPadding.Name = "GlobalSettingToggleUIPadding"
globalSettingToggleUIPadding.PaddingLeft = UDim.new(0, 15)
globalSettingToggleUIPadding.Parent = globalSetting
local settingName = Instance.new("TextLabel")
settingName.Name = "SettingName"
settingName.FontFace = Font.new(assets.interFont)
settingName.Text = Settings.Name
settingName.RichText = true
settingName.TextColor3 = Color3.fromRGB(255, 255, 255)
settingName.TextSize = 13
settingName.TextTransparency = 0.5
settingName.TextTruncate = Enum.TextTruncate.SplitWord
settingName.TextXAlignment = Enum.TextXAlignment.Left
settingName.TextYAlignment = Enum.TextYAlignment.Top
settingName.AnchorPoint = Vector2.new(0, 0.5)
settingName.AutomaticSize = Enum.AutomaticSize.Y
settingName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
settingName.BackgroundTransparency = 1
settingName.BorderColor3 = Color3.fromRGB(0, 0, 0)
settingName.BorderSizePixel = 0
settingName.Position = UDim2.fromScale(1.3e-07, 0.5)
settingName.Size = UDim2.new(1,-40,0,0)
settingName.Parent = globalSetting
local globalSettingToggleUIListLayout = Instance.new("UIListLayout")
globalSettingToggleUIListLayout.Name = "GlobalSettingToggleUIListLayout"
globalSettingToggleUIListLayout.Padding = UDim.new(0, 10)
globalSettingToggleUIListLayout.FillDirection = Enum.FillDirection.Horizontal
globalSettingToggleUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
globalSettingToggleUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
globalSettingToggleUIListLayout.Parent = globalSetting
local checkmark = Instance.new("TextLabel")
checkmark.Name = "Checkmark"
checkmark.FontFace = Font.new(
assets.interFont,
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
checkmark.Text = "✓"
checkmark.TextColor3 = Color3.fromRGB(255, 255, 255)
checkmark.TextSize = 13
checkmark.TextTransparency = 1
checkmark.TextXAlignment = Enum.TextXAlignment.Left
checkmark.TextYAlignment = Enum.TextYAlignment.Top
checkmark.AnchorPoint = Vector2.new(0, 0.5)
checkmark.AutomaticSize = Enum.AutomaticSize.Y
checkmark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
checkmark.BackgroundTransparency = 1
checkmark.BorderColor3 = Color3.fromRGB(0, 0, 0)
checkmark.BorderSizePixel = 0
checkmark.LayoutOrder = -1
checkmark.Position = UDim2.fromScale(1.3e-07, 0.5)
checkmark.Size = UDim2.fromOffset(-10, 0)
checkmark.Parent = globalSetting
globalSetting.Parent = globalSettings
local tweensettings = {
duration = 0.2,
easingStyle = Enum.EasingStyle.Quint,
transparencyIn = 0.2,
transparencyOut = 0.5,
checkSizeIncrease = 12,
checkSizeDecrease = -globalSettingToggleUIListLayout.Padding.Offset,
waitTime = 1
}
local tweens = {
checkIn = Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
Size = UDim2.new(checkmark.Size.X.Scale, tweensettings.checkSizeIncrease, checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
}),
checkOut = Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
Size = UDim2.new(checkmark.Size.X.Scale, tweensettings.checkSizeDecrease, checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
}),
nameIn = Tween(settingName, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
TextTransparency = tweensettings.transparencyIn
}),
nameOut = Tween(settingName, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
TextTransparency = tweensettings.transparencyOut
})
}
local function Toggle(State)
if not State then
tweens.checkOut:Play()
tweens.nameOut:Play()
checkmark:GetPropertyChangedSignal("AbsoluteSize"):Connect(UIThread.callback(function()
if checkmark.AbsoluteSize.X <= 0 then
checkmark.TextTransparency = 1
end
end))
else
tweens.checkIn:Play()
tweens.nameIn:Play()
checkmark:GetPropertyChangedSignal("AbsoluteSize"):Connect(UIThread.callback(function()
if checkmark.AbsoluteSize.X > 0 then
checkmark.TextTransparency = 0
end
end))
end
end
local toggled = Settings.Default
Toggle(toggled)
globalSetting.MouseButton1Click:Connect(UIThread.callback(_sd(function()
toggled = not toggled
Toggle(toggled)
if Settings.Callback then
Settings.Callback(toggled)
end
end)))
function GlobalSettingFunctions:UpdateName(NewName)
settingName.Text = NewName
end
function GlobalSettingFunctions:UpdateState(NewState)
Toggle(NewState)
toggled = NewState
end
return GlobalSettingFunctions
end
function WindowFunctions:TabGroup()
local SectionFunctions = {}
local tabGroup = Instance.new("Frame")
tabGroup.Name = "Section"
tabGroup.AutomaticSize = Enum.AutomaticSize.Y
tabGroup.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
tabGroup.BackgroundTransparency = 1
tabGroup.BorderColor3 = Color3.fromRGB(0, 0, 0)
tabGroup.BorderSizePixel = 0
tabGroup.Size = UDim2.fromScale(1, 0)
local divider3 = Instance.new("Frame")
divider3.Name = "Divider"
divider3.AnchorPoint = Vector2.new(0.5, 1)
divider3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
divider3.BackgroundTransparency = 0.9
divider3.BorderColor3 = Color3.fromRGB(0, 0, 0)
divider3.BorderSizePixel = 0
divider3.Position = UDim2.fromScale(0.5, 1)
divider3.Size = UDim2.new(1, -21, 0, 1)
divider3.Parent = tabGroup
local sectionTabSwitchers = Instance.new("Frame")
sectionTabSwitchers.Name = "SectionTabSwitchers"
sectionTabSwitchers.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sectionTabSwitchers.BackgroundTransparency = 1
sectionTabSwitchers.BorderColor3 = Color3.fromRGB(0, 0, 0)
sectionTabSwitchers.BorderSizePixel = 0
sectionTabSwitchers.Size = UDim2.fromScale(1, 1)
local uIListLayout1 = Instance.new("UIListLayout")
uIListLayout1.Name = "UIListLayout"
uIListLayout1.Padding = UDim.new(0, 5)
uIListLayout1.HorizontalAlignment = Enum.HorizontalAlignment.Center
uIListLayout1.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout1.Parent = sectionTabSwitchers
local uIPadding1 = Instance.new("UIPadding")
uIPadding1.Name = "UIPadding"
uIPadding1.PaddingBottom = UDim.new(0, 15)
uIPadding1.Parent = sectionTabSwitchers
sectionTabSwitchers.Parent = tabGroup
tabGroup.Parent = tabSwitchersScrollingFrame
function SectionFunctions:Tab(Settings)
local TabFunctions = {Settings = Settings}
local tabContext = { name = Settings.Name, selectFunc = nil, scrollFrame = nil }
local tabSwitcher = Instance.new("TextButton")
tabSwitcher.Name = "TabSwitcher"
tabSwitcher.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
tabSwitcher.Text = ""
tabSwitcher.TextColor3 = Color3.fromRGB(0, 0, 0)
tabSwitcher.TextSize = 14
tabSwitcher.AutoButtonColor = false
tabSwitcher.AnchorPoint = Vector2.new(0.5, 0)
tabSwitcher.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
tabSwitcher.BackgroundTransparency = 1
tabSwitcher.BorderColor3 = Color3.fromRGB(0, 0, 0)
tabSwitcher.BorderSizePixel = 0
tabSwitcher.Position = UDim2.fromScale(0.5, 0)
tabSwitcher.Size = UDim2.new(1, -21, 0, 40)
tabIndex += 1
tabSwitcher.LayoutOrder = tabIndex
local tabSwitcherUICorner = Instance.new("UICorner")
tabSwitcherUICorner.Name = "TabSwitcherUICorner"
tabSwitcherUICorner.Parent = tabSwitcher
local tabSwitcherUIStroke = Instance.new("UIStroke")
tabSwitcherUIStroke.Name = "TabSwitcherUIStroke"
tabSwitcherUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
tabSwitcherUIStroke.Color = Color3.fromRGB(255, 255, 255)
tabSwitcherUIStroke.Transparency = 1
tabSwitcherUIStroke.Parent = tabSwitcher
local tabSwitcherUIListLayout = Instance.new("UIListLayout")
tabSwitcherUIListLayout.Name = "TabSwitcherUIListLayout"
tabSwitcherUIListLayout.Padding = UDim.new(0, 9)
tabSwitcherUIListLayout.FillDirection = Enum.FillDirection.Horizontal
tabSwitcherUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabSwitcherUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabSwitcherUIListLayout.Parent = tabSwitcher
local tabImage
local tabIcon = Settings.Icon or Settings.Image
if tabIcon then
tabImage = Instance.new("ImageLabel")
tabImage.Name = "TabImage"
tabImage.ImageTransparency = 0.5
tabImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
tabImage.BackgroundTransparency = 1
tabImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
tabImage.BorderSizePixel = 0
tabImage.Size = UDim2.fromOffset(18, 18)
tabImage.Visible = false
tabImage.Parent = tabSwitcher
setTabIcon(tabImage, tabIcon)
ThemeEditor.bind(appearance, tabImage, "icon")
end
local tabSwitcherName = Instance.new("TextLabel")
tabSwitcherName.Name = "TabSwitcherName"
tabSwitcherName.FontFace = Font.new(
assets.interFont,
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
tabSwitcherName.Text = Settings.Name
tabSwitcherName.RichText = true
tabSwitcherName.TextColor3 = Color3.fromRGB(255, 255, 255)
tabSwitcherName.TextSize = 14
tabSwitcherName.TextTransparency = 0.24
tabSwitcherName.TextTruncate = Enum.TextTruncate.AtEnd
tabSwitcherName.TextXAlignment = Enum.TextXAlignment.Left
tabSwitcherName.TextYAlignment = Enum.TextYAlignment.Top
tabSwitcherName.AutomaticSize = Enum.AutomaticSize.Y
tabSwitcherName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
tabSwitcherName.BackgroundTransparency = 1
tabSwitcherName.BorderColor3 = Color3.fromRGB(0, 0, 0)
tabSwitcherName.BorderSizePixel = 0
tabSwitcherName.Size = UDim2.new(1, tabImage and -28 or 0, 0, 0)
tabSwitcherName.Parent = tabSwitcher
tabSwitcherName.LayoutOrder = 1
local tabSwitcherUIPadding = Instance.new("UIPadding")
tabSwitcherUIPadding.Name = "TabSwitcherUIPadding"
tabSwitcherUIPadding.PaddingLeft = UDim.new(0, 13)
tabSwitcherUIPadding.PaddingRight = UDim.new(0, 10)
tabSwitcherUIPadding.PaddingTop = UDim.new(0, 1)
tabSwitcherUIPadding.Parent = tabSwitcher
tabSwitcher.Parent = sectionTabSwitchers
ThemeEditor.bind(appearance, tabSwitcher, "navigation")
tabSwitcher.MouseEnter:Connect(UIThread.callback(function()
if appearance.activeTab ~= tabSwitcher then
ThemeEditor.animate(appearance, tabSwitcher, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {BackgroundTransparency = 0.52})
end
end))
tabSwitcher.MouseLeave:Connect(UIThread.callback(function()
if appearance.activeTab ~= tabSwitcher then
ThemeEditor.animate(appearance, tabSwitcher, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {BackgroundTransparency = 1})
end
end))
local elements1 = Instance.new("Frame")
elements1.Name = "Elements"
elements1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
elements1.BackgroundTransparency = 1
elements1.BorderColor3 = Color3.fromRGB(0, 0, 0)
elements1.BorderSizePixel = 0
elements1.Position = UDim2.fromOffset(0, 63)
elements1.Size = UDim2.new(1, 0, 1, -63)
elements1.ClipsDescendants = true
elements1.Visible = false
local elementsUIPadding = Instance.new("UIPadding")
elementsUIPadding.Name = "ElementsUIPadding"
elementsUIPadding.PaddingRight = UDim.new(0, 5)
elementsUIPadding.PaddingTop = UDim.new(0, 10)
elementsUIPadding.PaddingBottom = UDim.new(0, 10)
elementsUIPadding.Parent = elements1
local elementsScrolling = Instance.new("ScrollingFrame")
elementsScrolling.Name = "ElementsScrolling"
elementsScrolling.AutomaticCanvasSize = Enum.AutomaticSize.Y
elementsScrolling.BottomImage = ""
elementsScrolling.CanvasSize = UDim2.new()
elementsScrolling.ScrollBarImageTransparency = 0.5
elementsScrolling.ScrollBarThickness = 1
elementsScrolling.TopImage = ""
elementsScrolling.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
elementsScrolling.BackgroundTransparency = 1
elementsScrolling.BorderColor3 = Color3.fromRGB(0, 0, 0)
elementsScrolling.BorderSizePixel = 0
elementsScrolling.Size = UDim2.fromScale(1, 1)
elementsScrolling.ClipsDescendants = false
local elementsScrollingUIPadding = Instance.new("UIPadding")
elementsScrollingUIPadding.Name = "ElementsScrollingUIPadding"
elementsScrollingUIPadding.PaddingBottom = UDim.new(0, 5)
elementsScrollingUIPadding.PaddingLeft = UDim.new(0, 11)
elementsScrollingUIPadding.PaddingRight = UDim.new(0, 3)
elementsScrollingUIPadding.PaddingTop = UDim.new(0, 5)
elementsScrollingUIPadding.Parent = elementsScrolling
local elementsScrollingUIListLayout = Instance.new("UIListLayout")
elementsScrollingUIListLayout.Name = "ElementsScrollingUIListLayout"
elementsScrollingUIListLayout.Padding = UDim.new(0, 15)
elementsScrollingUIListLayout.FillDirection = Enum.FillDirection.Vertical
elementsScrollingUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
elementsScrollingUIListLayout.Parent = elementsScrolling
local center = Instance.new("Frame")
center.Name = "Center"
center.AutomaticSize = Enum.AutomaticSize.Y
center.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
center.BackgroundTransparency = 1
center.BorderColor3 = Color3.fromRGB(0, 0, 0)
center.BorderSizePixel = 0
center.LayoutOrder = 0
center.Size = UDim2.new(1, 0, 0, 0)
center.Visible = false
local centerUIListLayout = Instance.new("UIListLayout")
centerUIListLayout.Name = "CenterUIListLayout"
centerUIListLayout.Padding = UDim.new(0, 15)
centerUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
centerUIListLayout.Parent = center
center.Parent = elementsScrolling
local sidesContainer = Instance.new("Frame")
sidesContainer.Name = "SidesContainer"
sidesContainer.AutomaticSize = Enum.AutomaticSize.Y
sidesContainer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
sidesContainer.BackgroundTransparency = 1
sidesContainer.BorderColor3 = Color3.fromRGB(0, 0, 0)
sidesContainer.BorderSizePixel = 0
sidesContainer.LayoutOrder = 1
sidesContainer.Size = UDim2.new(1, 0, 0, 0)
local sidesContainerUIListLayout = Instance.new("UIListLayout")
sidesContainerUIListLayout.Name = "SidesContainerUIListLayout"
sidesContainerUIListLayout.Padding = UDim.new(0, 10)
sidesContainerUIListLayout.FillDirection = Enum.FillDirection.Horizontal
sidesContainerUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidesContainerUIListLayout.Parent = sidesContainer
sidesContainer.Parent = elementsScrolling
local left = Instance.new("Frame")
left.Name = "Left"
left.AutomaticSize = Enum.AutomaticSize.Y
left.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
left.BackgroundTransparency = 1
left.BorderColor3 = Color3.fromRGB(0, 0, 0)
left.BorderSizePixel = 0
left.LayoutOrder = 0
left.Size = UDim2.new(0.5, -5, 0, 0)
local leftUIListLayout = Instance.new("UIListLayout")
leftUIListLayout.Name = "LeftUIListLayout"
leftUIListLayout.Padding = UDim.new(0, 15)
leftUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
leftUIListLayout.Parent = left
left.Parent = sidesContainer
local right = Instance.new("Frame")
right.Name = "Right"
right.AutomaticSize = Enum.AutomaticSize.Y
right.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
right.BackgroundTransparency = 1
right.BorderColor3 = Color3.fromRGB(0, 0, 0)
right.BorderSizePixel = 0
right.LayoutOrder = 1
right.Size = UDim2.new(0.5, -5, 0, 0)
local rightUIListLayout = Instance.new("UIListLayout")
rightUIListLayout.Name = "RightUIListLayout"
rightUIListLayout.Padding = UDim.new(0, 15)
rightUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
rightUIListLayout.Parent = right
right.Parent = sidesContainer
local bottom = Instance.new("Frame")
bottom.Name = "Bottom"
bottom.AutomaticSize = Enum.AutomaticSize.Y
bottom.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
bottom.BackgroundTransparency = 1
bottom.BorderColor3 = Color3.fromRGB(0, 0, 0)
bottom.BorderSizePixel = 0
bottom.LayoutOrder = 2
bottom.Size = UDim2.new(1, 0, 0, 0)
bottom.Visible = false
local bottomUIListLayout = Instance.new("UIListLayout")
bottomUIListLayout.Name = "BottomUIListLayout"
bottomUIListLayout.Padding = UDim.new(0, 15)
bottomUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
bottomUIListLayout.Parent = bottom
bottom.Parent = elementsScrolling
elementsScrolling.Parent = elements1
tabContext.scrollFrame = elementsScrolling
function TabFunctions:Section(Settings, parentSection)
Settings = Settings or {}
local SectionFunctions = { Settings = Settings }
local sectionTitle = tostring(Settings.Name or Settings.Title or "Section")
local sectionOuter = Instance.new("Frame")
sectionOuter.Name = "Section"
sectionOuter.AutomaticSize = Enum.AutomaticSize.Y
sectionOuter.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sectionOuter.BackgroundTransparency = 0.98
sectionOuter.BorderColor3 = Color3.fromRGB(0, 0, 0)
sectionOuter.BorderSizePixel = 0
sectionOuter.Position = UDim2.fromScale(0, 6.78e-08)
sectionOuter.Size = UDim2.fromScale(1, 0)
sectionOuter.ClipsDescendants = true
ThemeEditor.bind(appearance, sectionOuter, "panel")
if parentSection then
sectionOuter.Parent = parentSection.content
elseif Settings.Side == "Left" then
sectionOuter.Parent = left
elseif Settings.Side == "Right" then
sectionOuter.Parent = right
elseif Settings.Side == "Center" then
center.Visible = true
sectionOuter.Parent = center
elseif Settings.Side == "Bottom" then
bottom.Visible = true
sectionOuter.Parent = bottom
else
sectionOuter.Parent = left
end
local sectionUICorner = Instance.new("UICorner")
sectionUICorner.Name = "SectionUICorner"
sectionUICorner.Parent = sectionOuter
sectionUICorner.CornerRadius = UDim.new(0, 12)
local sectionUIStroke = Instance.new("UIStroke")
sectionUIStroke.Name = "SectionUIStroke"
sectionUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
sectionUIStroke.Color = Color3.fromRGB(255, 255, 255)
sectionUIStroke.Transparency = 0.95
sectionUIStroke.Parent = sectionOuter
sectionUIStroke.Transparency = 0.21
ThemeEditor.bind(appearance, sectionUIStroke, "line")
local sectionOuterLayout = Instance.new("UIListLayout")
sectionOuterLayout.Name = "SectionUIListLayout"
sectionOuterLayout.Padding = UDim.new(0, 10)
sectionOuterLayout.SortOrder = Enum.SortOrder.LayoutOrder
sectionOuterLayout.Parent = sectionOuter
local sectionUIPadding = Instance.new("UIPadding")
sectionUIPadding.Name = "SectionUIPadding"
sectionUIPadding.PaddingBottom = UDim.new(0, 14)
sectionUIPadding.PaddingLeft = UDim.new(0, 13)
sectionUIPadding.PaddingRight = UDim.new(0, 13)
sectionUIPadding.PaddingTop = UDim.new(0, 14)
sectionUIPadding.Parent = sectionOuter
local section = sectionOuter
local collapsed = false
local revealForSearch = nil
if Settings.Collapsible then
local sectionHeader = Instance.new("TextButton")
sectionHeader.Name = "SectionHeader"
sectionHeader.Text = ""
sectionHeader.AutoButtonColor = false
sectionHeader.BackgroundTransparency = 1
sectionHeader.BorderSizePixel = 0
sectionHeader.Size = UDim2.new(1, 0, 0, 24)
sectionHeader.LayoutOrder = -1
sectionHeader.Parent = sectionOuter
local sectionHeaderTitle = Instance.new("TextLabel")
sectionHeaderTitle.Name = "SectionHeaderTitle"
sectionHeaderTitle.FontFace = Font.new(assets.interFont, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
sectionHeaderTitle.Text = sectionTitle
sectionHeaderTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
sectionHeaderTitle.TextSize = 14
sectionHeaderTitle.TextTransparency = 0.04
sectionHeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
sectionHeaderTitle.BackgroundTransparency = 1
sectionHeaderTitle.BorderSizePixel = 0
sectionHeaderTitle.Size = UDim2.new(1, -28, 1, 0)
sectionHeaderTitle.Parent = sectionHeader
local sectionArrow = Instance.new("TextLabel")
sectionArrow.Name = "SectionArrow"
sectionArrow.FontFace = Font.new(assets.interFont, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
sectionArrow.Text = ">"
sectionArrow.TextColor3 = Color3.fromRGB(255, 255, 255)
sectionArrow.TextSize = 16
sectionArrow.TextTransparency = 0.35
sectionArrow.TextXAlignment = Enum.TextXAlignment.Right
sectionArrow.BackgroundTransparency = 1
sectionArrow.BorderSizePixel = 0
sectionArrow.Position = UDim2.new(1, -18, 0, 0)
sectionArrow.Size = UDim2.fromOffset(18, 24)
sectionArrow.Parent = sectionHeader
ThemeEditor.motion(appearance, sectionHeader, sectionHeader, nil, true)
section = Instance.new("Frame")
section.Name = "SectionContent"
section.AutomaticSize = Enum.AutomaticSize.Y
section.BackgroundTransparency = 1
section.BorderSizePixel = 0
section.Size = UDim2.new(1, 0, 0, 0)
section.LayoutOrder = 0
section.Parent = sectionOuter
local sectionContentLayout = Instance.new("UIListLayout")
sectionContentLayout.Name = "SectionContentLayout"
sectionContentLayout.Padding = UDim.new(0, 10)
sectionContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
sectionContentLayout.Parent = section
local function applyCollapsed(state, animated)
collapsed = state == true
section.Visible = not collapsed
local rotation = collapsed and 0 or 90
if animated then
Tween(sectionArrow, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Rotation = rotation,
}):Play()
else
sectionArrow.Rotation = rotation
end
if not collapsed and type(Settings.OnExpand) == "function" then Settings.OnExpand() end
end
sectionHeader.MouseEnter:Connect(UIThread.callback(function()
sectionHeaderTitle.TextTransparency = 0
sectionArrow.TextTransparency = 0.15
end))
sectionHeader.MouseLeave:Connect(UIThread.callback(function()
sectionHeaderTitle.TextTransparency = 0.04
sectionArrow.TextTransparency = 0.35
end))
sectionHeader.MouseButton1Click:Connect(UIThread.callback(function()
applyCollapsed(not collapsed, true)
end))
function SectionFunctions:SetCollapsed(state)
applyCollapsed(state, true)
end
function SectionFunctions:GetCollapsed()
return collapsed
end
function SectionFunctions:UpdateName(name)
sectionTitle = tostring(name or "Section")
sectionHeaderTitle.Text = sectionTitle
end
revealForSearch = function()
local wasCollapsed = collapsed
if wasCollapsed then applyCollapsed(false, false) end
return wasCollapsed
end
applyCollapsed(Settings.Collapsed == true, false)
end
if Settings.ThemePreview then ThemeEditor.createSample(appearance, section) end
local function revealSection()
local ancestor = parentSection and parentSection.reveal and parentSection.reveal() or false
local own = revealForSearch and revealForSearch() or false
return ancestor or own
end
function SectionFunctions:Section(childSettings)
return TabFunctions:Section(childSettings, {content = section, reveal = revealSection})
end
local function registerElement(name, element)
if not name or name == "" then return end
table.insert(searchRegistry, {
name = tostring(name),
tabName = tabContext.name,
element = element,
tabSelectFunc = function() if tabContext.selectFunc then tabContext.selectFunc() end end,
scrollFrame = tabContext.scrollFrame,
revealFunc = revealSection,
})
end
if Settings.Collapsible then
registerElement(sectionTitle, sectionOuter)
end
function SectionFunctions:PriorityRow(Settings)
local row = Instance.new("Frame")
row.Name = "PriorityRow"
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.Size = UDim2.new(1, 0, 0, 44)
row.Parent = section
local label = Instance.new("TextLabel")
label.BackgroundTransparency = 1
label.FontFace = Font.new(assets.interFont, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
label.TextSize = 13
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextWrapped = true
label.TextXAlignment = Enum.TextXAlignment.Left
label.Position = UDim2.fromOffset(10, 0)
label.Size = UDim2.new(1, -100, 1, 0)
label.Text = Settings.Name
label.Parent = row
ThemeEditor.bind(appearance, label, "text")
local buttons = {}
for index, text in ipairs({"↑", "↓"}) do
local direction = index
local button = Instance.new("TextButton")
button.Name = index == 1 and "MoveUp" or "MoveDown"
button.BackgroundTransparency = 1
button.BorderSizePixel = 0
button.FontFace = Font.new(assets.interFont)
button.TextSize = 18
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Text = text
button.Position = UDim2.new(1, index == 1 and -84 or -42, 0, 0)
button.Size = UDim2.fromOffset(42, 44)
button.Parent = row
ThemeEditor.bind(appearance, button, "text")
button.Activated:Connect(UIThread.callback(function()
if not button.Active then return end
local callback = direction == 1 and Settings.Up or Settings.Down
if callback then callback() end
end))
buttons[index] = button
end
local control = {}
function control:UpdateName(name) label.Text = name end
function control:UpdateBounds(up, down)
for index, enabled in ipairs({up, down}) do
buttons[index].Active = enabled == true
buttons[index].TextTransparency = enabled and 0.1 or 0.75
end
end
function control:SetVisibility(visible) row.Visible = visible end
registerElement(Settings.Name, row)
return control
end
function SectionFunctions:Button(Settings, Flag)
local ButtonFunctions = {Settings = Settings}
local button = Instance.new("Frame")
button.Name = "Button"
button.AutomaticSize = Enum.AutomaticSize.Y
button.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
button.BackgroundTransparency = 1
button.BorderColor3 = Color3.fromRGB(0, 0, 0)
button.BorderSizePixel = 0
button.Size = UDim2.new(1, 0, 0, 38)
button.Parent = section
local buttonInteract = Instance.new("TextButton")
buttonInteract.Name = "ButtonInteract"
buttonInteract.FontFace = Font.new(assets.interFont)
buttonInteract.RichText = true
buttonInteract.TextColor3 = Color3.fromRGB(255, 255, 255)
buttonInteract.TextSize = 13
buttonInteract.TextTransparency = 0.10
buttonInteract.TextTruncate = Enum.TextTruncate.AtEnd
buttonInteract.TextXAlignment = Enum.TextXAlignment.Left
buttonInteract.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
buttonInteract.BackgroundTransparency = 1
buttonInteract.BorderColor3 = Color3.fromRGB(0, 0, 0)
buttonInteract.BorderSizePixel = 0
buttonInteract.Size = UDim2.fromScale(1, 1)
do
local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 34)
padding.Parent = buttonInteract
end
buttonInteract.Parent = button
buttonInteract.Text = ButtonFunctions.Settings.Name
local buttonImage = Instance.new("ImageLabel")
buttonImage.Name = "ButtonImage"
buttonImage.Image = assets.buttonImage
buttonImage.ImageTransparency = 0.22
buttonImage.AnchorPoint = Vector2.new(1, 0.5)
buttonImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
buttonImage.BackgroundTransparency = 1
buttonImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
buttonImage.BorderSizePixel = 0
buttonImage.Position = UDim2.new(1, -12, 0.5, 0)
buttonImage.Size = UDim2.fromOffset(15, 15)
buttonImage.Parent = button
do
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = button
local outline = Instance.new("UIStroke")
outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
outline.Transparency = 0.24
outline.Parent = button
end
ThemeEditor.bind(appearance, buttonImage, "icon")
ThemeEditor.motion(appearance, buttonInteract, button, "action", true)
local function Callback()
if ButtonFunctions.Settings.Callback then
ButtonFunctions.Settings.Callback()
end
end
buttonInteract.MouseButton1Click:Connect(UIThread.callback(Callback))
function ButtonFunctions:UpdateName(Name)
buttonInteract.Text = Name
end
function ButtonFunctions:SetVisibility(State)
button.Visible = State
end
registerElement(Settings.Name, button)
if Flag then
MacLib.Options[Flag] = ButtonFunctions
end
return ButtonFunctions
end
local function bindElementDescription(element, settings)
local description, padding
local function update(text)
text = type(text) == "string" and text or ""
settings.Description = text
local visible = text:find("%S") ~= nil
if visible and not description then
local row = Instance.new("Frame")
row.Name = "ControlRow"
row.BackgroundTransparency = 1
row.BorderSizePixel = 0
row.Size = UDim2.new(1, 0, 0, 38)
row.AutomaticSize = Enum.AutomaticSize.Y
row.LayoutOrder = 0
for _, child in ipairs(element:GetChildren()) do
if child:IsA("GuiObject") then
child.Parent = row
if child.Name == "ToggleName" or child.Name == "SliderName" then
child.AnchorPoint = Vector2.new(0, 0)
child.Position = UDim2.fromOffset(0, 11)
elseif child.Name == "Toggle" then
child.Position = UDim2.new(1, 0, 0, 19)
elseif child.Name == "SliderElements" then
child.Size = UDim2.new(1, 0, 0, 38)
end
end
end
row.Parent = element
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Vertical
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = element
padding = Instance.new("UIPadding")
padding.Name = "DescriptionPadding"
padding.Parent = element
description = Instance.new("TextLabel")
description.Name = "ElementDescription"
description.BackgroundTransparency = 1
description.BorderSizePixel = 0
description.FontFace = Font.new(assets.interFont)
description.TextSize = 12
description.TextColor3 = Color3.fromRGB(155, 155, 155)
description.TextTransparency = 0.05
description.TextWrapped = true
description.TextXAlignment = Enum.TextXAlignment.Left
description.TextYAlignment = Enum.TextYAlignment.Top
description.AutomaticSize = Enum.AutomaticSize.Y
description.Size = UDim2.new(1, 0, 0, 0)
description.LayoutOrder = 1
description.Parent = element
end
if description then
description.Text = text
description.Visible = visible
padding.PaddingBottom = UDim.new(0, visible and 6 or 0)
end
end
update(settings.Description)
return update
end
function SectionFunctions:Toggle(Settings, Flag)
local ToggleFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Toggle" }
local toggle = Instance.new("Frame")
toggle.Name = "Toggle"
toggle.AutomaticSize = Enum.AutomaticSize.Y
toggle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
toggle.BackgroundTransparency = 1
toggle.BorderColor3 = Color3.fromRGB(0, 0, 0)
toggle.BorderSizePixel = 0
toggle.Size = UDim2.new(1, 0, 0, 38)
toggle.Parent = section
local toggleName = Instance.new("TextLabel")
toggleName.Name = "ToggleName"
toggleName.FontFace = Font.new(assets.interFont)
toggleName.Text = ToggleFunctions.Settings.Name
toggleName.RichText = true
toggleName.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleName.TextSize = 13
toggleName.TextTransparency = 0.12
toggleName.TextWrapped = true
toggleName.TextTruncate = Enum.TextTruncate.None
toggleName.TextXAlignment = Enum.TextXAlignment.Left
toggleName.TextYAlignment = Enum.TextYAlignment.Top
toggleName.AnchorPoint = Vector2.new(0, 0.5)
toggleName.AutomaticSize = Enum.AutomaticSize.Y
toggleName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
toggleName.BackgroundTransparency = 1
toggleName.BorderColor3 = Color3.fromRGB(0, 0, 0)
toggleName.BorderSizePixel = 0
toggleName.Position = UDim2.fromScale(0, 0.5)
toggleName.Size = UDim2.new(1, -50, 0, 0)
toggleName.Parent = toggle
local toggle1 = Instance.new("ImageButton")
toggle1.Name = "Toggle"
toggle1.Image = assets.toggleBackground
toggle1.ImageColor3 = Color3.fromRGB(87, 86, 86)
toggle1.AutoButtonColor = false
toggle1.AnchorPoint = Vector2.new(1, 0.5)
toggle1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
toggle1.BackgroundTransparency = 1
toggle1.BorderColor3 = Color3.fromRGB(0, 0, 0)
toggle1.BorderSizePixel = 0
toggle1.Position = UDim2.fromScale(1, 0.5)
toggle1.Size = UDim2.fromOffset(41, 21)
toggle1.ImageTransparency = 0.5
local toggleUIPadding = Instance.new("UIPadding")
toggleUIPadding.Name = "ToggleUIPadding"
toggleUIPadding.PaddingBottom = UDim.new(0, 1)
toggleUIPadding.PaddingLeft = UDim.new(0, -2)
toggleUIPadding.PaddingRight = UDim.new(0, 3)
toggleUIPadding.PaddingTop = UDim.new(0, 1)
toggleUIPadding.Parent = toggle1
local togglerHead = Instance.new("ImageLabel")
togglerHead.Name = "TogglerHead"
togglerHead.Image = assets.togglerHead
togglerHead.ImageColor3 = Color3.fromRGB(255, 255, 255)
togglerHead.AnchorPoint = Vector2.new(1, 0.5)
togglerHead.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
togglerHead.BackgroundTransparency = 1
togglerHead.BorderColor3 = Color3.fromRGB(0, 0, 0)
togglerHead.BorderSizePixel = 0
togglerHead.Position = UDim2.fromScale(0.5, 0.5)
togglerHead.Size = UDim2.fromOffset(15, 15)
togglerHead.ZIndex = 2
togglerHead.Parent = toggle1
togglerHead.ImageTransparency = 0.8
toggle1.Parent = toggle
do
local outline = Instance.new("UIStroke")
outline.Name = "ToggleOutline"
outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
outline.Transparency = 1
outline.Parent = toggle1
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0.5, 0)
corner.Parent = toggle1
end
local toggle1Transparency = {Enabled = 0, Disabled = 0.07}
local togglerHeadTransparency = {Enabled = 0, Disabled = 0.16}
local TweenSettings = {
Info = TweenInfo.new(0.15, Enum.EasingStyle.Quad),
EnabledPosition = UDim2.new(1, 0, 0.5, 0),
DisabledPosition = UDim2.new(0, 18, 0.5, 0),
}
local togglebool = ToggleFunctions.Settings.Default
local function NewState(State, callback)
local transparencyValues = State and {toggle1Transparency.Enabled, togglerHeadTransparency.Enabled}
or {toggle1Transparency.Disabled, togglerHeadTransparency.Disabled}
local position = State and TweenSettings.EnabledPosition or TweenSettings.DisabledPosition
ThemeEditor.animate(appearance, toggle1, TweenSettings.Info, {
ImageTransparency = transparencyValues[1],
})
ThemeEditor.animate(appearance, togglerHead, TweenSettings.Info, {
ImageTransparency = transparencyValues[2],
Position = position,
})
ToggleFunctions.State = State
toggle1:SetAttribute("MacLibEnabled", State == true)
ThemeEditor.style(appearance, toggle1, "toggle")
if callback then
callback(togglebool)
end
end
NewState(togglebool)
ThemeEditor.motion(appearance, toggle1, toggle1, "toggle", true)
local function Toggle()
togglebool = not togglebool
NewState(togglebool, ToggleFunctions.Settings.Callback)
end
toggle1.MouseButton1Click:Connect(UIThread.callback(Toggle))
function ToggleFunctions:Toggle()
Toggle()
end
function ToggleFunctions:UpdateState(State)
togglebool = State
NewState(togglebool, ToggleFunctions.Settings.Callback)
end
function ToggleFunctions:GetState()
return togglebool
end
function ToggleFunctions:UpdateName(Name)
toggleName.Text = Name
end
function ToggleFunctions:SetVisibility(State)
toggle.Visible = State
end
local updateDescription = bindElementDescription(toggle, ToggleFunctions.Settings)
function ToggleFunctions:UpdateDescription(text) updateDescription(text) end
registerElement(Settings.Name, toggle)
if Flag then
MacLib.Options[Flag] = ToggleFunctions
end
return ToggleFunctions
end
function SectionFunctions:Slider(Settings, Flag)
Settings.Minimum = Settings.Minimum or Settings.Min
Settings.Maximum = Settings.Maximum or Settings.Max
local SliderFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Slider" }
local slider = Instance.new("Frame")
slider.Name = "Slider"
slider.AutomaticSize = Enum.AutomaticSize.Y
slider.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
slider.BackgroundTransparency = 1
slider.BorderColor3 = Color3.fromRGB(0, 0, 0)
slider.BorderSizePixel = 0
slider.Size = UDim2.new(1, 0, 0, 38)
slider.Parent = section
local sliderName = Instance.new("TextLabel")
sliderName.Name = "SliderName"
sliderName.FontFace = Font.new(assets.interFont)
sliderName.Text = SliderFunctions.Settings.Name
sliderName.RichText = true
sliderName.TextColor3 = Color3.fromRGB(255, 255, 255)
sliderName.TextSize = 13
sliderName.TextTransparency = 0.12
sliderName.TextWrapped = true
sliderName.TextXAlignment = Enum.TextXAlignment.Left
sliderName.TextYAlignment = Enum.TextYAlignment.Top
sliderName.AnchorPoint = Vector2.new(0, 0.5)
sliderName.AutomaticSize = Enum.AutomaticSize.Y
sliderName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderName.BackgroundTransparency = 1
sliderName.BorderColor3 = Color3.fromRGB(0, 0, 0)
sliderName.BorderSizePixel = 0
sliderName.Position = UDim2.fromScale(0, 0.5)
sliderName.Size = UDim2.new(0.45, 0, 0, 0)
sliderName.Parent = slider
local sliderElements = Instance.new("Frame")
sliderElements.Name = "SliderElements"
sliderElements.AnchorPoint = Vector2.new(1, 0)
sliderElements.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderElements.BackgroundTransparency = 1
sliderElements.BorderColor3 = Color3.fromRGB(0, 0, 0)
sliderElements.BorderSizePixel = 0
sliderElements.Position = UDim2.fromScale(1, 0)
sliderElements.Size = UDim2.fromScale(1, 1)
local sliderValue = Instance.new("TextBox")
sliderValue.Name = "SliderValue"
sliderValue.FontFace = Font.new(assets.interFont)
sliderValue.TextColor3 = Color3.fromRGB(255, 255, 255)
sliderValue.TextSize = 12
sliderValue.TextTransparency = 0.1
sliderValue.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderValue.BackgroundTransparency = 0.95
sliderValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
sliderValue.BorderSizePixel = 0
sliderValue.LayoutOrder = 1
sliderValue.Position = UDim2.fromScale(-0.0789, 0.171)
sliderValue.Size = UDim2.fromOffset(41, 21)
sliderValue.ClipsDescendants = true
local sliderValueUICorner = Instance.new("UICorner")
sliderValueUICorner.Name = "SliderValueUICorner"
sliderValueUICorner.CornerRadius = UDim.new(0, 4)
sliderValueUICorner.Parent = sliderValue
local sliderValueUIStroke = Instance.new("UIStroke")
sliderValueUIStroke.Name = "SliderValueUIStroke"
sliderValueUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
sliderValueUIStroke.Color = Color3.fromRGB(255, 255, 255)
sliderValueUIStroke.Transparency = 0.9
sliderValueUIStroke.Parent = sliderValue
local sliderValueUIPadding = Instance.new("UIPadding")
sliderValueUIPadding.Name = "SliderValueUIPadding"
sliderValueUIPadding.PaddingLeft = UDim.new(0, 2)
sliderValueUIPadding.PaddingRight = UDim.new(0, 2)
sliderValueUIPadding.Parent = sliderValue
sliderValue.Parent = sliderElements
ThemeEditor.bind(appearance, sliderValue, "field")
local sliderElementsUIListLayout = Instance.new("UIListLayout")
sliderElementsUIListLayout.Name = "SliderElementsUIListLayout"
sliderElementsUIListLayout.Padding = UDim.new(0, 12)
sliderElementsUIListLayout.FillDirection = Enum.FillDirection.Horizontal
sliderElementsUIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
sliderElementsUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
sliderElementsUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
sliderElementsUIListLayout.Parent = sliderElements
local sliderBar = Instance.new("ImageLabel")
sliderBar.Name = "SliderBar"
sliderBar.Image = assets.sliderbar
sliderBar.ImageColor3 = Color3.fromRGB(87, 86, 86)
sliderBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderBar.BackgroundTransparency = 1
sliderBar.BorderColor3 = Color3.fromRGB(0, 0, 0)
sliderBar.BorderSizePixel = 0
sliderBar.Position = UDim2.fromScale(0.219, 0.457)
sliderBar.Size = UDim2.fromOffset(88, 5)
local fill = Instance.new("Frame")
fill.Name = "SliderFill"
fill.Size = UDim2.fromScale(0, 1)
fill.BorderSizePixel = 0
fill.Parent = sliderBar
ThemeEditor.bind(appearance, sliderBar, "track")
do
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = fill
end
ThemeEditor.bind(appearance, fill, "slider")
local sliderHead = Instance.new("ImageButton")
sliderHead.Name = "SliderHead"
sliderHead.Image = assets.sliderhead
sliderHead.AnchorPoint = Vector2.new(0.5, 0.5)
sliderHead.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderHead.BackgroundTransparency = 1
sliderHead.BorderColor3 = Color3.fromRGB(0, 0, 0)
sliderHead.BorderSizePixel = 0
sliderHead.Position = UDim2.fromScale(1, 0.5)
sliderHead.Size = UDim2.fromOffset(12, 12)
sliderHead.Parent = sliderBar
ThemeEditor.bind(appearance, sliderHead, "icon")
sliderBar.Parent = sliderElements
local sliderElementsUIPadding = Instance.new("UIPadding")
sliderElementsUIPadding.Name = "SliderElementsUIPadding"
sliderElementsUIPadding.PaddingTop = UDim.new(0, 3)
sliderElementsUIPadding.Parent = sliderElements
sliderElements.Parent = slider
local dragging = false
local DisplayMethods = {
Hundredths = function(sliderValue)
return string.format("%.2f", sliderValue)
end,
Tenths = function(sliderValue)
return string.format("%.1f", sliderValue)
end,
Round = function(sliderValue, precision)
if precision then
return string.format("%." .. precision .. "f", sliderValue)
else
return tostring(math.round(sliderValue))
end
end,
Degrees = function(sliderValue, precision)
local formattedValue = precision and string.format("%." .. precision .. "f", sliderValue) or tostring(sliderValue)
return formattedValue .. "°"
end,
Percent = function(sliderValue, precision)
local percentage = (sliderValue - SliderFunctions.Settings.Minimum) / (SliderFunctions.Settings.Maximum - SliderFunctions.Settings.Minimum) * 100
return precision and string.format("%." .. precision .. "f", percentage) .. "%" or tostring(math.round(percentage)) .. "%"
end,
Value = function(sliderValue, precision)
return precision and string.format("%." .. precision .. "f", sliderValue) or tostring(sliderValue)
end
}
local ValueDisplayMethod = DisplayMethods[SliderFunctions.Settings.DisplayMethod] or DisplayMethods.Value
local finalValue
local function SetValue(val, ignorecallback)
local posXScale
if typeof(val) == "Instance" then
local input = val
posXScale = math.clamp((input.Position.X - sliderBar.AbsolutePosition.X) / sliderBar.AbsoluteSize.X, 0, 1)
else
local value = val
posXScale = (value - SliderFunctions.Settings.Minimum) / (SliderFunctions.Settings.Maximum - SliderFunctions.Settings.Minimum)
end
local pos = UDim2.new(posXScale, 0, 0.5, 0)
sliderHead.Position = pos
fill.Size = UDim2.fromScale(math.clamp(posXScale, 0, 1), 1)
fill.Visible = posXScale > 0
finalValue = posXScale * (SliderFunctions.Settings.Maximum - SliderFunctions.Settings.Minimum) + SliderFunctions.Settings.Minimum
sliderValue.Text = (SliderFunctions.Settings.Prefix or "") .. ValueDisplayMethod(finalValue, SliderFunctions.Settings.Precision) .. (SliderFunctions.Settings.Suffix or "")
if not ignorecallback then
task.spawn(function()
if SliderFunctions.Settings.Callback then
SliderFunctions.Settings.Callback(finalValue)
end
end)
end
SliderFunctions.Value = finalValue
end
SetValue(SliderFunctions.Settings.Default, true)
sliderHead.InputBegan:Connect(UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
SetValue(input)
end
end))
sliderHead.InputEnded:Connect(UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = false
if SliderFunctions.Settings.onInputComplete then
SliderFunctions.Settings.onInputComplete(finalValue)
end
end
end))
sliderValue.FocusLost:Connect(UIThread.callback(function(enterPressed)
local inputText = sliderValue.Text
local value, isPercent = inputText:match("^(%-?%d+%.?%d*)(%%?)$")
if value then
value = tonumber(value)
isPercent = isPercent == "%"
if isPercent then
value = SliderFunctions.Settings.Minimum + (value / 100) * (SliderFunctions.Settings.Maximum - SliderFunctions.Settings.Minimum)
end
local newValue = math.clamp(value, SliderFunctions.Settings.Minimum, SliderFunctions.Settings.Maximum)
SetValue(newValue)
else
sliderValue.Text = ValueDisplayMethod(sliderValue)
end
if SliderFunctions.Settings.onInputComplete then
SliderFunctions.Settings.onInputComplete(finalValue)
end
end))
ConnectService(UserInputService.InputChanged, UIThread.callback(function(input)
if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
SetValue(input)
end
end))
local function updateSliderBarSize()
local padding = sliderElementsUIListLayout.Padding.Offset
local sliderValueWidth = sliderValue.AbsoluteSize.X
local sliderNameWidth = sliderName.AbsoluteSize.X
local totalWidth = sliderElements.AbsoluteSize.X
local newBarWidth = math.max(1, math.round((totalWidth - padding - sliderValueWidth - sliderNameWidth - 20) / baseUIScale.Scale))
if sliderBar.Size.X.Offset ~= newBarWidth then
sliderBar.Size = UDim2.new(sliderBar.Size.X.Scale, newBarWidth, sliderBar.Size.Y.Scale, sliderBar.Size.Y.Offset)
end
end
updateSliderBarSize()
sliderName:GetPropertyChangedSignal("AbsoluteSize"):Connect(UIThread.callback(updateSliderBarSize))
section:GetPropertyChangedSignal("AbsoluteSize"):Connect(UIThread.callback(updateSliderBarSize))
function SliderFunctions:UpdateName(Name)
sliderName.Text = Name
end
function SliderFunctions:SetVisibility(State)
slider.Visible = State
end
function SliderFunctions:UpdateValue(Value)
SetValue(tonumber(Value), true)
end
function SliderFunctions:GetValue()
return finalValue
end
local updateDescription = bindElementDescription(slider, SliderFunctions.Settings)
function SliderFunctions:UpdateDescription(text) updateDescription(text) end
registerElement(Settings.Name, slider)
if Flag then
MacLib.Options[Flag] = SliderFunctions
end
return SliderFunctions
end
function SectionFunctions:Input(Settings, Flag)
local InputFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Input" }
local input = Instance.new("Frame")
input.Name = "Input"
input.AutomaticSize = Enum.AutomaticSize.Y
input.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
input.BackgroundTransparency = 1
input.BorderColor3 = Color3.fromRGB(0, 0, 0)
input.BorderSizePixel = 0
input.Size = UDim2.new(1, 0, 0, 38)
input.Parent = section
local inputName = Instance.new("TextLabel")
inputName.Name = "InputName"
inputName.FontFace = Font.new(assets.interFont)
inputName.Text = InputFunctions.Settings.Name
inputName.RichText = true
inputName.TextColor3 = Color3.fromRGB(255, 255, 255)
inputName.TextSize = 13
inputName.TextTransparency = 0.12
inputName.TextTruncate = Enum.TextTruncate.AtEnd
inputName.TextXAlignment = Enum.TextXAlignment.Left
inputName.TextYAlignment = Enum.TextYAlignment.Top
inputName.AnchorPoint = Vector2.new(0, 0.5)
inputName.AutomaticSize = Enum.AutomaticSize.XY
inputName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputName.BackgroundTransparency = 1
inputName.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputName.BorderSizePixel = 0
inputName.Position = UDim2.fromScale(0, 0.5)
inputName.Parent = input
local inputBox = Instance.new("TextBox")
inputBox.Name = "InputBox"
inputBox.FontFace = Font.new(assets.interFont)
inputBox.Text = "Hello world!"
inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
inputBox.TextSize = 12
inputBox.TextTransparency = 0.1
inputBox.AnchorPoint = Vector2.new(1, 0.5)
inputBox.AutomaticSize = Enum.AutomaticSize.X
inputBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputBox.BackgroundTransparency = 0.95
inputBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputBox.BorderSizePixel = 0
inputBox.ClipsDescendants = true
inputBox.LayoutOrder = 1
inputBox.Position = UDim2.fromScale(1, 0.5)
inputBox.Size = UDim2.fromOffset(21, 21)
inputBox.TextXAlignment = Enum.TextXAlignment.Right
local inputBoxUICorner = Instance.new("UICorner")
inputBoxUICorner.Name = "InputBoxUICorner"
inputBoxUICorner.CornerRadius = UDim.new(0, 4)
inputBoxUICorner.Parent = inputBox
local inputBoxUIStroke = Instance.new("UIStroke")
inputBoxUIStroke.Name = "InputBoxUIStroke"
inputBoxUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
inputBoxUIStroke.Color = Color3.fromRGB(255, 255, 255)
inputBoxUIStroke.Transparency = 0.9
inputBoxUIStroke.Parent = inputBox
local inputBoxUIPadding = Instance.new("UIPadding")
inputBoxUIPadding.Name = "InputBoxUIPadding"
inputBoxUIPadding.PaddingLeft = UDim.new(0, 5)
inputBoxUIPadding.PaddingRight = UDim.new(0, 5)
inputBoxUIPadding.Parent = inputBox
local inputBoxUISizeConstraint = Instance.new("UISizeConstraint")
inputBoxUISizeConstraint.Name = "InputBoxUISizeConstraint"
inputBoxUISizeConstraint.Parent = inputBox
inputBox.Parent = input
ThemeEditor.bind(appearance, inputBox, "field")
local Input = input
local InputBox = inputBox
local InputName = inputName
local Constraint = inputBoxUISizeConstraint
local function applyCharacterLimit(value)
if InputFunctions.Settings.CharacterLimit then
return value:sub(1, InputFunctions.Settings.CharacterLimit)
end
return value
end
local CharacterSubs = {
All = function(value)
return applyCharacterLimit(value)
end,
Numeric = function(value)
local result = value:match("^%-?%d*$") and value or value:gsub("[^%d-]", ""):gsub("(%-)", function(match, pos)
return pos == 1 and match or ""
end)
return applyCharacterLimit(result)
end,
Alphabetic = function(value)
return applyCharacterLimit(value:gsub("[^a-zA-Z ]", ""))
end,
AlphaNumeric = function(value)
return applyCharacterLimit(value:gsub("[^a-zA-Z0-9]", ""))
end,
}
local AcceptedCharacters
if type(InputFunctions.Settings.AcceptedCharacters) == "function" then
AcceptedCharacters = InputFunctions.Settings.AcceptedCharacters
else
AcceptedCharacters = CharacterSubs[InputFunctions.Settings.AcceptedCharacters] or CharacterSubs.All
end
InputBox.AutomaticSize = Enum.AutomaticSize.X
local function checkSize()
local nameWidth = InputName.AbsoluteSize.X
local totalWidth = Input.AbsoluteSize.X
local maxWidth = (totalWidth - nameWidth - 20) / baseUIScale.Scale
Constraint.MaxSize = Vector2.new(maxWidth, 9e9)
end
checkSize()
InputName:GetPropertyChangedSignal("AbsoluteSize"):Connect(UIThread.callback(checkSize))
InputBox.FocusLost:Connect(UIThread.callback(function()
local inputText = InputBox.Text
local filteredText = AcceptedCharacters(inputText)
InputBox.Text = filteredText
task.spawn(function()
if InputFunctions.Settings.Callback then
InputFunctions.Settings.Callback(filteredText)
end
end)
end))
InputBox.Text = InputFunctions.Settings.Default or ""
InputBox.PlaceholderText = InputFunctions.Settings.Placeholder or ""
InputBox:GetPropertyChangedSignal("Text"):Connect(UIThread.callback(function()
InputBox.Text = AcceptedCharacters(InputBox.Text)
if InputFunctions.Settings.onChanged then
InputFunctions.Settings.onChanged(InputBox.Text)
end
InputFunctions.Text = InputBox.Text
end))
function InputFunctions:UpdateName(Name)
inputName.Text = Name
end
function InputFunctions:SetVisibility(State)
input.Visible = State
end
function InputFunctions:GetInput()
return InputBox.Text
end
function InputFunctions:UpdatePlaceholder(Placeholder)
inputBox.PlaceholderText = Placeholder
end
function InputFunctions:UpdateText(Text, ignoreCallback)
local filteredText = AcceptedCharacters(Text)
InputBox.Text = filteredText
InputFunctions.Text = filteredText
if ignoreCallback then return end
task.spawn(function()
if InputFunctions.Settings.Callback then
InputFunctions.Settings.Callback(filteredText)
end
end)
end
registerElement(Settings.Name, input)
if Flag then
MacLib.Options[Flag] = InputFunctions
end
return InputFunctions
end
function SectionFunctions:Keybind(Settings, Flag)
local KeybindFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Keybind" }
local keybind = Instance.new("Frame")
keybind.Name = "Keybind"
keybind.AutomaticSize = Enum.AutomaticSize.Y
keybind.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
keybind.BackgroundTransparency = 1
keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
keybind.BorderSizePixel = 0
keybind.Size = UDim2.new(1, 0, 0, 38)
keybind.Parent = section
local keybindName = Instance.new("TextLabel")
keybindName.Name = "KeybindName"
keybindName.FontFace = Font.new(assets.interFont)
keybindName.Text = KeybindFunctions.Settings.Name
keybindName.RichText = true
keybindName.TextColor3 = Color3.fromRGB(255, 255, 255)
keybindName.TextSize = 13
keybindName.TextTransparency = 0.12
keybindName.TextTruncate = Enum.TextTruncate.AtEnd
keybindName.TextXAlignment = Enum.TextXAlignment.Left
keybindName.TextYAlignment = Enum.TextYAlignment.Top
keybindName.AnchorPoint = Vector2.new(0, 0.5)
keybindName.AutomaticSize = Enum.AutomaticSize.XY
keybindName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
keybindName.BackgroundTransparency = 1
keybindName.BorderColor3 = Color3.fromRGB(0, 0, 0)
keybindName.BorderSizePixel = 0
keybindName.Position = UDim2.fromScale(0, 0.5)
keybindName.Parent = keybind
local binderBox = Instance.new("TextBox")
binderBox.Name = "BinderBox"
binderBox.CursorPosition = -1
binderBox.FontFace = Font.new(assets.interFont)
binderBox.PlaceholderText = "..."
binderBox.Text = ""
binderBox.TextColor3 = Color3.fromRGB(255, 255, 255)
binderBox.TextSize = 12
binderBox.TextTransparency = 0.1
binderBox.AnchorPoint = Vector2.new(1, 0.5)
binderBox.AutomaticSize = Enum.AutomaticSize.X
binderBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
binderBox.BackgroundTransparency = 0.95
binderBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
binderBox.BorderSizePixel = 0
binderBox.ClipsDescendants = true
binderBox.LayoutOrder = 1
binderBox.Position = UDim2.fromScale(1, 0.5)
binderBox.Size = UDim2.fromOffset(21, 21)
local binderBoxUICorner = Instance.new("UICorner")
binderBoxUICorner.Name = "BinderBoxUICorner"
binderBoxUICorner.CornerRadius = UDim.new(0, 4)
binderBoxUICorner.Parent = binderBox
local binderBoxUIStroke = Instance.new("UIStroke")
binderBoxUIStroke.Name = "BinderBoxUIStroke"
binderBoxUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
binderBoxUIStroke.Color = Color3.fromRGB(255, 255, 255)
binderBoxUIStroke.Transparency = 0.9
binderBoxUIStroke.Parent = binderBox
local binderBoxUIPadding = Instance.new("UIPadding")
binderBoxUIPadding.Name = "BinderBoxUIPadding"
binderBoxUIPadding.PaddingLeft = UDim.new(0, 5)
binderBoxUIPadding.PaddingRight = UDim.new(0, 5)
binderBoxUIPadding.Parent = binderBox
local binderBoxUISizeConstraint = Instance.new("UISizeConstraint")
binderBoxUISizeConstraint.Name = "BinderBoxUISizeConstraint"
binderBoxUISizeConstraint.Parent = binderBox
binderBox.Parent = keybind
ThemeEditor.bind(appearance, binderBox, "field")
local focused
local isBinding = false
local reset = false
local binded = KeybindFunctions.Settings.Default
local function resetFocusState()
focused = false
isBinding = false
binderBox:ReleaseFocus()
end
if binded then
binderBox.Text = binded.Name
end
binderBox.Focused:Connect(UIThread.callback(function()
focused = true
end))
binderBox.FocusLost:Connect(UIThread.callback(function()
focused = false
end))
ConnectService(UserInputService.InputBegan, UIThread.callback(function(inp)
if focused and not isBinding then
isBinding = true
local Event
Event = ConnectService(UserInputService.InputBegan, UIThread.callback(function(input)
if KeybindFunctions.Settings.Blacklist and (table.find(KeybindFunctions.KeybindFunctions.Settings.Blacklist, input.KeyCode) or table.find(KeybindFunctions.Settings.Blacklist, input.UserInputType)) then
binderBox:ReleaseFocus()
resetFocusState()
Event:Disconnect()
return
end
if input.UserInputType == Enum.UserInputType.Keyboard then
binded = input.KeyCode
binderBox.Text = input.KeyCode.Name
elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
binded = input.UserInputType
binderBox.Text = input.UserInputType.Name
end
if KeybindFunctions.Settings.onBinded then
KeybindFunctions.Settings.onBinded(binded)
end
reset = true
resetFocusState()
Event:Disconnect()
end))
else
if not reset and (inp.KeyCode == binded or inp.UserInputType == binded) then
if KeybindFunctions.Settings.Callback then
KeybindFunctions.Settings.Callback(binded)
end
if KeybindFunctions.Settings.onBindHeld then
KeybindFunctions.Settings.onBindHeld(true, binded)
end
else
reset = false
end
end
end))
ConnectService(UserInputService.InputEnded, UIThread.callback(function(inp)
if not focused and not isBinding then
if inp.KeyCode == binded or inp.UserInputType == binded then
if Settings.onBindHeld then
Settings.onBindHeld(false, binded)
end
end
end
end))
function KeybindFunctions:Bind(Key)
binded = Key
binderBox.Text = Key.Name
end
function KeybindFunctions:Unbind()
binded = nil
binderBox.Text = ""
end
function KeybindFunctions:GetBind()
return binded
end
function KeybindFunctions:UpdateName(Name)
keybindName = Name
end
function KeybindFunctions:SetVisibility(State)
keybind.Visible = State
end
registerElement(Settings.Name, keybind)
if Flag then
MacLib.Options[Flag] = KeybindFunctions
end
return KeybindFunctions
end
function SectionFunctions:Dropdown(Settings, Flag)
local DropdownFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Dropdown" }
local Selected = {}
local OptionObjs = {}
local dropped = false
local selectionRevision = 0
local materializeOptions, releaseOptions, materializing
local dropdown = Instance.new("Frame")
dropdown.Name = "Dropdown"
dropdown.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dropdown.BackgroundTransparency = 0.985
dropdown.BorderColor3 = Color3.fromRGB(0, 0, 0)
dropdown.BorderSizePixel = 0
dropdown.Size = UDim2.new(1, 0, 0, 38)
dropdown.Parent = section
dropdown.ClipsDescendants = true
dropdown.AutomaticSize = Enum.AutomaticSize.None
local dropdownUIPadding = Instance.new("UIPadding")
dropdownUIPadding.Name = "DropdownUIPadding"
dropdownUIPadding.PaddingLeft = UDim.new(0, 15)
dropdownUIPadding.PaddingRight = UDim.new(0, 15)
dropdownUIPadding.Parent = dropdown
local interact = Instance.new("TextButton")
interact.Name = "Interact"
interact.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
interact.Text = ""
interact.TextColor3 = Color3.fromRGB(0, 0, 0)
interact.TextSize = 14
interact.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
interact.BackgroundTransparency = 1
interact.BorderColor3 = Color3.fromRGB(0, 0, 0)
interact.BorderSizePixel = 0
interact.Size = UDim2.new(1, 0, 0, 38)
interact.Parent = dropdown
local dropdownName = Instance.new("TextLabel")
dropdownName.Name = "DropdownName"
dropdownName.FontFace = Font.new(assets.interFont)
dropdownName.Text = Settings.Default and (DropdownFunctions.Settings.Name .. " • " .. table.concat(Selected, ", ")) or (DropdownFunctions.Settings.Name .. "...")
dropdownName.RichText = true
dropdownName.TextColor3 = Color3.fromRGB(255, 255, 255)
dropdownName.TextSize = 13
dropdownName.TextTransparency = 0.12
dropdownName.TextWrapped = true
dropdownName.TextTruncate = Enum.TextTruncate.None
dropdownName.TextXAlignment = Enum.TextXAlignment.Left
dropdownName.AutomaticSize = Enum.AutomaticSize.Y
dropdownName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dropdownName.BackgroundTransparency = 1
dropdownName.BorderColor3 = Color3.fromRGB(0, 0, 0)
dropdownName.BorderSizePixel = 0
dropdownName.Size = UDim2.new(1, -20, 0, 0)
dropdownName.Parent = dropdown
local dropdownNamePadding = Instance.new("UIPadding")
dropdownNamePadding.PaddingTop = UDim.new(0, 12)
dropdownNamePadding.PaddingBottom = UDim.new(0, 12)
dropdownNamePadding.Parent = dropdownName
local dropdownUIStroke = Instance.new("UIStroke")
dropdownUIStroke.Name = "DropdownUIStroke"
dropdownUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
dropdownUIStroke.Color = Color3.fromRGB(255, 255, 255)
dropdownUIStroke.Transparency = 0.35
dropdownUIStroke.Parent = dropdown
local dropdownUICorner = Instance.new("UICorner")
dropdownUICorner.Name = "DropdownUICorner"
dropdownUICorner.CornerRadius = UDim.new(0, 8)
dropdownUICorner.Parent = dropdown
local dropdownImage = Instance.new("ImageLabel")
dropdownImage.Name = "DropdownImage"
dropdownImage.Image = assets.dropdown
dropdownImage.ImageTransparency = 0.5
dropdownImage.AnchorPoint = Vector2.new(1, 0)
dropdownImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dropdownImage.BackgroundTransparency = 1
dropdownImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
dropdownImage.BorderSizePixel = 0
dropdownImage.Position = UDim2.new(1, 0, 0, 12)
dropdownImage.Size = UDim2.fromOffset(14, 14)
dropdownImage.Parent = dropdown
ThemeEditor.bind(appearance, dropdownImage, "icon")
ThemeEditor.motion(appearance, interact, dropdown, "field", false)
local selectedPreview, previewedName
local function refreshPreview()
if not Settings.PreviewPalette or previewedName == Selected[1] then return end
previewedName = Selected[1]
if selectedPreview then selectedPreview:Destroy() end
local palette = previewedName and Settings.PreviewPalette(previewedName)
selectedPreview = palette and ThemeEditor.swatches(dropdown, palette) or nil
if selectedPreview then
selectedPreview.AnchorPoint = Vector2.new(1, 0)
selectedPreview.Position = UDim2.new(1, -22, 0, 11)
end
end
if Settings.PreviewPalette then
dropdownName.Size = UDim2.new(1, -72, 0, 0)
dropdownName.FontFace = Font.new(assets.interFont, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
refreshPreview()
end
local MIN_HEADER_H = 38
local MAX_LIST_H = Settings.PreviewPalette and 225 or 148
local function HEADER_H()
local labelH = dropdownName.AbsoluteSize.Y
return math.max(labelH > 0 and labelH or MIN_HEADER_H, MIN_HEADER_H)
end
local dropdownFrame = Instance.new("ScrollingFrame")
dropdownFrame.Name = "DropdownFrame"
dropdownFrame.Parent = dropdown
dropdownFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dropdownFrame.BackgroundTransparency = 1
dropdownFrame.BorderSizePixel = 0
dropdownFrame.ClipsDescendants = true
dropdownFrame.Position = UDim2.new(0, 0, 0, HEADER_H())
dropdownFrame.Size = UDim2.new(1, 0, 1, -HEADER_H())
dropdownFrame.Visible = false
dropdownFrame.Active = true
dropdownFrame.ZIndex = 2
dropdownFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
dropdownFrame.CanvasSize = UDim2.new()
dropdownFrame.ScrollBarThickness = 3
dropdownFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
dropdownFrame.ScrollBarImageTransparency = 0.6
dropdownFrame.TopImage = ""
dropdownFrame.BottomImage = ""
local function updateHeaderLayout()
local h = HEADER_H()
interact.Size = UDim2.new(1, 0, 0, h)
dropdownFrame.Position = UDim2.new(0, 0, 0, h)
dropdownFrame.Size = UDim2.new(1, 0, 1, -h)
if not dropped then
dropdown.Size = UDim2.new(1, 0, 0, h)
end
end
dropdownName:GetPropertyChangedSignal("AbsoluteSize"):Connect(UIThread.callback(updateHeaderLayout))
updateHeaderLayout()
local dropdownFrameUIPadding = Instance.new("UIPadding")
dropdownFrameUIPadding.Name = "DropdownFrameUIPadding"
dropdownFrameUIPadding.PaddingTop = UDim.new(0, 0)
dropdownFrameUIPadding.PaddingBottom = UDim.new(0, 10)
dropdownFrameUIPadding.Parent = dropdownFrame
local dropdownFrameUIListLayout = Instance.new("UIListLayout")
dropdownFrameUIListLayout.Name = "DropdownFrameUIListLayout"
dropdownFrameUIListLayout.Padding = UDim.new(0, 5)
dropdownFrameUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
dropdownFrameUIListLayout.Parent = dropdownFrame
local search = Instance.new("Frame")
search.Name = "Search"
search.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
search.BackgroundTransparency = 0.95
search.BorderColor3 = Color3.fromRGB(0, 0, 0)
search.BorderSizePixel = 0
search.LayoutOrder = -1
search.Size = UDim2.new(1, 0, 0, 30)
search.Parent = dropdownFrame
search.Visible = DropdownFunctions.Settings.Search
local sectionUICorner = Instance.new("UICorner")
sectionUICorner.Name = "SectionUICorner"
sectionUICorner.Parent = search
local searchIcon = Instance.new("ImageLabel")
searchIcon.Name = "SearchIcon"
searchIcon.Image = assets.searchIcon
searchIcon.ImageColor3 = Color3.fromRGB(180, 180, 180)
searchIcon.AnchorPoint = Vector2.new(0, 0.5)
searchIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
searchIcon.BackgroundTransparency = 1
searchIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
searchIcon.BorderSizePixel = 0
searchIcon.Position = UDim2.fromScale(0, 0.5)
searchIcon.Size = UDim2.fromOffset(12, 12)
searchIcon.Parent = search
local uIPadding = Instance.new("UIPadding")
uIPadding.Name = "UIPadding"
uIPadding.PaddingLeft = UDim.new(0, 15)
uIPadding.Parent = search
local searchBox = Instance.new("TextBox")
searchBox.Name = "SearchBox"
searchBox.CursorPosition = -1
searchBox.FontFace = Font.new(
assets.interFont,
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
searchBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
searchBox.PlaceholderText = "Search..."
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(200, 200, 200)
searchBox.TextSize = 14
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
searchBox.BackgroundTransparency = 1
searchBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
searchBox.BorderSizePixel = 0
searchBox.Size = UDim2.fromScale(1, 1)
local function CalculateDropdownSize()
local totalHeight = 0
local visibleCount = 0
local padding = dropdownFrameUIPadding.PaddingTop.Offset + dropdownFrameUIPadding.PaddingBottom.Offset
for _, v in pairs(dropdownFrame:GetChildren()) do
if not v:IsA("UIComponent") and v.Visible then
totalHeight += Settings.Lazy and v.Size.Y.Offset or v.AbsoluteSize.Y
visibleCount += 1
end
end
local spacing = dropdownFrameUIListLayout.Padding.Offset * math.max(visibleCount - 1, 0)
local listHeight = math.min(totalHeight + spacing + padding, MAX_LIST_H)
return HEADER_H() + listHeight
end
local function findOption()
local searchTerm = searchBox.Text:lower()
for name, v in pairs(OptionObjs) do
local optionText = tostring(name):lower()
local isVisible = optionText:find(searchTerm, 1, true) ~= nil
if v.Button and v.Button.Visible ~= isVisible then
v.Button.Visible = isVisible
end
end
dropdown.Size = UDim2.new(1, 0, 0, CalculateDropdownSize())
end
searchBox:GetPropertyChangedSignal("Text"):Connect(UIThread.callback(findOption))
local uIPadding1 = Instance.new("UIPadding")
uIPadding1.Name = "UIPadding"
uIPadding1.PaddingLeft = UDim.new(0, 23)
uIPadding1.Parent = searchBox
searchBox.Parent = search
ThemeEditor.bind(appearance, search, "field")
ThemeEditor.bind(appearance, searchBox, "text")
ThemeEditor.bind(appearance, searchIcon, "icon")
local tweensettings = {
duration = 0.2,
easingStyle = Enum.EasingStyle.Quint,
transparencyIn = 0.06,
transparencyOut = 0.29,
checkSizeIncrease = 12,
checkSizeDecrease = -10,
waitTime = 1
}
local function paintOption(option, selected)
if not option or not option.Button then return end
local checkmark, label = option.Checkmark, option.NameLabel
Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
Size = UDim2.new(checkmark.Size.X.Scale, selected and tweensettings.checkSizeIncrease or tweensettings.checkSizeDecrease,
checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
}):Play()
Tween(label, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
TextTransparency = selected and tweensettings.transparencyIn or tweensettings.transparencyOut
}):Play()
checkmark.TextTransparency = selected and 0 or 1
end
local function Toggle(optionName, State)
local option = OptionObjs[optionName]
if not option then return end
if State then
if Settings.Multi then
if not table.find(Selected, optionName) then table.insert(Selected, optionName) end
else
for name, other in pairs(OptionObjs) do
if name ~= optionName then paintOption(other, false) end
end
Selected = {optionName}
end
else
local index = table.find(Selected, optionName)
if index then table.remove(Selected, index) end
end
paintOption(option, State)
DropdownFunctions.Value = Settings.Multi and table.clone(Selected) or Selected[1]
dropdownName.Text = #Selected > 0 and (Settings.Name .. " • " .. table.concat(Selected, ", ")) or (Settings.Name .. "...")
refreshPreview()
end
local db = false
local function ToggleDropdown()
if db then return end
db = true
local isDropdownOpen = not dropped
if isDropdownOpen and materializeOptions then materializeOptions() end
local targetSize = isDropdownOpen and UDim2.new(1, 0, 0, CalculateDropdownSize()) or UDim2.new(1, 0, 0, HEADER_H())
local dropTween = Tween(dropdown, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
Size = targetSize
})
local iconTween = Tween(dropdownImage, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Rotation = isDropdownOpen and -90 or 0
})
local completed
completed = dropTween.Completed:Connect(UIThread.callback(function()
if completed then completed:Disconnect() end
if not isDropdownOpen then
dropdownFrame.Visible = false
if releaseOptions then releaseOptions() end
end
db = false
end))
dropped = isDropdownOpen
if isDropdownOpen then dropdownFrame.Visible = true end
dropTween:Play()
iconTween:Play()
end
interact.Activated:Connect(UIThread.callback(ToggleDropdown))
local function addOption(i, v, createRow)
local existing = OptionObjs[v]
if existing and (existing.Button or not createRow) then return end
if not existing then OptionObjs[v] = {Index = i} end
if Settings.Lazy and not dropped and not createRow and not materializing then return end
local option = Instance.new("TextButton")
option.Name = "Option"
option.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
option.Text = ""
option.TextColor3 = Color3.fromRGB(0, 0, 0)
option.TextSize = 14
option.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
option.BackgroundTransparency = 1
option.BorderColor3 = Color3.fromRGB(0, 0, 0)
option.BorderSizePixel = 0
option.Size = UDim2.new(1, 0, 0, 30)
option.LayoutOrder = i
do
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 6)
corner.Parent = option
end
ThemeEditor.motion(appearance, option, option, "option", false)
local optionUIPadding = Instance.new("UIPadding")
optionUIPadding.Name = "OptionUIPadding"
optionUIPadding.PaddingLeft = UDim.new(0, 15)
optionUIPadding.Parent = option
local optionName = Instance.new("TextLabel")
optionName.Name = "OptionName"
optionName.FontFace = Font.new(assets.interFont)
optionName.Text = v
optionName.RichText = true
optionName.TextColor3 = Color3.fromRGB(255, 255, 255)
optionName.TextSize = 13
optionName.TextTransparency = 0.29
optionName.TextTruncate = Enum.TextTruncate.AtEnd
optionName.TextXAlignment = Enum.TextXAlignment.Left
optionName.TextYAlignment = Enum.TextYAlignment.Top
optionName.AnchorPoint = Vector2.new(0, 0.5)
optionName.AutomaticSize = Enum.AutomaticSize.XY
optionName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
optionName.BackgroundTransparency = 1
optionName.BorderColor3 = Color3.fromRGB(0, 0, 0)
optionName.BorderSizePixel = 0
optionName.Position = UDim2.fromScale(1.3e-07, 0.5)
optionName.Parent = option
if Settings.PreviewPalette then
local palette = Settings.PreviewPalette(v)
if palette then
local strip = ThemeEditor.swatches(option, palette)
strip.LayoutOrder = 0
optionName.LayoutOrder = 1
optionName.AutomaticSize = Enum.AutomaticSize.Y
optionName.Size = UDim2.new(1, -84, 0, 0)
end
end
local optionUIListLayout = Instance.new("UIListLayout")
optionUIListLayout.Name = "OptionUIListLayout"
optionUIListLayout.Padding = UDim.new(0, 10)
optionUIListLayout.FillDirection = Enum.FillDirection.Horizontal
optionUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
optionUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
optionUIListLayout.Parent = option
local checkmark = Instance.new("TextLabel")
checkmark.Name = "Checkmark"
checkmark.FontFace = Font.new(assets.interFont)
checkmark.Text = "✓"
checkmark.TextColor3 = Color3.fromRGB(255, 255, 255)
checkmark.TextSize = 13
checkmark.TextTransparency = 1
checkmark.TextXAlignment = Enum.TextXAlignment.Left
checkmark.TextYAlignment = Enum.TextYAlignment.Top
checkmark.AnchorPoint = Vector2.new(0, 0.5)
checkmark.AutomaticSize = Enum.AutomaticSize.Y
checkmark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
checkmark.BackgroundTransparency = 1
checkmark.BorderColor3 = Color3.fromRGB(0, 0, 0)
checkmark.BorderSizePixel = 0
checkmark.LayoutOrder = -1
checkmark.Position = UDim2.fromScale(1.3e-07, 0.5)
checkmark.Size = UDim2.fromOffset(-10, 0)
checkmark.Parent = option
option.Visible = tostring(v):lower():find(searchBox.Text:lower(), 1, true) ~= nil
option.Parent = dropdownFrame
dropdownFrame.Parent = dropdown
OptionObjs[v] = {
Index = i,
Button = option,
NameLabel = optionName,
Checkmark = checkmark
}
Toggle(v, table.find(Selected, v) ~= nil)
local optionData = OptionObjs[v]
local option = optionData.Button
option.Activated:Connect(UIThread.callback(function()
if OptionObjs[v] ~= optionData then return end
local isSelected = table.find(Selected, v) and true or false
local newSelected = not isSelected
if DropdownFunctions.Settings.Required and not newSelected and #Selected <= 1 then
return
end
Toggle(v, newSelected)
selectionRevision = selectionRevision + 1
local revision, callback = selectionRevision, Settings.Callback
local result = Selected[1]
if Settings.Multi then
result = {}
for _, name in ipairs(Selected) do result[name] = true end
end
task.spawn(function()
if revision == selectionRevision and callback then callback(result) end
end)
end))
if dropped then
dropdown.Size = UDim2.new(1, 0, 0, CalculateDropdownSize())
end
end
materializeOptions = function()
if not Settings.Lazy then return end
materializing = true
local pending = {}
for name, data in pairs(OptionObjs) do
if not data.Button then pending[#pending + 1] = {name = name, index = data.Index} end
end
table.sort(pending, function(a, b) return a.index < b.index end)
local sliceAt = os.clock()
for _, data in ipairs(pending) do
local current = OptionObjs[data.name]
if current and not current.Button and current.Index == data.index then
addOption(data.index, data.name, true)
end
if type(task.wait) == "function" and os.clock() - sliceAt >= 0.006 then
task.wait()
sliceAt = os.clock()
if not dropdown.Parent then materializing = false; return end
end
end
local searchTerm = searchBox.Text:lower()
for name, data in pairs(OptionObjs) do
if data.Button then data.Button.Visible = tostring(name):lower():find(searchTerm, 1, true) ~= nil end
end
materializing = false
end
releaseOptions = function()
if not Settings.Lazy then return end
local pending, sliceAt = {}, os.clock()
for name, data in pairs(OptionObjs) do
if data.Button then pending[#pending + 1] = {name = name, data = data} end
end
for _, entry in ipairs(pending) do
if OptionObjs[entry.name] == entry.data then
entry.data.Button:Destroy()
OptionObjs[entry.name] = {Index = entry.data.Index}
end
if type(task.wait) == "function" and os.clock() - sliceAt >= 0.006 then
task.wait()
sliceAt = os.clock()
end
end
end
if DropdownFunctions.Settings.Options then
for i, v in pairs(DropdownFunctions.Settings.Options) do
addOption(i, v)
end
end
function DropdownFunctions:UpdateName(New)
dropdownName.Text = New
end
function DropdownFunctions:SetVisibility(State)
dropdown.Visible = State
end
function DropdownFunctions:UpdateSelection(newSelection, silent)
if newSelection == nil then return end
local selectedOptions, seen = {}, {}
local function add(value)
if type(value) == "number" then
for name, data in pairs(OptionObjs) do
if data.Index == value then value = name; break end
end
end
if OptionObjs[value] and not seen[value] then
selectedOptions[#selectedOptions + 1], seen[value] = value, true
end
end
if type(newSelection) == "table" then
for _, value in ipairs(newSelection) do add(value) end
for name, state in pairs(newSelection) do
if type(name) == "string" and state == true then add(name) end
end
else
add(newSelection)
end
if Settings.Required and #selectedOptions == 0 then
for _, name in ipairs(Selected) do add(name) end
if #selectedOptions == 0 then
local first, index
for name, data in pairs(OptionObjs) do
if not index or data.Index < index then first, index = name, data.Index end
end
if first then add(first) end
end
end
if not Settings.Multi and #selectedOptions > 1 then selectedOptions = {selectedOptions[1]} end
selectionRevision = selectionRevision + 1
for name in pairs(OptionObjs) do Toggle(name, false) end
for _, name in ipairs(selectedOptions) do Toggle(name, true) end
DropdownFunctions.Value = Settings.Multi and table.clone(Selected) or Selected[1]
dropdownName.Text = #Selected > 0 and (Settings.Name .. " • " .. table.concat(Selected, ", ")) or (Settings.Name .. "...")
refreshPreview()
if not silent and Settings.Callback then
if Settings.Multi then
local result = {}
for _, name in ipairs(Selected) do result[name] = true end
Settings.Callback(result)
else
Settings.Callback(Selected[1])
end
end
end
function DropdownFunctions:InsertOptions(newOptions)
if not newOptions then return end
local nextIndex = 0
for _, data in pairs(OptionObjs) do nextIndex = math.max(nextIndex, data.Index) end
for _, value in pairs(newOptions) do
if not OptionObjs[value] then
nextIndex = nextIndex + 1
addOption(nextIndex, value)
end
end
local options = {}
for name, data in pairs(OptionObjs) do options[#options + 1] = {name = name, index = data.Index} end
table.sort(options, function(a,b) return a.index < b.index end)
DropdownFunctions.Settings.Options = {}
for _, option in ipairs(options) do table.insert(DropdownFunctions.Settings.Options, option.name) end
end
function DropdownFunctions:ClearOptions()
selectionRevision = selectionRevision + 1
for _, optionData in pairs(OptionObjs) do
if optionData.Button then optionData.Button:Destroy() end
end
OptionObjs = {}
Selected = {}
DropdownFunctions.Settings.Options = {}
DropdownFunctions.Value = Settings.Multi and {} or nil
dropdownName.Text = Settings.Name .. "..."
refreshPreview()
if dropped then
dropdown.Size = UDim2.new(1, 0, 0, CalculateDropdownSize())
end
end
function DropdownFunctions:GetOptions()
local optionsStatus = {}
for option, data in pairs(OptionObjs) do
local isSelected = table.find(Selected, option) and true or false
optionsStatus[option] = isSelected
end
return optionsStatus
end
function DropdownFunctions:RemoveOptions(remove)
if not remove then return end
for _, optionName in ipairs(remove) do
local optionData = OptionObjs[optionName]
if optionData then
for i = #Selected, 1, -1 do
if Selected[i] == optionName then
table.remove(Selected, i)
end
end
if optionData.Button then optionData.Button:Destroy() end
OptionObjs[optionName] = nil
end
end
self:UpdateSelection(Selected, true)
if dropped then
dropdown.Size = UDim2.new(1, 0, 0, CalculateDropdownSize())
end
end
function DropdownFunctions:IsOption(optionName)
if not optionName then return end
return OptionObjs[optionName] ~= nil
end
function DropdownFunctions:IsOpen()
return dropped or Settings.Lazy == true and db
end
DropdownFunctions:UpdateSelection(Settings.Default or {}, true)
registerElement(Settings.Name, dropdown)
if Flag then
MacLib.Options[Flag] = DropdownFunctions
end
for key, method in pairs(DropdownFunctions) do
if type(method) == "function" then DropdownFunctions[key] = UIThread.callback(method) end
end
return DropdownFunctions
end
function SectionFunctions:Colorpicker(Settings, Flag)
local ColorpickerFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Colorpicker" }
local isAlpha = ColorpickerFunctions.Settings.Alpha and true or false
ColorpickerFunctions.Color = ColorpickerFunctions.Settings.Default
ColorpickerFunctions.Alpha = isAlpha and ColorpickerFunctions.Settings.Alpha
local colorpicker = Instance.new("Frame")
colorpicker.Name = "Colorpicker"
colorpicker.AutomaticSize = Enum.AutomaticSize.Y
colorpicker.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
colorpicker.BackgroundTransparency = 1
colorpicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
colorpicker.BorderSizePixel = 0
colorpicker.Size = UDim2.new(1, 0, 0, 38)
colorpicker.Parent = section
local colorpickerName = Instance.new("TextLabel")
colorpickerName.Name = "KeybindName"
colorpickerName.FontFace = Font.new(assets.interFont)
colorpickerName.Text = Settings.Name
colorpickerName.TextColor3 = Color3.fromRGB(255, 255, 255)
colorpickerName.TextSize = 13
colorpickerName.TextTransparency = 0.12
colorpickerName.RichText = true
colorpickerName.TextTruncate = Enum.TextTruncate.AtEnd
colorpickerName.TextXAlignment = Enum.TextXAlignment.Left
colorpickerName.TextYAlignment = Enum.TextYAlignment.Top
colorpickerName.AnchorPoint = Vector2.new(0, 0.5)
colorpickerName.AutomaticSize = Enum.AutomaticSize.XY
colorpickerName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
colorpickerName.BackgroundTransparency = 1
colorpickerName.BorderColor3 = Color3.fromRGB(0, 0, 0)
colorpickerName.BorderSizePixel = 0
colorpickerName.Position = UDim2.fromScale(0, 0.5)
colorpickerName.Parent = colorpicker
local colorCbg = Instance.new("ImageLabel")
colorCbg.Name = "NewColor"
colorCbg.Image = assets.grid
colorCbg.ScaleType = Enum.ScaleType.Tile
colorCbg.TileSize = UDim2.fromOffset(500, 500)
colorCbg.AnchorPoint = Vector2.new(1, 0.5)
colorCbg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
colorCbg.BackgroundTransparency = 1
colorCbg.BorderColor3 = Color3.fromRGB(0, 0, 0)
colorCbg.BorderSizePixel = 0
colorCbg.Position = UDim2.fromScale(1, 0.5)
colorCbg.Size = UDim2.fromOffset(21, 21)
local colorC = Instance.new("Frame")
colorC.Name = "Color"
colorC.AnchorPoint = Vector2.new(0.5, 0.5)
colorC.BackgroundColor3 = ColorpickerFunctions.Color
colorC.BorderSizePixel = 0
colorC.Position = UDim2.fromScale(0.5, 0.5)
colorC.Size = UDim2.fromScale(1, 1)
colorC.BackgroundTransparency = ColorpickerFunctions.Alpha or 0
local uICorner = Instance.new("UICorner")
uICorner.Name = "UICorner"
uICorner.CornerRadius = UDim.new(0, 6)
uICorner.Parent = colorC
local interact = Instance.new("TextButton")
interact.Name = "Interact"
interact.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
interact.Text = ""
interact.TextColor3 = Color3.fromRGB(0, 0, 0)
interact.TextSize = 14
interact.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
interact.BackgroundTransparency = 1
interact.BorderColor3 = Color3.fromRGB(0, 0, 0)
interact.BorderSizePixel = 0
interact.Size = UDim2.fromScale(1, 1)
interact.Parent = colorC
colorC.Parent = colorCbg
local uICorner1 = Instance.new("UICorner")
uICorner1.Name = "UICorner"
uICorner1.CornerRadius = UDim.new(0, 8)
uICorner1.Parent = colorCbg
colorCbg.Parent = colorpicker
local colorPicker = Instance.new("Frame")
colorPicker.Name = "ColorPicker"
colorPicker.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
colorPicker.BackgroundTransparency = 0.5
colorPicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
colorPicker.BorderSizePixel = 0
colorPicker.Size = UDim2.fromScale(1, 1)
colorPicker.Visible = false
local baseUICorner = Instance.new("UICorner")
baseUICorner.Name = "BaseUICorner"
baseUICorner.CornerRadius = UDim.new(0, 10)
baseUICorner.Parent = colorPicker
local prompt = Instance.new("Frame")
prompt.Name = "Prompt"
prompt.AnchorPoint = Vector2.new(0.5, 0.5)
prompt.AutomaticSize = Enum.AutomaticSize.Y
prompt.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
prompt.BorderColor3 = Color3.fromRGB(0, 0, 0)
prompt.BorderSizePixel = 0
prompt.Position = UDim2.fromScale(0.5, 0.5)
prompt.Size = UDim2.fromOffset(420, 0)
local promptUIScale = Instance.new("UIScale")
promptUIScale.Name = "BaseUIScale"
promptUIScale.Parent = prompt
promptUIScale.Scale = 0.95
local globalSettingsUIStroke = Instance.new("UIStroke")
globalSettingsUIStroke.Name = "GlobalSettingsUIStroke"
globalSettingsUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
globalSettingsUIStroke.Color = Color3.fromRGB(255, 255, 255)
globalSettingsUIStroke.Transparency = 0.9
globalSettingsUIStroke.Parent = prompt
local globalSettingsUICorner = Instance.new("UICorner")
globalSettingsUICorner.Name = "GlobalSettingsUICorner"
globalSettingsUICorner.CornerRadius = UDim.new(0, 10)
globalSettingsUICorner.Parent = prompt
local uIListLayout = Instance.new("UIListLayout")
uIListLayout.Name = "UIListLayout"
uIListLayout.Padding = UDim.new(0, 10)
uIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout.Parent = prompt
local colorOptions = Instance.new("Frame")
colorOptions.Name = "ColorOptions"
colorOptions.AutomaticSize = Enum.AutomaticSize.XY
colorOptions.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
colorOptions.BackgroundTransparency = 1
colorOptions.BorderColor3 = Color3.fromRGB(0, 0, 0)
colorOptions.BorderSizePixel = 0
colorOptions.LayoutOrder = 1
colorOptions.Size = UDim2.fromScale(1, 0)
local value = Instance.new("TextButton")
value.Name = "Value"
value.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
value.Text = ""
value.TextColor3 = Color3.fromRGB(0, 0, 0)
value.TextSize = 14
value.AutoButtonColor = false
value.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
value.BorderColor3 = Color3.fromRGB(0, 0, 0)
value.BorderSizePixel = 0
value.LayoutOrder = 1
value.Position = UDim2.fromScale(0.092, 0.886)
value.Size = UDim2.new(1, 0, 0, 15)
local uIGradient = Instance.new("UIGradient")
uIGradient.Name = "UIGradient"
uIGradient.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
})
uIGradient.Parent = value
local slide = Instance.new("Frame")
slide.Name = "Slide"
slide.AnchorPoint = Vector2.new(0, 0.5)
slide.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
slide.BorderColor3 = Color3.fromRGB(27, 42, 53)
slide.BorderSizePixel = 0
slide.Position = UDim2.fromScale(0, 0.5)
slide.Size = UDim2.new(0, 13, 1, 8)
local uICorner = Instance.new("UICorner")
uICorner.Name = "UICorner"
uICorner.CornerRadius = UDim.new(1, 0)
uICorner.Parent = slide
local uIStroke = Instance.new("UIStroke")
uIStroke.Name = "UIStroke"
uIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
uIStroke.Transparency = 0.5
uIStroke.Parent = slide
slide.Parent = value
local uICorner1 = Instance.new("UICorner")
uICorner1.Name = "UICorner"
uICorner1.CornerRadius = UDim.new(0, 6)
uICorner1.Parent = value
local uIStroke1 = Instance.new("UIStroke")
uIStroke1.Name = "UIStroke"
uIStroke1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
uIStroke1.Color = Color3.fromRGB(255, 255, 255)
uIStroke1.Transparency = 0.9
local uIGradient1 = Instance.new("UIGradient")
uIGradient1.Name = "UIGradient"
uIGradient1.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
})
uIGradient1.Rotation = 180
uIGradient1.Parent = uIStroke1
uIStroke1.Parent = value
value.Parent = colorOptions
local uIListLayout1 = Instance.new("UIListLayout")
uIListLayout1.Name = "UIListLayout"
uIListLayout1.Padding = UDim.new(0, 25)
uIListLayout1.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout1.Parent = colorOptions
local wheel = Instance.new("Frame")
wheel.Name = "Wheel"
wheel.AutomaticSize = Enum.AutomaticSize.Y
wheel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
wheel.BackgroundTransparency = 1
wheel.BorderColor3 = Color3.fromRGB(0, 0, 0)
wheel.BorderSizePixel = 0
wheel.Size = UDim2.new(1, 0, 0, 100)
local wheel1 = Instance.new("ImageButton")
wheel1.Name = "Wheel"
wheel1.Image = assets.colorWheel
wheel1.AutoButtonColor = false
wheel1.Active = false
wheel1.BackgroundColor3 = Color3.fromRGB(248, 248, 248)
wheel1.BackgroundTransparency = 1
wheel1.BorderColor3 = Color3.fromRGB(27, 42, 53)
wheel1.Selectable = false
wheel1.Size = UDim2.fromOffset(220, 220)
wheel1.SizeConstraint = Enum.SizeConstraint.RelativeYY
local target = Instance.new("ImageLabel")
target.Name = "Target"
target.Image = assets.colorTarget
target.ImageColor3 = Color3.fromRGB(0, 0, 0)
target.AnchorPoint = Vector2.new(0.5, 0.5)
target.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
target.BackgroundTransparency = 1
target.BorderColor3 = Color3.fromRGB(27, 42, 53)
target.Position = UDim2.fromScale(0.5, 0.5)
target.Size = UDim2.fromOffset(22, 22)
target.SizeConstraint = Enum.SizeConstraint.RelativeYY
target.Parent = wheel1
wheel1.Parent = wheel
local inputs = Instance.new("Frame")
inputs.Name = "Inputs"
inputs.AnchorPoint = Vector2.new(1, 0.5)
inputs.AutomaticSize = Enum.AutomaticSize.XY
inputs.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputs.BackgroundTransparency = 1
inputs.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputs.BorderSizePixel = 0
inputs.LayoutOrder = 1
inputs.Position = UDim2.fromScale(1, 0.5)
local uIListLayout2 = Instance.new("UIListLayout")
uIListLayout2.Name = "UIListLayout"
uIListLayout2.Padding = UDim.new(0, 5)
uIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout2.Parent = inputs
local red = Instance.new("Frame")
red.Name = "Red"
red.AutomaticSize = Enum.AutomaticSize.XY
red.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
red.BackgroundTransparency = 1
red.BorderColor3 = Color3.fromRGB(0, 0, 0)
red.BorderSizePixel = 0
red.LayoutOrder = 1
red.Size = UDim2.fromOffset(0, 38)
local inputName = Instance.new("TextLabel")
inputName.Name = "InputName"
inputName.FontFace = Font.new(assets.interFont)
inputName.Text = "Red"
inputName.TextColor3 = Color3.fromRGB(255, 255, 255)
inputName.TextSize = 13
inputName.TextTransparency = 0.5
inputName.TextTruncate = Enum.TextTruncate.AtEnd
inputName.TextXAlignment = Enum.TextXAlignment.Left
inputName.TextYAlignment = Enum.TextYAlignment.Top
inputName.AnchorPoint = Vector2.new(0, 0.5)
inputName.AutomaticSize = Enum.AutomaticSize.XY
inputName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputName.BackgroundTransparency = 1
inputName.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputName.BorderSizePixel = 0
inputName.LayoutOrder = 2
inputName.Position = UDim2.fromScale(0, 0.5)
inputName.Parent = red
local uIListLayout3 = Instance.new("UIListLayout")
uIListLayout3.Name = "UIListLayout"
uIListLayout3.Padding = UDim.new(0, 15)
uIListLayout3.FillDirection = Enum.FillDirection.Horizontal
uIListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout3.VerticalAlignment = Enum.VerticalAlignment.Center
uIListLayout3.Parent = red
local inputBox = Instance.new("TextBox")
inputBox.Name = "InputBox"
inputBox.ClearTextOnFocus = false
inputBox.CursorPosition = -1
inputBox.FontFace = Font.new(assets.interFont)
inputBox.Text = "255"
inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
inputBox.TextSize = 12
inputBox.TextTransparency = 0.1
inputBox.TextXAlignment = Enum.TextXAlignment.Left
inputBox.AnchorPoint = Vector2.new(1, 0.5)
inputBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputBox.BackgroundTransparency = 0.95
inputBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputBox.BorderSizePixel = 0
inputBox.ClipsDescendants = true
inputBox.LayoutOrder = 1
inputBox.Position = UDim2.fromScale(1, 0.5)
inputBox.Size = UDim2.fromOffset(75, 25)
local inputBoxUICorner = Instance.new("UICorner")
inputBoxUICorner.Name = "InputBoxUICorner"
inputBoxUICorner.CornerRadius = UDim.new(0, 4)
inputBoxUICorner.Parent = inputBox
local inputBoxUIStroke = Instance.new("UIStroke")
inputBoxUIStroke.Name = "InputBoxUIStroke"
inputBoxUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
inputBoxUIStroke.Color = Color3.fromRGB(255, 255, 255)
inputBoxUIStroke.Transparency = 0.9
inputBoxUIStroke.Parent = inputBox
local inputBoxUISizeConstraint = Instance.new("UISizeConstraint")
inputBoxUISizeConstraint.Name = "InputBoxUISizeConstraint"
inputBoxUISizeConstraint.Parent = inputBox
local inputBoxUIPadding = Instance.new("UIPadding")
inputBoxUIPadding.Name = "InputBoxUIPadding"
inputBoxUIPadding.PaddingLeft = UDim.new(0, 8)
inputBoxUIPadding.PaddingRight = UDim.new(0, 10)
inputBoxUIPadding.Parent = inputBox
inputBox.Parent = red
red.Parent = inputs
local green = Instance.new("Frame")
green.Name = "Green"
green.AutomaticSize = Enum.AutomaticSize.XY
green.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
green.BackgroundTransparency = 1
green.BorderColor3 = Color3.fromRGB(0, 0, 0)
green.BorderSizePixel = 0
green.LayoutOrder = 2
green.Size = UDim2.fromOffset(0, 38)
local inputName1 = Instance.new("TextLabel")
inputName1.Name = "InputName"
inputName1.FontFace = Font.new(assets.interFont)
inputName1.Text = "Green"
inputName1.TextColor3 = Color3.fromRGB(255, 255, 255)
inputName1.TextSize = 13
inputName1.TextTransparency = 0.5
inputName1.TextTruncate = Enum.TextTruncate.AtEnd
inputName1.TextXAlignment = Enum.TextXAlignment.Left
inputName1.TextYAlignment = Enum.TextYAlignment.Top
inputName1.AnchorPoint = Vector2.new(0, 0.5)
inputName1.AutomaticSize = Enum.AutomaticSize.XY
inputName1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputName1.BackgroundTransparency = 1
inputName1.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputName1.BorderSizePixel = 0
inputName1.LayoutOrder = 2
inputName1.Position = UDim2.fromScale(0, 0.5)
inputName1.Parent = green
local uIListLayout4 = Instance.new("UIListLayout")
uIListLayout4.Name = "UIListLayout"
uIListLayout4.Padding = UDim.new(0, 15)
uIListLayout4.FillDirection = Enum.FillDirection.Horizontal
uIListLayout4.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout4.VerticalAlignment = Enum.VerticalAlignment.Center
uIListLayout4.Parent = green
local inputBox1 = Instance.new("TextBox")
inputBox1.Name = "InputBox"
inputBox1.ClearTextOnFocus = false
inputBox1.FontFace = Font.new(assets.interFont)
inputBox1.Text = "255"
inputBox1.TextColor3 = Color3.fromRGB(255, 255, 255)
inputBox1.TextSize = 12
inputBox1.TextTransparency = 0.1
inputBox1.TextXAlignment = Enum.TextXAlignment.Left
inputBox1.AnchorPoint = Vector2.new(1, 0.5)
inputBox1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputBox1.BackgroundTransparency = 0.95
inputBox1.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputBox1.BorderSizePixel = 0
inputBox1.ClipsDescendants = true
inputBox1.LayoutOrder = 1
inputBox1.Position = UDim2.fromScale(1, 0.5)
inputBox1.Size = UDim2.fromOffset(75, 25)
local inputBoxUICorner1 = Instance.new("UICorner")
inputBoxUICorner1.Name = "InputBoxUICorner"
inputBoxUICorner1.CornerRadius = UDim.new(0, 4)
inputBoxUICorner1.Parent = inputBox1
local inputBoxUIStroke1 = Instance.new("UIStroke")
inputBoxUIStroke1.Name = "InputBoxUIStroke"
inputBoxUIStroke1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
inputBoxUIStroke1.Color = Color3.fromRGB(255, 255, 255)
inputBoxUIStroke1.Transparency = 0.9
inputBoxUIStroke1.Parent = inputBox1
local inputBoxUISizeConstraint1 = Instance.new("UISizeConstraint")
inputBoxUISizeConstraint1.Name = "InputBoxUISizeConstraint"
inputBoxUISizeConstraint1.Parent = inputBox1
local inputBoxUIPadding1 = Instance.new("UIPadding")
inputBoxUIPadding1.Name = "InputBoxUIPadding"
inputBoxUIPadding1.PaddingLeft = UDim.new(0, 8)
inputBoxUIPadding1.PaddingRight = UDim.new(0, 10)
inputBoxUIPadding1.Parent = inputBox1
inputBox1.Parent = green
green.Parent = inputs
local blue = Instance.new("Frame")
blue.Name = "Blue"
blue.AutomaticSize = Enum.AutomaticSize.XY
blue.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
blue.BackgroundTransparency = 1
blue.BorderColor3 = Color3.fromRGB(0, 0, 0)
blue.BorderSizePixel = 0
blue.LayoutOrder = 3
blue.Size = UDim2.fromOffset(0, 38)
local inputName2 = Instance.new("TextLabel")
inputName2.Name = "InputName"
inputName2.FontFace = Font.new(assets.interFont)
inputName2.Text = "Blue"
inputName2.TextColor3 = Color3.fromRGB(255, 255, 255)
inputName2.TextSize = 13
inputName2.TextTransparency = 0.5
inputName2.TextTruncate = Enum.TextTruncate.AtEnd
inputName2.TextXAlignment = Enum.TextXAlignment.Left
inputName2.TextYAlignment = Enum.TextYAlignment.Top
inputName2.AnchorPoint = Vector2.new(0, 0.5)
inputName2.AutomaticSize = Enum.AutomaticSize.XY
inputName2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputName2.BackgroundTransparency = 1
inputName2.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputName2.BorderSizePixel = 0
inputName2.LayoutOrder = 2
inputName2.Position = UDim2.fromScale(0, 0.5)
inputName2.Parent = blue
local uIListLayout5 = Instance.new("UIListLayout")
uIListLayout5.Name = "UIListLayout"
uIListLayout5.Padding = UDim.new(0, 15)
uIListLayout5.FillDirection = Enum.FillDirection.Horizontal
uIListLayout5.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout5.VerticalAlignment = Enum.VerticalAlignment.Center
uIListLayout5.Parent = blue
local inputBox2 = Instance.new("TextBox")
inputBox2.Name = "InputBox"
inputBox2.ClearTextOnFocus = false
inputBox2.FontFace = Font.new(assets.interFont)
inputBox2.Text = "255"
inputBox2.TextColor3 = Color3.fromRGB(255, 255, 255)
inputBox2.TextSize = 12
inputBox2.TextTransparency = 0.1
inputBox2.TextXAlignment = Enum.TextXAlignment.Left
inputBox2.AnchorPoint = Vector2.new(1, 0.5)
inputBox2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputBox2.BackgroundTransparency = 0.95
inputBox2.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputBox2.BorderSizePixel = 0
inputBox2.ClipsDescendants = true
inputBox2.LayoutOrder = 1
inputBox2.Position = UDim2.fromScale(1, 0.5)
inputBox2.Size = UDim2.fromOffset(75, 25)
local inputBoxUICorner2 = Instance.new("UICorner")
inputBoxUICorner2.Name = "InputBoxUICorner"
inputBoxUICorner2.CornerRadius = UDim.new(0, 4)
inputBoxUICorner2.Parent = inputBox2
local inputBoxUIStroke2 = Instance.new("UIStroke")
inputBoxUIStroke2.Name = "InputBoxUIStroke"
inputBoxUIStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
inputBoxUIStroke2.Color = Color3.fromRGB(255, 255, 255)
inputBoxUIStroke2.Transparency = 0.9
inputBoxUIStroke2.Parent = inputBox2
local inputBoxUISizeConstraint2 = Instance.new("UISizeConstraint")
inputBoxUISizeConstraint2.Name = "InputBoxUISizeConstraint"
inputBoxUISizeConstraint2.Parent = inputBox2
local inputBoxUIPadding2 = Instance.new("UIPadding")
inputBoxUIPadding2.Name = "InputBoxUIPadding"
inputBoxUIPadding2.PaddingLeft = UDim.new(0, 8)
inputBoxUIPadding2.PaddingRight = UDim.new(0, 10)
inputBoxUIPadding2.Parent = inputBox2
inputBox2.Parent = blue
blue.Parent = inputs
local alpha = Instance.new("Frame")
alpha.Name = "Alpha"
alpha.AutomaticSize = Enum.AutomaticSize.XY
alpha.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
alpha.BackgroundTransparency = 1
alpha.BorderColor3 = Color3.fromRGB(0, 0, 0)
alpha.BorderSizePixel = 0
alpha.LayoutOrder = 4
alpha.Size = UDim2.fromOffset(0, 38)
alpha.Visible = isAlpha
local inputName3 = Instance.new("TextLabel")
inputName3.Name = "InputName"
inputName3.FontFace = Font.new(assets.interFont)
inputName3.Text = "Alpha"
inputName3.TextColor3 = Color3.fromRGB(255, 255, 255)
inputName3.TextSize = 13
inputName3.TextTransparency = 0.5
inputName3.TextTruncate = Enum.TextTruncate.AtEnd
inputName3.TextXAlignment = Enum.TextXAlignment.Left
inputName3.TextYAlignment = Enum.TextYAlignment.Top
inputName3.AnchorPoint = Vector2.new(0, 0.5)
inputName3.AutomaticSize = Enum.AutomaticSize.XY
inputName3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputName3.BackgroundTransparency = 1
inputName3.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputName3.BorderSizePixel = 0
inputName3.LayoutOrder = 2
inputName3.Position = UDim2.fromScale(0, 0.5)
inputName3.Parent = alpha
local uIListLayout6 = Instance.new("UIListLayout")
uIListLayout6.Name = "UIListLayout"
uIListLayout6.Padding = UDim.new(0, 15)
uIListLayout6.FillDirection = Enum.FillDirection.Horizontal
uIListLayout6.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout6.VerticalAlignment = Enum.VerticalAlignment.Center
uIListLayout6.Parent = alpha
local inputBox3 = Instance.new("TextBox")
inputBox3.Name = "InputBox"
inputBox3.ClearTextOnFocus = false
inputBox3.FontFace = Font.new(assets.interFont)
inputBox3.Text = "0"
inputBox3.TextColor3 = Color3.fromRGB(255, 255, 255)
inputBox3.TextSize = 12
inputBox3.TextTransparency = 0.1
inputBox3.TextXAlignment = Enum.TextXAlignment.Left
inputBox3.AnchorPoint = Vector2.new(1, 0.5)
inputBox3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputBox3.BackgroundTransparency = 0.95
inputBox3.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputBox3.BorderSizePixel = 0
inputBox3.ClipsDescendants = true
inputBox3.LayoutOrder = 1
inputBox3.Position = UDim2.fromScale(1, 0.5)
inputBox3.Size = UDim2.fromOffset(75, 25)
local inputBoxUICorner3 = Instance.new("UICorner")
inputBoxUICorner3.Name = "InputBoxUICorner"
inputBoxUICorner3.CornerRadius = UDim.new(0, 4)
inputBoxUICorner3.Parent = inputBox3
local inputBoxUIStroke3 = Instance.new("UIStroke")
inputBoxUIStroke3.Name = "InputBoxUIStroke"
inputBoxUIStroke3.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
inputBoxUIStroke3.Color = Color3.fromRGB(255, 255, 255)
inputBoxUIStroke3.Transparency = 0.9
inputBoxUIStroke3.Parent = inputBox3
local inputBoxUISizeConstraint3 = Instance.new("UISizeConstraint")
inputBoxUISizeConstraint3.Name = "InputBoxUISizeConstraint"
inputBoxUISizeConstraint3.Parent = inputBox3
local inputBoxUIPadding3 = Instance.new("UIPadding")
inputBoxUIPadding3.Name = "InputBoxUIPadding"
inputBoxUIPadding3.PaddingLeft = UDim.new(0, 8)
inputBoxUIPadding3.PaddingRight = UDim.new(0, 10)
inputBoxUIPadding3.Parent = inputBox3
inputBox3.Parent = alpha
alpha.Parent = inputs
local hex = Instance.new("Frame")
hex.Name = "Hex"
hex.AutomaticSize = Enum.AutomaticSize.XY
hex.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
hex.BackgroundTransparency = 1
hex.BorderColor3 = Color3.fromRGB(0, 0, 0)
hex.BorderSizePixel = 0
hex.Size = UDim2.fromOffset(0, 38)
local inputName4 = Instance.new("TextLabel")
inputName4.Name = "InputName"
inputName4.FontFace = Font.new(assets.interFont)
inputName4.Text = "Hex"
inputName4.TextColor3 = Color3.fromRGB(255, 255, 255)
inputName4.TextSize = 13
inputName4.TextTransparency = 0.5
inputName4.TextTruncate = Enum.TextTruncate.AtEnd
inputName4.TextXAlignment = Enum.TextXAlignment.Left
inputName4.TextYAlignment = Enum.TextYAlignment.Top
inputName4.AnchorPoint = Vector2.new(0, 0.5)
inputName4.AutomaticSize = Enum.AutomaticSize.XY
inputName4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputName4.BackgroundTransparency = 1
inputName4.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputName4.BorderSizePixel = 0
inputName4.LayoutOrder = 2
inputName4.Position = UDim2.fromScale(0, 0.5)
inputName4.Parent = hex
local uIListLayout7 = Instance.new("UIListLayout")
uIListLayout7.Name = "UIListLayout"
uIListLayout7.Padding = UDim.new(0, 15)
uIListLayout7.FillDirection = Enum.FillDirection.Horizontal
uIListLayout7.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout7.VerticalAlignment = Enum.VerticalAlignment.Center
uIListLayout7.Parent = hex
local inputBox4 = Instance.new("TextBox")
inputBox4.Name = "InputBox"
inputBox4.ClearTextOnFocus = false
inputBox4.CursorPosition = -1
inputBox4.FontFace = Font.new(assets.interFont)
inputBox4.Text = "255"
inputBox4.TextColor3 = Color3.fromRGB(255, 255, 255)
inputBox4.TextSize = 12
inputBox4.TextTransparency = 0.1
inputBox4.TextXAlignment = Enum.TextXAlignment.Left
inputBox4.AnchorPoint = Vector2.new(1, 0.5)
inputBox4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
inputBox4.BackgroundTransparency = 0.95
inputBox4.BorderColor3 = Color3.fromRGB(0, 0, 0)
inputBox4.BorderSizePixel = 0
inputBox4.ClipsDescendants = true
inputBox4.LayoutOrder = 1
inputBox4.Position = UDim2.fromScale(1, 0.5)
inputBox4.Size = UDim2.fromOffset(75, 25)
local inputBoxUICorner4 = Instance.new("UICorner")
inputBoxUICorner4.Name = "InputBoxUICorner"
inputBoxUICorner4.CornerRadius = UDim.new(0, 4)
inputBoxUICorner4.Parent = inputBox4
local inputBoxUIStroke4 = Instance.new("UIStroke")
inputBoxUIStroke4.Name = "InputBoxUIStroke"
inputBoxUIStroke4.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
inputBoxUIStroke4.Color = Color3.fromRGB(255, 255, 255)
inputBoxUIStroke4.Transparency = 0.9
inputBoxUIStroke4.Parent = inputBox4
local inputBoxUISizeConstraint4 = Instance.new("UISizeConstraint")
inputBoxUISizeConstraint4.Name = "InputBoxUISizeConstraint"
inputBoxUISizeConstraint4.Parent = inputBox4
local inputBoxUIPadding4 = Instance.new("UIPadding")
inputBoxUIPadding4.Name = "InputBoxUIPadding"
inputBoxUIPadding4.PaddingLeft = UDim.new(0, 8)
inputBoxUIPadding4.PaddingRight = UDim.new(0, 10)
inputBoxUIPadding4.Parent = inputBox4
inputBox4.Parent = hex
hex.Parent = inputs
inputs.Parent = wheel
local uIPadding = Instance.new("UIPadding")
uIPadding.Name = "UIPadding"
uIPadding.PaddingRight = UDim.new(0, 5)
uIPadding.Parent = wheel
wheel.Parent = colorOptions
local colorWells = Instance.new("Frame")
colorWells.Name = "ColorWells"
colorWells.AutomaticSize = Enum.AutomaticSize.Y
colorWells.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
colorWells.BackgroundTransparency = 1
colorWells.BorderColor3 = Color3.fromRGB(0, 0, 0)
colorWells.BorderSizePixel = 0
colorWells.LayoutOrder = 2
colorWells.Size = UDim2.fromScale(1, 0)
local uIGridLayout = Instance.new("UIGridLayout")
uIGridLayout.Name = "UIGridLayout"
uIGridLayout.CellPadding = UDim2.fromOffset(10, 0)
uIGridLayout.CellSize = UDim2.new(0.5, -5, 0, 30)
uIGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
uIGridLayout.Parent = colorWells
local newColor = Instance.new("ImageLabel")
newColor.Name = "NewColor"
newColor.Image = assets.grid
newColor.ScaleType = Enum.ScaleType.Tile
newColor.TileSize = UDim2.fromOffset(500, 500)
newColor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
newColor.BackgroundTransparency = 1
newColor.BorderColor3 = Color3.fromRGB(0, 0, 0)
newColor.BorderSizePixel = 0
newColor.Size = UDim2.fromOffset(100, 100)
local uICorner2 = Instance.new("UICorner")
uICorner2.Name = "UICorner"
uICorner2.Parent = newColor
local color = Instance.new("Frame")
color.Name = "Color"
color.AnchorPoint = Vector2.new(0.5, 0.5)
color.BorderColor3 = Color3.fromRGB(27, 42, 53)
color.BorderSizePixel = 0
color.Position = UDim2.fromScale(0.5, 0.5)
color.Size = UDim2.new(1, 1, 1, 1)
local uICorner3 = Instance.new("UICorner")
uICorner3.Name = "UICorner"
uICorner3.Parent = color
color.Parent = newColor
newColor.Parent = colorWells
local oldColor = Instance.new("ImageLabel")
oldColor.Name = "OldColor"
oldColor.Image = assets.grid
oldColor.ScaleType = Enum.ScaleType.Tile
oldColor.TileSize = UDim2.fromOffset(500, 500)
oldColor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
oldColor.BackgroundTransparency = 1
oldColor.BorderColor3 = Color3.fromRGB(0, 0, 0)
oldColor.BorderSizePixel = 0
oldColor.LayoutOrder = 1
oldColor.Size = UDim2.fromOffset(100, 100)
local uICorner4 = Instance.new("UICorner")
uICorner4.Name = "UICorner"
uICorner4.Parent = oldColor
local color1 = Instance.new("Frame")
color1.Name = "Color"
color1.AnchorPoint = Vector2.new(0.5, 0.5)
color1.BorderColor3 = Color3.fromRGB(27, 42, 53)
color1.BorderSizePixel = 0
color1.Position = UDim2.fromScale(0.5, 0.5)
color1.Size = UDim2.new(1, 1, 1, 1)
local uICorner5 = Instance.new("UICorner")
uICorner5.Name = "UICorner"
uICorner5.Parent = color1
color1.Parent = oldColor
oldColor.Parent = colorWells
colorWells.Parent = colorOptions
colorOptions.Parent = prompt
local interactions = Instance.new("Frame")
interactions.Name = "Interactions"
interactions.AutomaticSize = Enum.AutomaticSize.Y
interactions.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
interactions.BackgroundTransparency = 1
interactions.BorderColor3 = Color3.fromRGB(0, 0, 0)
interactions.BorderSizePixel = 0
interactions.LayoutOrder = 2
interactions.Size = UDim2.fromScale(1, 0)
local uIListLayout8 = Instance.new("UIListLayout")
uIListLayout8.Name = "UIListLayout"
uIListLayout8.Padding = UDim.new(0, 10)
uIListLayout8.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout8.Parent = interactions
local confirm = Instance.new("TextButton")
confirm.Name = "Confirm"
confirm.FontFace = Font.new(
"rbxassetid://12187365364",
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
confirm.Text = "Confirm"
confirm.TextColor3 = Color3.fromRGB(255, 255, 255)
confirm.TextSize = 15
confirm.TextTransparency = 0.5
confirm.TextTruncate = Enum.TextTruncate.AtEnd
confirm.AutoButtonColor = false
confirm.AutomaticSize = Enum.AutomaticSize.Y
confirm.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
confirm.BorderColor3 = Color3.fromRGB(0, 0, 0)
confirm.BorderSizePixel = 0
confirm.Size = UDim2.fromScale(1, 0)
local uIPadding1 = Instance.new("UIPadding")
uIPadding1.Name = "UIPadding"
uIPadding1.PaddingBottom = UDim.new(0, 9)
uIPadding1.PaddingLeft = UDim.new(0, 10)
uIPadding1.PaddingRight = UDim.new(0, 10)
uIPadding1.PaddingTop = UDim.new(0, 9)
uIPadding1.Parent = confirm
local baseUICorner = Instance.new("UICorner")
baseUICorner.Name = "BaseUICorner"
baseUICorner.CornerRadius = UDim.new(0, 10)
baseUICorner.Parent = confirm
confirm.Parent = interactions
local cancel = Instance.new("TextButton")
cancel.Name = "Cancel"
cancel.FontFace = Font.new(
"rbxassetid://12187365364",
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
cancel.Text = "Cancel"
cancel.TextColor3 = Color3.fromRGB(255, 255, 255)
cancel.TextSize = 15
cancel.TextTransparency = 0.5
cancel.TextTruncate = Enum.TextTruncate.AtEnd
cancel.AutoButtonColor = false
cancel.AutomaticSize = Enum.AutomaticSize.Y
cancel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
cancel.BorderColor3 = Color3.fromRGB(0, 0, 0)
cancel.BorderSizePixel = 0
cancel.Size = UDim2.fromScale(1, 0)
local baseUICorner1 = Instance.new("UICorner")
baseUICorner1.Name = "BaseUICorner"
baseUICorner1.CornerRadius = UDim.new(0, 10)
baseUICorner1.Parent = cancel
local uIPadding2 = Instance.new("UIPadding")
uIPadding2.Name = "UIPadding"
uIPadding2.PaddingBottom = UDim.new(0, 9)
uIPadding2.PaddingLeft = UDim.new(0, 10)
uIPadding2.PaddingRight = UDim.new(0, 10)
uIPadding2.PaddingTop = UDim.new(0, 9)
uIPadding2.Parent = cancel
cancel.Parent = interactions
local uIPadding3 = Instance.new("UIPadding")
uIPadding3.Name = "UIPadding"
uIPadding3.PaddingTop = UDim.new(0, 10)
uIPadding3.Parent = interactions
interactions.Parent = prompt
local globalSettingsUIPadding = Instance.new("UIPadding")
globalSettingsUIPadding.Name = "GlobalSettingsUIPadding"
globalSettingsUIPadding.PaddingBottom = UDim.new(0, 20)
globalSettingsUIPadding.PaddingLeft = UDim.new(0, 20)
globalSettingsUIPadding.PaddingRight = UDim.new(0, 20)
globalSettingsUIPadding.PaddingTop = UDim.new(0, 20)
globalSettingsUIPadding.Parent = prompt
local paragraph = Instance.new("Frame")
paragraph.Name = "Paragraph"
paragraph.AutomaticSize = Enum.AutomaticSize.Y
paragraph.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
paragraph.BackgroundTransparency = 1
paragraph.BorderColor3 = Color3.fromRGB(0, 0, 0)
paragraph.BorderSizePixel = 0
paragraph.Size = UDim2.fromScale(1, 0)
local paragraphHeader = Instance.new("TextLabel")
paragraphHeader.Name = "ParagraphHeader"
paragraphHeader.FontFace = Font.new(
"rbxassetid://12187365364",
Enum.FontWeight.SemiBold,
Enum.FontStyle.Normal
)
paragraphHeader.RichText = true
paragraphHeader.Text = ColorpickerFunctions.Settings.Name
paragraphHeader.TextColor3 = Color3.fromRGB(255, 255, 255)
paragraphHeader.TextSize = 18
paragraphHeader.TextTransparency = 0.4
paragraphHeader.TextWrapped = true
paragraphHeader.TextYAlignment = Enum.TextYAlignment.Top
paragraphHeader.AutomaticSize = Enum.AutomaticSize.XY
paragraphHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
paragraphHeader.BackgroundTransparency = 1
paragraphHeader.BorderColor3 = Color3.fromRGB(0, 0, 0)
paragraphHeader.BorderSizePixel = 0
paragraphHeader.Size = UDim2.fromScale(1, 0)
paragraphHeader.Parent = paragraph
local uIListLayout9 = Instance.new("UIListLayout")
uIListLayout9.Name = "UIListLayout"
uIListLayout9.Padding = UDim.new(0, 15)
uIListLayout9.HorizontalAlignment = Enum.HorizontalAlignment.Center
uIListLayout9.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout9.Parent = paragraph
local uIPadding4 = Instance.new("UIPadding")
uIPadding4.Name = "UIPadding"
uIPadding4.PaddingBottom = UDim.new(0, 15)
uIPadding4.Parent = paragraph
local line = Instance.new("Frame")
line.Name = "Line"
line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
line.BackgroundTransparency = 0.9
line.BorderColor3 = Color3.fromRGB(0, 0, 0)
line.BorderSizePixel = 0
line.LayoutOrder = 1
line.Size = UDim2.new(1, 0, 0, 1)
line.Parent = paragraph
paragraph.Parent = prompt
prompt.Parent = colorPicker
ThemeEditor.bind(appearance, prompt, "panel")
ThemeEditor.bind(appearance, globalSettingsUIStroke, "line")
colorPicker.Parent = base
local fromHSV, fromRGB, v2, udim2 = Color3.fromHSV, Color3.fromRGB, Vector2.new, UDim2.new
local wheel = wheel1
local ring = target
local slider = value
local colour = color
local modifierInputs = {
Hex = hex.InputBox,
Red = red.InputBox,
Green = green.InputBox,
Blue = blue.InputBox,
Alpha = alpha.InputBox
}
local Mouse = LocalPlayer:GetMouse()
local WheelDown, SlideDown = false, false
local hue, saturation, value = 0, 0, 1
local function toPolar(v)
return math.atan2(v.y, v.x), v.magnitude
end
local function radToDeg(x)
return ((x + math.pi) / (2 * math.pi)) * 360
end
local function degToRad(degrees)
return degrees * (math.pi / 180)
end
local function hexToRGB(hex)
hex = hex:gsub("#","")
if #hex ~= 6 then return 0, 0, 0 end
local r = tonumber(hex:sub(1, 2), 16) or 0
local g = tonumber(hex:sub(3, 4), 16) or 0
local b = tonumber(hex:sub(5, 6), 16) or 0
return r, g, b
end
local function clampInput(value, min, max)
local num = tonumber(value)
if num then
return math.clamp(num, min, max)
end
return min
end
local function update()
local c = fromHSV(hue, saturation, value)
colour.BackgroundColor3 = c
colour.BackgroundTransparency = clampInput(modifierInputs.Alpha.Text, 0, 1)
modifierInputs.Red.Text = tostring(math.floor(c.r * 255 + 0.5))
modifierInputs.Green.Text = tostring(math.floor(c.g * 255 + 0.5))
modifierInputs.Blue.Text = tostring(math.floor(c.b * 255 + 0.5))
modifierInputs.Alpha.Text = clampInput(modifierInputs.Alpha.Text, 0, 1)
local hexColor = string.format("#%02X%02X%02X",
math.floor(c.r * 255 + 0.5),
math.floor(c.g * 255 + 0.5),
math.floor(c.b * 255 + 0.5))
modifierInputs.Hex.Text = hexColor
end
local function UpdateSlide(iX)
local rY = iX - slider.AbsolutePosition.X
local cY = math.clamp(rY, 0, slider.AbsoluteSize.X - slide.AbsoluteSize.X)
slide.Position = udim2(0, cY, 0.5, 0)
value = 1 - (cY / (slider.AbsoluteSize.X - slide.AbsoluteSize.X))
update()
end
local function UpdateRing(iX, iY)
local r = wheel.AbsoluteSize.x / 2
local d = v2(iX, iY) - wheel.AbsolutePosition - wheel.AbsoluteSize / 2
if d:Dot(d) > r * r then
d = d.unit * r
end
ring.Position = udim2(0.5, d.x, 0.5, d.y)
local phi, len = toPolar(d * v2(1, -1))
hue, saturation = radToDeg(phi) / 360, math.clamp(len / r, 0, 1)
slider.BackgroundColor3 = fromHSV(hue, saturation, 1)
update()
end
local function UpdateSlideFromValue(value)
local cY = (1 - value) * (slider.AbsoluteSize.X - slide.AbsoluteSize.X)
slide.Position = UDim2.new(0, cY, 0.5, 0)
end
local function UpdateRingFromHSV(hue, saturation)
local r = wheel.AbsoluteSize.X / 2
local phi = degToRad(hue * 360)
local len = saturation * r
local x = len * math.cos(phi)
local y = len * math.sin(phi)
ring.Position = UDim2.new(0.5, -x, 0.5, y)
slider.BackgroundColor3 = fromHSV(hue, saturation, 1)
end
local function updateFromRGB()
local r = clampInput(modifierInputs.Red.Text, 0, 255)
local g = clampInput(modifierInputs.Green.Text, 0, 255)
local b = clampInput(modifierInputs.Blue.Text, 0, 255)
modifierInputs.Red.Text = r
modifierInputs.Green.Text = g
modifierInputs.Blue.Text = b
hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()
UpdateSlideFromValue(value)
UpdateRingFromHSV(hue, saturation)
update()
end
local function updateFromHex()
local hex = modifierInputs.Hex.Text
local r, g, b = hexToRGB(hex)
r = clampInput(r, 0, 255)
g = clampInput(g, 0, 255)
b = clampInput(b, 0, 255)
modifierInputs.Red.Text = r
modifierInputs.Green.Text = g
modifierInputs.Blue.Text = b
hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()
UpdateSlideFromValue(value)
UpdateRingFromHSV(hue, saturation)
update()
end
local function updateFromSettings()
local r = math.floor(ColorpickerFunctions.Color.R * 255 + 0.5)
local g = math.floor(ColorpickerFunctions.Color.G * 255 + 0.5)
local b = math.floor(ColorpickerFunctions.Color.B * 255 + 0.5)
modifierInputs.Red.Text = r
modifierInputs.Green.Text = g
modifierInputs.Blue.Text = b
modifierInputs.Alpha.Text = isAlpha and ColorpickerFunctions.Alpha or 0
local hexColor = string.format("#%02X%02X%02X", r,g,b)
modifierInputs.Hex.Text = hexColor
hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()
color1.BackgroundColor3 = ColorpickerFunctions.Color
color1.BackgroundTransparency = isAlpha and ColorpickerFunctions.Alpha or 0
colour.BackgroundColor3 = Color3.fromRGB(r,g,b)
colour.BackgroundTransparency = isAlpha and ColorpickerFunctions.Alpha or 0
UpdateSlideFromValue(value)
UpdateRingFromHSV(hue, saturation)
end
wheel.InputBegan:Connect(UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
WheelDown = true
UpdateRing(Mouse.X, Mouse.Y)
end
end))
slider.InputBegan:Connect(UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
SlideDown = true
UpdateSlide(Mouse.X)
end
end))
slider.InputEnded:Connect(UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
SlideDown = false
end
end))
wheel.InputEnded:Connect(UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
WheelDown = false
end
end))
ConnectService(UserInputService.InputChanged, UIThread.callback(function(input)
if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
if SlideDown then
UpdateSlide(Mouse.X)
elseif WheelDown then
UpdateRing(Mouse.X, Mouse.Y)
end
end
end))
local function onFocusEnter(instance)
local placeholder = instance.Text
instance.Text = ""
instance.PlaceholderText = placeholder
end
modifierInputs.Hex.FocusLost:Connect(UIThread.callback(updateFromHex))
modifierInputs.Red.FocusLost:Connect(UIThread.callback(updateFromRGB))
modifierInputs.Green.FocusLost:Connect(UIThread.callback(updateFromRGB))
modifierInputs.Blue.FocusLost:Connect(UIThread.callback(updateFromRGB))
modifierInputs.Alpha.FocusLost:Connect(UIThread.callback(update))
modifierInputs.Hex.Focused:Connect(UIThread.callback(function()
onFocusEnter(modifierInputs.Hex)
end))
modifierInputs.Red.Focused:Connect(UIThread.callback(function()
onFocusEnter(modifierInputs.Red)
end))
modifierInputs.Green.Focused:Connect(UIThread.callback(function()
onFocusEnter(modifierInputs.Green)
end))
modifierInputs.Blue.Focused:Connect(UIThread.callback(function()
onFocusEnter(modifierInputs.Blue)
end))
modifierInputs.Alpha.Focused:Connect(UIThread.callback(function()
onFocusEnter(modifierInputs.Alpha)
end))
local function makeCanvas()
local ColorPickerCanvas = Instance.new("CanvasGroup")
ColorPickerCanvas.Name = "ColorPickerCanvas"
ColorPickerCanvas.BackgroundTransparency = 1
ColorPickerCanvas.BorderSizePixel = 0
ColorPickerCanvas.Size = UDim2.fromScale(1, 1)
ColorPickerCanvas.ZIndex = 5
ColorPickerCanvas.GroupTransparency = 1
ColorPickerCanvas.Parent = base
ColorPickerCanvas.Visible = false
return ColorPickerCanvas
end
local function transition(isIn)
local canvas = makeCanvas()
local tweenTransparency = isIn and 0 or 1
local tweenScale = isIn and 1 or 0.95
local stateTransparency = isIn and 1 or 0
local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Sine)
local canvasTween = Tween(canvas, tweenInfo, { GroupTransparency = tweenTransparency })
local scaleTween = Tween(promptUIScale, tweenInfo, { Scale = tweenScale })
colorPicker.Visible = true
colorPicker.Parent = canvas
canvas.Visible = true
canvas.GroupTransparency = stateTransparency
canvasTween:Play()
scaleTween:Play()
canvasTween.Completed:Wait()
if not isIn then
colorPicker.Visible = false
canvas.Visible = false
end
colorPicker.Parent = base
canvas:Destroy()
end
local function colorpickerIn()
transition(true)
end
local function colorpickerOut()
transition(false)
end
interact.MouseButton1Click:Connect(UIThread.callback(colorpickerIn))
cancel.MouseButton1Click:Connect(UIThread.callback(colorpickerOut))
confirm.MouseButton1Click:Connect(UIThread.callback(function()
colorpickerOut()
local c = fromHSV(hue, saturation, value)
ColorpickerFunctions.Color = Color3.fromRGB(c.r * 255, c.g * 255, c.b * 255)
ColorpickerFunctions.Alpha = isAlpha and clampInput(modifierInputs.Alpha.Text, 0, 1)
color1.BackgroundColor3 = ColorpickerFunctions.Color
color1.BackgroundTransparency = isAlpha and ColorpickerFunctions.Alpha or 0
colorC.BackgroundColor3 = ColorpickerFunctions.Color
colorC.BackgroundTransparency = isAlpha and ColorpickerFunctions.Alpha or 0
if ColorpickerFunctions.Settings.Callback then
task.spawn(function()
ColorpickerFunctions.Settings.Callback(ColorpickerFunctions.Color, isAlpha and ColorpickerFunctions.Alpha)
end)
end
end))
updateFromSettings()
function ColorpickerFunctions:UpdateName(New)
colorpickerName.Text = New
end
function ColorpickerFunctions:SetVisibility(State)
colorpicker.Visible = State
end
function ColorpickerFunctions:SetColor(color3, ignoreCallback)
ColorpickerFunctions.Color = color3
colorC.BackgroundColor3 = color3
local r = math.floor(ColorpickerFunctions.Color.R * 255 + 0.5)
local g = math.floor(ColorpickerFunctions.Color.G * 255 + 0.5)
local b = math.floor(ColorpickerFunctions.Color.B * 255 + 0.5)
modifierInputs.Red.Text = r
modifierInputs.Green.Text = g
modifierInputs.Blue.Text = b
local hexColor = string.format("#%02X%02X%02X", r,g,b)
modifierInputs.Hex.Text = hexColor
hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()
color1.BackgroundColor3 = ColorpickerFunctions.Color
colour.BackgroundColor3 = Color3.fromRGB(r,g,b)
UpdateSlideFromValue(value)
UpdateRingFromHSV(hue, saturation)
if not ignoreCallback and ColorpickerFunctions.Settings.Callback then
task.spawn(function()
ColorpickerFunctions.Settings.Callback(ColorpickerFunctions.Color, isAlpha and ColorpickerFunctions.Alpha)
end)
end
end
function ColorpickerFunctions:SetAlpha(alpha)
ColorpickerFunctions.Alpha = alpha
colorC.Transparency = alpha
updateFromSettings()
end
registerElement(Settings.Name, colorpicker)
if Flag then
MacLib.Options[Flag] = ColorpickerFunctions
end
return ColorpickerFunctions
end
function SectionFunctions:Header(Settings, Flag)
local HeaderFunctions = {Settings = Settings}
local header = Instance.new("Frame")
header.Name = "Header"
header.AutomaticSize = Enum.AutomaticSize.Y
header.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
header.BackgroundTransparency = 1
header.BorderColor3 = Color3.fromRGB(0, 0, 0)
header.BorderSizePixel = 0
header.LayoutOrder = 0
header.Size = UDim2.fromScale(1, 0)
header.Parent = section
local uIPadding = Instance.new("UIPadding")
uIPadding.Name = "UIPadding"
uIPadding.PaddingBottom = UDim.new(0, 5)
uIPadding.Parent = header
local headerText = Instance.new("TextLabel")
headerText.Name = "HeaderText"
headerText.FontFace = Font.new(
assets.interFont,
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
headerText.RichText = true
headerText.Text = HeaderFunctions.Settings.Text or HeaderFunctions.Settings.Name
headerText.TextColor3 = Color3.fromRGB(255, 255, 255)
headerText.TextSize = 16
headerText.TextTransparency = 0.3
headerText.TextWrapped = true
headerText.TextXAlignment = Enum.TextXAlignment.Left
headerText.AutomaticSize = Enum.AutomaticSize.Y
headerText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
headerText.BackgroundTransparency = 1
headerText.BorderColor3 = Color3.fromRGB(0, 0, 0)
headerText.BorderSizePixel = 0
headerText.Size = UDim2.fromScale(1, 0)
headerText.Parent = header
function HeaderFunctions:UpdateName(New)
headerText.Text = New
end
function HeaderFunctions:SetVisibility(State)
header.Visible = State
end
if Flag then
MacLib.Options[Flag] = HeaderFunctions
end
return HeaderFunctions
end
function SectionFunctions:Label(Settings, Flag)
local LabelFunctions = {Settings = Settings}
local label = Instance.new("Frame")
label.Name = "Label"
label.AutomaticSize = Enum.AutomaticSize.Y
label.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
label.BackgroundTransparency = 1
label.BorderColor3 = Color3.fromRGB(0, 0, 0)
label.BorderSizePixel = 0
label.Size = UDim2.new(1, 0, 0, 38)
label.Parent = section
local labelText = Instance.new("TextLabel")
labelText.Name = "LabelText"
labelText.FontFace = Font.new(assets.interFont)
labelText.RichText = true
labelText.Text = LabelFunctions.Settings.Text or LabelFunctions.Settings.Name
labelText.TextColor3 = Color3.fromRGB(255, 255, 255)
labelText.TextSize = 13
labelText.TextTransparency = 0.5
labelText.TextWrapped = true
labelText.TextXAlignment = Enum.TextXAlignment.Left
labelText.AutomaticSize = Enum.AutomaticSize.Y
labelText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
labelText.BackgroundTransparency = 1
labelText.BorderColor3 = Color3.fromRGB(0, 0, 0)
labelText.BorderSizePixel = 0
labelText.Size = UDim2.fromScale(1, 1)
labelText.Parent = label
function LabelFunctions:UpdateName(New)
labelText.Text = New
end
function LabelFunctions:SetVisibility(State)
label.Visible = State
end
if Flag then
MacLib.Options[Flag] = LabelFunctions
end
return LabelFunctions
end
function SectionFunctions:SubLabel(Settings, Flag)
local SubLabelFunctions = {Settings = Settings}
local subLabel = Instance.new("Frame")
subLabel.Name = "SubLabel"
subLabel.AutomaticSize = Enum.AutomaticSize.Y
subLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
subLabel.BackgroundTransparency = 1
subLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
subLabel.BorderSizePixel = 0
subLabel.Size = UDim2.new(1, 0, 0, 0)
subLabel.Parent = section
local subLabelText = Instance.new("TextLabel")
subLabelText.Name = "SubLabelText"
subLabelText.FontFace = Font.new(assets.interFont)
subLabelText.RichText = true
subLabelText.Text = SubLabelFunctions.Settings.Text or SubLabelFunctions.Settings.Name
subLabelText.TextColor3 = Color3.fromRGB(255, 255, 255)
subLabelText.TextSize = 12
subLabelText.TextTransparency = 0.7
subLabelText.TextWrapped = true
subLabelText.TextXAlignment = Enum.TextXAlignment.Left
subLabelText.AutomaticSize = Enum.AutomaticSize.Y
subLabelText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
subLabelText.BackgroundTransparency = 1
subLabelText.BorderColor3 = Color3.fromRGB(0, 0, 0)
subLabelText.BorderSizePixel = 0
subLabelText.Size = UDim2.fromScale(1, 1)
subLabelText.Parent = subLabel
function SubLabelFunctions:UpdateName(New)
subLabelText.Text = New
end
function SubLabelFunctions:SetVisibility(State)
subLabel.Visible = State
end
if Flag then
MacLib.Options[Flag] = SubLabelFunctions
end
return SubLabelFunctions
end
function SectionFunctions:Paragraph(Settings, Flag)
local ParagraphFunctions = {Settings = Settings}
local paragraph = Instance.new("Frame")
paragraph.Name = "Paragraph"
paragraph.AutomaticSize = Enum.AutomaticSize.Y
paragraph.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
paragraph.BackgroundTransparency = 1
paragraph.BorderColor3 = Color3.fromRGB(0, 0, 0)
paragraph.BorderSizePixel = 0
paragraph.Size = UDim2.new(1, 0, 0, 38)
paragraph.Parent = section
local paragraphHeader = Instance.new("TextLabel")
paragraphHeader.Name = "ParagraphHeader"
paragraphHeader.FontFace = Font.new(
assets.interFont,
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
paragraphHeader.RichText = true
paragraphHeader.Text = ParagraphFunctions.Settings.Header
paragraphHeader.TextColor3 = Color3.fromRGB(255, 255, 255)
paragraphHeader.TextSize = 15
paragraphHeader.TextTransparency = 0.4
paragraphHeader.TextWrapped = true
paragraphHeader.TextXAlignment = Enum.TextXAlignment.Left
paragraphHeader.AutomaticSize = Enum.AutomaticSize.Y
paragraphHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
paragraphHeader.BackgroundTransparency = 1
paragraphHeader.BorderColor3 = Color3.fromRGB(0, 0, 0)
paragraphHeader.BorderSizePixel = 0
paragraphHeader.Size = UDim2.fromScale(1, 0)
paragraphHeader.Parent = paragraph
local uIListLayout = Instance.new("UIListLayout")
uIListLayout.Name = "UIListLayout"
uIListLayout.Padding = UDim.new(0, 5)
uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout.Parent = paragraph
local paragraphBody = Instance.new("TextLabel")
paragraphBody.Name = "ParagraphBody"
paragraphBody.FontFace = Font.new(assets.interFont)
paragraphBody.RichText = true
paragraphBody.Text = ParagraphFunctions.Settings.Body
paragraphBody.TextColor3 = Color3.fromRGB(255, 255, 255)
paragraphBody.TextSize = 13
paragraphBody.TextTransparency = 0.5
paragraphBody.TextWrapped = true
paragraphBody.TextXAlignment = Enum.TextXAlignment.Left
paragraphBody.AutomaticSize = Enum.AutomaticSize.Y
paragraphBody.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
paragraphBody.BackgroundTransparency = 1
paragraphBody.BorderColor3 = Color3.fromRGB(0, 0, 0)
paragraphBody.BorderSizePixel = 0
paragraphBody.LayoutOrder = 1
paragraphBody.Size = UDim2.fromScale(1, 0)
paragraphBody.Parent = paragraph
function ParagraphFunctions:UpdateHeader(New)
paragraphHeader.Text = New
end
function ParagraphFunctions:UpdateBody(New)
paragraphBody.Text = New
end
function ParagraphFunctions:SetVisibility(State)
paragraph.Visible = State
end
if Flag then
MacLib.Options[Flag] = ParagraphFunctions
end
return ParagraphFunctions
end
function SectionFunctions:Divider()
local DividerFunctions = {}
local divider = Instance.new("Frame")
divider.Name = "Divider"
divider.AnchorPoint = Vector2.new(0, 1)
divider.AutomaticSize = Enum.AutomaticSize.Y
divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
divider.BackgroundTransparency = 1
divider.BorderColor3 = Color3.fromRGB(0, 0, 0)
divider.BorderSizePixel = 0
divider.Position = UDim2.fromScale(0, 1)
divider.Size = UDim2.new(1, 0, 0, 1)
divider.Parent = section
local uIPadding = Instance.new("UIPadding")
uIPadding.Name = "UIPadding"
uIPadding.PaddingBottom = UDim.new(0, 8)
uIPadding.PaddingTop = UDim.new(0, 8)
uIPadding.Parent = divider
local uIListLayout = Instance.new("UIListLayout")
uIListLayout.Name = "UIListLayout"
uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout.Parent = divider
local line = Instance.new("Frame")
line.Name = "Line"
line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
line.BackgroundTransparency = 0.9
line.BorderColor3 = Color3.fromRGB(0, 0, 0)
line.BorderSizePixel = 0
line.Size = UDim2.new(1, 0, 0, 1)
line.Parent = divider
function DividerFunctions:Remove()
divider:Destroy()
end
function DividerFunctions:SetVisibility(State)
divider.Visible = State
end
return DividerFunctions
end
function SectionFunctions:Spacer()
local SpacerFunctions = {}
local spacer = Instance.new("Frame")
spacer.Name = "Spacer"
spacer.AnchorPoint = Vector2.new(0, 1)
spacer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
spacer.BackgroundTransparency = 1
spacer.BorderColor3 = Color3.fromRGB(0, 0, 0)
spacer.BorderSizePixel = 0
spacer.Position = UDim2.fromScale(0, 1)
spacer.Parent = section
function SpacerFunctions:Remove()
spacer:Destroy()
end
function SpacerFunctions:SetVisibility(State)
spacer.Visible = State
end
return SpacerFunctions
end
return SectionFunctions
end
local function paintSelection(active)
local fade = TweenInfo.new(0.12, Enum.EasingStyle.Quad)
ThemeEditor.animate(appearance, tabSwitcher, fade, {BackgroundTransparency = active and 0.16 or 1})
tabSwitcherUIStroke.Transparency = active and 0.56 or 1
tabSwitcherName.TextTransparency = active and 0.02 or 0.24
if tabImage then tabImage.ImageTransparency = active and 0.02 or 0.34 end
elements1.Visible = active
end
local function SelectCurrentTab(instant)
appearance.settingsFallback = nil
if appearance.activeTab == tabSwitcher then
currentTab.Text = Settings.Name
return
end
if appearance.clearSelection then appearance.clearSelection(false) end
appearance.activeTab = tabSwitcher
appearance.activePage = elementsScrolling
appearance.clearSelection = paintSelection
currentTab.Text = Settings.Name
paintSelection(true)
ThemeEditor.bouncePage(appearance, not instant and elementsScrolling or nil)
end
tabContext.selectFunc = function() SelectCurrentTab(true) end
tabSwitcher.MouseButton1Click:Connect(UIThread.callback(function()
SelectCurrentTab()
end))
function TabFunctions:Select()
SelectCurrentTab()
end
function TabFunctions:InsertConfigSection(Side)
local configSection = TabFunctions:Section({ Side = "Left" })
if isStudio then
configSection:Label({Text = "Config system unavailable. (Environment isStudio)"})
return "Config system unavailable."
end
local inputPath = nil
local selectedConfig = nil
configSection:Input({
Name = "Config Name",
Placeholder = "Name",
AcceptedCharacters = "All",
Callback = function(input)
inputPath = input
end,
})
local configSelection = configSection:Dropdown({
Name = "Select Config",
Multi = false,
Required = false,
Options = MacLib:RefreshConfigList(),
Callback = function(Value)
selectedConfig = Value
end,
})
configSection:Button({
Name = "Create Config",
Callback = function()
if not inputPath or string.gsub(inputPath, " ", "") == "" then
WindowFunctions:Notify({
Title = "Interface",
Description = "Config name cannot be empty."
})
return
end
local success, returned = MacLib:SaveConfig(inputPath)
if not success then
WindowFunctions:Notify({
Title = "Interface",
Description = "Unable to save config, return error: " .. returned
})
end
WindowFunctions:Notify({
Title = "Interface",
Description = string.format("Created config %q", inputPath),
})
configSelection:ClearOptions()
configSelection:InsertOptions(MacLib:RefreshConfigList())
end,
})
configSection:Button({
Name = "Load Config",
Callback = function()
local success, returned = MacLib:LoadConfig(configSelection.Value)
if not success then
WindowFunctions:Notify({
Title = "Interface",
Description = "Unable to load config, return error: " .. returned
})
return
end
WindowFunctions:Notify({
Title = "Interface",
Description = string.format("Loaded config %q", configSelection.Value),
})
end,
})
configSection:Button({
Name = "Overwrite Config",
Callback = function()
local success, returned = MacLib:SaveConfig(configSelection.Value)
if not success then
WindowFunctions:Notify({
Title = "Interface",
Description = "Unable to overwrite config, return error: " .. returned
})
return
end
WindowFunctions:Notify({
Title = "Interface",
Description = string.format("Overwrote config %q", configSelection.Value),
})
end,
})
configSection:Button({
Name = "Refresh Config List",
Callback = function()
configSelection:ClearOptions()
configSelection:InsertOptions(MacLib:RefreshConfigList())
end,
})
local autoloadLabel
configSection:Button({
Name = "Set as autoload",
Callback = function()
local name = configSelection.Value
writefile(MacLib.Folder .. "/settings/autoload.txt", name)
autoloadLabel:UpdateName("Autoload config: " .. name)
WindowFunctions:Notify({
Title = "Interface",
Description = string.format("Set %q as autoload", name),
})
end,
})
autoloadLabel = configSection:Label({Text = "Autoload config: None"})
if isfile(MacLib.Folder .. "/settings/autoload.txt") then
local name = readfile(MacLib.Folder .. "/settings/autoload.txt")
autoloadLabel:UpdateName("Autoload config: " .. name)
end
end
elements1.Parent = content
if not appearance.activeTab or appearance.settingsFallback then
SelectCurrentTab(true)
end
return TabFunctions
end
return SectionFunctions
end
local GLOBAL_UI_PATH = "KeroAnimeCrusadersXLocal/ui_settings.json"
local _isLoadingUISettings = false
local function CaptureUISettings()
local data = { objects = {}, uiAutoScale=not _manualScale, autoSaveTheme=appearance.autoSaveTheme~=false, customThemes = ThemeEditor.writeThemes(appearance.custom) }
if appearance.draftEdited and appearance.autoSaveTheme~=false then
data.activeAppearance = ThemeEditor.writeTheme(appearance.draft)
end
if appearance.windowMoved then
local position = base.Position
data.windowPosition = {
xScale = position.X.Scale, xOffset = position.X.Offset,
yScale = position.Y.Scale, yOffset = position.Y.Offset,
}
end
data.sidebarRatio = appearance.sidebarRatio
if appearance.resizedSize then
data.windowSize = {width = appearance.resizedSize.X, height = appearance.resizedSize.Y}
end
if next(appearance.overlayPositions) then
data.overlayPositions = appearance.overlayPositions
end
local opt
if appearance.selected then
table.insert(data.objects, { type="Dropdown", flag="__maclib_theme", value=appearance.selected })
end
if _manualScale then
table.insert(data.objects, { type="Input", flag="__maclib_uiscale", value=tostring(_appliedScale) })
end
opt = MacLib.Options["__maclib_autohide"]
if opt then table.insert(data.objects, { type="Toggle", flag="__maclib_autohide", state=opt.State or false }) end
opt = MacLib.Options["__maclib_acrylicblur"]
if opt then table.insert(data.objects, { type="Toggle", flag="__maclib_acrylicblur", state=opt.State or false }) end
table.insert(data.objects, { type="Toggle", flag="__maclib_controlglow", state=appearance.controlGlow == true })
table.insert(data.objects, { type="Toggle", flag="__maclib_reducemotion", state=appearance.reduceMotion == true })
table.insert(data.objects, { type="Toggle", flag="__maclib_watermark", state=appearance.watermark == true })
opt = MacLib.Options["__maclib_togglekey"]
if opt then
local bind = opt:GetBind()
table.insert(data.objects, { type="Keybind", flag="__maclib_togglekey", bind=(typeof(bind)=="EnumItem" and bind.Name) or nil })
end
opt = MacLib.Options["__maclib_autoexecute"]
if opt and not disableAutoExecute then table.insert(data.objects, { type="Toggle", flag="__maclib_autoexecute", state=opt.State or false }) end
opt = MacLib.Options["__maclib_autorejoin"]
if opt then table.insert(data.objects, { type="Toggle", flag="__maclib_autorejoin", state=opt.State or false }) end
return data
end
function WindowFunctions:GetUISettings()
return CaptureUISettings()
end
local function SaveGlobalUISettings()
if _isLoadingUISettings then return end
local data = CaptureUISettings()
if type(Settings.OnUISettingsChanged) == "function" then
Settings.OnUISettingsChanged(data)
end
if isStudio or type(writefile) ~= "function" then return false end
if type(isfolder) == "function" and type(makefolder) == "function" then
local ok, exists = pcall(isfolder, "KeroAnimeCrusadersXLocal")
if ok and not exists then pcall(makefolder, "KeroAnimeCrusadersXLocal") end
end
local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
if not ok then return false end
local saved, result = pcall(writefile, GLOBAL_UI_PATH, encoded)
return saved and result ~= false
end
appearance.persistUI = SaveGlobalUISettings
local function LoadGlobalUISettings()
local decoded = Settings.UISettings
if type(decoded) ~= "table" then
if type(readfile) ~= "function" then return end
local raw
local readOk = pcall(function() raw = readfile(GLOBAL_UI_PATH) end)
if not readOk or type(raw) ~= "string" or raw == "" then return end
local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
if not ok or type(data) ~= "table" then return end
decoded = data
end
appearance.autoSaveTheme=decoded.autoSaveTheme~=false
if appearance.autoSaveControl then appearance.autoSaveControl:UpdateState(appearance.autoSaveTheme) end
savedAutoScale=decoded.uiAutoScale
if type(decoded.windowSize) == "table" then
local width, height = tonumber(decoded.windowSize.width), tonumber(decoded.windowSize.height)
if width and width == width and height and height == height then
appearance.resizedSize = Vector2.new(math.clamp(width, 600, 1280), math.clamp(height, 400, 900))
WindowFunctions:SetSize(UDim2.fromOffset(appearance.resizedSize.X, appearance.resizedSize.Y))
end
end
if type(decoded.windowPosition) == "table" then
local position = decoded.windowPosition
local sx, ox = tonumber(position.xScale), tonumber(position.xOffset)
local sy, oy = tonumber(position.yScale), tonumber(position.yOffset)
if sx and math.abs(sx) < math.huge and ox and math.abs(ox) < math.huge
and sy and math.abs(sy) < math.huge and oy and math.abs(oy) < math.huge then
base.Position = UDim2.new(sx, ox, sy, oy)
appearance.windowMoved = true
task.defer(clampWindowToViewport)
end
end
local ratio = tonumber(decoded.sidebarRatio)
if ratio and ratio == ratio then
appearance.sidebarRatio = math.clamp(ratio, 0.20, 0.38)
sidebar.Size = UDim2.fromScale(appearance.sidebarRatio, 1)
content.Size = UDim2.fromScale(1 - appearance.sidebarRatio, 1)
end
if type(decoded.overlayPositions) == "table" then
for _, key in ipairs({"circle", "watermark"}) do
local position = decoded.overlayPositions[key]
if type(position) == "table" then
local x, y = tonumber(position.x), tonumber(position.y)
if x and math.abs(x) < math.huge and y and math.abs(y) < math.huge then
appearance.overlayPositions[key] = {x = x, y = y}
end
end
end
end
appearance.custom = ThemeEditor.readThemes(decoded.customThemes)
if next(appearance.custom) then ThemeEditor.refreshOptions(appearance) end
local loaders = {
Dropdown = function(o)
local option = MacLib.Options[o.flag]
if not option or not o.value then return end
if o.flag ~= "__maclib_theme" or option:IsOption(o.value) then option:UpdateSelection(o.value) end
end,
Slider   = function(o) if MacLib.Options[o.flag] and o.value then MacLib.Options[o.flag]:UpdateValue(tonumber(o.value) or o.value) end end,
Input = function(o)
if o.flag ~= "__maclib_uiscale" then return end
local scale = tonumber(o.value)
if not scale or scale ~= scale then return end
scale = math.clamp(scale, 0.5, 2.0)
WindowFunctions:SetScale(scale)
local option = MacLib.Options[o.flag]
if option then option:UpdateText(tostring(scale), true) end
end,
Toggle   = function(o) if MacLib.Options[o.flag] and o.state ~= nil then MacLib.Options[o.flag]:UpdateState(o.state) end end,
Keybind  = function(o) if MacLib.Options[o.flag] and o.bind   then MacLib.Options[o.flag]:Bind(Enum.KeyCode[o.bind]) end end,
}
local loaded = {}
local objects = type(decoded.objects) == "table" and decoded.objects or {}
for _, o in pairs(objects) do
if type(o) == "table" and ThemeEditor.isGlobalFlag(o.flag) and loaders[o.type] then
if pcall(loaders[o.type], o) then loaded[o.flag] = true end
end
end
local restored = ThemeEditor.readTheme(decoded.activeAppearance, theme)
if restored then
appearance.draft = ThemeEditor.makeDraft(restored)
appearance.draftEdited = true
WindowFunctions:SetTheme(restored)
if appearance.refreshEditor then appearance.refreshEditor() end
if appearance.refreshWeather then appearance.refreshWeather() end
end
local blurOpt = MacLib.Options["__maclib_acrylicblur"]
if loaded["__maclib_acrylicblur"] and blurOpt then
pcall(function() WindowFunctions:SetAcrylicBlurState(blurOpt.State) end)
end
local keybindOpt = MacLib.Options["__maclib_togglekey"]
if loaded["__maclib_togglekey"] and keybindOpt then
local bind = keybindOpt:GetBind()
if typeof(bind) == "EnumItem" then
pcall(function() WindowFunctions:SetKeybind(bind) end)
end
end
local aeOpt = MacLib.Options["__maclib_autoexecute"]
if not disableAutoExecute and loaded["__maclib_autoexecute"] and aeOpt then
pcall(function() _autoExecApply(aeOpt.State == true) end)
end
local arOpt = MacLib.Options["__maclib_autorejoin"]
if loaded["__maclib_autorejoin"] and arOpt then
pcall(function() _autoRejoinApply(arOpt.State == true) end)
end
end
local MenuKeybind = Settings.Keybind or Enum.KeyCode.RightControl
do
appearance.selected = type(Settings.Theme) == "string" and Themes[Settings.Theme] and Settings.Theme
or (type(Settings.Theme) ~= "table" and "Dark" or nil)
appearance.draft = ThemeEditor.makeDraft(theme)
local tg = WindowFunctions:TabGroup()
local settingsTab = tg:Tab({ Name = "UI Settings", Icon = "settings" })
settingsTabFunctions = settingsTab
appearance.settingsFallback = true
local themeSection = settingsTab:Section({ Name = "Appearance", Side = "Left", Collapsible = true })
appearance.dropdown = themeSection:Dropdown({
Name = "Preset",
Search = true,
Required = true,
PreviewPalette = function(name)
local theme = appearance.custom[name] or Themes[name]
return theme and ThemeEditor.palette(theme)
end,
Options = table.clone(ThemeEditor.presets),
Default = table.find(ThemeEditor.presets, appearance.selected),
Callback = function(value)
if not value or not (Themes[value] or appearance.custom[value]) then return end
appearance.selected = value
appearance.pendingWallpaper = nil
appearance.pendingIcon = nil
appearance.pendingWeatherIcon = nil
appearance.draftEdited = nil
if appearance.draftSave then
task.cancel(appearance.draftSave)
appearance.draftSave = nil
end
WindowFunctions:SetTheme(value)
appearance.draft = ThemeEditor.makeDraft(theme)
if appearance.refreshEditor then appearance.refreshEditor() end
if appearance.refreshWeather then appearance.refreshWeather() end
if not appearance.updatingDropdown then SaveGlobalUISettings() end
end,
}, "__maclib_theme")
appearance.dropdown.IgnoreConfig = true
do
local editor
editor = settingsTab:Section({Name = "Theme Workshop", Side = "Right", Collapsible = true, Collapsed = true, ThemePreview = true,
OnExpand = function()
if appearance.refreshEditor then return end
ThemeEditor.build(editor, appearance, WindowFunctions, SaveGlobalUISettings)
end,
})
end
do
local weatherSection
weatherSection = settingsTab:Section({Name = "Weather", Side = "Right", Collapsible = true, Collapsed = true,
OnExpand = function()
if appearance.refreshWeather then return end
ThemeEditor.buildWeather(weatherSection, appearance, WindowFunctions, SaveGlobalUISettings)
end,
})
end
ThemeShare.Build(settingsTab:Section({Name="Theme Sharing",Side="Left",Collapsible=true,Collapsed=false}),appearance,WindowFunctions,SaveGlobalUISettings)
local displaySection = settingsTab:Section({ Name = "Display", Side = "Right" })
local automaticScaleText = string.format("%.2f", _appliedScale):gsub("0+$", ""):gsub("%.$", "")
autoScaleToggle=displaySection:Toggle({Name="Auto UI Scale",Default=not _manualScale,Callback=function(value)
_manualScale=value~=true
if not _manualScale then applyAutomaticScale() end
SaveGlobalUISettings()
end})
displaySection:Input({
Name = "UI Scale",
Default = automaticScaleText,
CharacterLimit = 4,
AcceptedCharacters = function(value)
local cleaned = value:gsub("[^%d%.]", "")
local dotCount = 0
cleaned = cleaned:gsub("%.", function()
dotCount = dotCount + 1
return dotCount == 1 and "." or ""
end)
return cleaned:sub(1, 4)
end,
Callback = function(value)
local n = tonumber(value)
if n then
WindowFunctions:SetScale(math.clamp(n, 0.5, 2.0))
end
SaveGlobalUISettings()
end,
}, "__maclib_uiscale")
displaySection:Toggle({
Name = "Auto-hide",
Default = false,
Callback = function(state)
if state then
task.defer(function()
if _isLoadingUISettings then task.wait(0.25) end
local option = MacLib.Options["__maclib_autohide"]
if option and option.State then
WindowFunctions:SetState(false)
end
end)
end
SaveGlobalUISettings()
end,
}, "__maclib_autohide")
displaySection:Toggle({
Name = "Acrylic Blur",
Default = acrylicBlur,
Callback = function(state)
WindowFunctions:SetAcrylicBlurState(state)
SaveGlobalUISettings()
end,
}, "__maclib_acrylicblur")
displaySection:Toggle({
Name = "Control Glow",
Default = false,
Callback = function(state)
ThemeEditor.setControlGlow(appearance, state)
SaveGlobalUISettings()
end,
}, "__maclib_controlglow").IgnoreConfig = true
displaySection:Toggle({
Name = "Reduce Control Motion",
Default = false,
Callback = function(state)
appearance.reduceMotion = state == true
if state then ThemeEditor.bouncePage(appearance) end
ThemeEditor.updateWeatherAnimation(appearance)
SaveGlobalUISettings()
end,
}, "__maclib_reducemotion").IgnoreConfig = true
displaySection:Toggle({
Name = "Watermark",
Default = false,
Callback = function(state)
appearance.watermark = state == true
if appearance.showWatermark then appearance.showWatermark() end
SaveGlobalUISettings()
end,
}, "__maclib_watermark").IgnoreConfig = true
displaySection:Keybind({
Name = "Minimize Bind",
Default = MenuKeybind,
Callback = function(key)
MenuKeybind = key
WindowFunctions:SetKeybind(key)
SaveGlobalUISettings()
end,
}, "__maclib_togglekey")
end
function WindowFunctions:Notify(Settings)
local NotificationFunctions = {}
local notification = Instance.new("Frame")
notification.Name = "Notification"
notification.AnchorPoint = Vector2.new(0.5, 0.5)
notification.AutomaticSize = Enum.AutomaticSize.Y
notification.BackgroundColor3 = theme.base
notification.BackgroundTransparency = acrylicBlur and theme.baseTrans or 0
notification.BorderColor3 = Color3.fromRGB(0, 0, 0)
notification.BorderSizePixel = 0
notification.Position = UDim2.fromScale(0.5, 0.5)
notification.Size = UDim2.fromOffset(Settings.SizeX or 250, 0)
notification.Parent = notifications
local notificationUIStroke = Instance.new("UIStroke")
notificationUIStroke.Name = "NotificationUIStroke"
notificationUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
notificationUIStroke.Color = theme.stroke
notificationUIStroke.Transparency = theme.strokeTrans or 0.80
notificationUIStroke.Parent = notification
ThemeEditor.bind(appearance, notification, "panel")
ThemeEditor.bind(appearance, notificationUIStroke, "line")
local notificationUICorner = Instance.new("UICorner")
notificationUICorner.Name = "NotificationUICorner"
notificationUICorner.CornerRadius = UDim.new(0, 10)
notificationUICorner.Parent = notification
local notifGradientFrame = Instance.new("Frame")
notifGradientFrame.Name = "NotifGradientFrame"
notifGradientFrame.Size = UDim2.fromScale(1, 1)
notifGradientFrame.BackgroundColor3 = theme.stroke
notifGradientFrame.BackgroundTransparency = 1
notifGradientFrame.BorderSizePixel = 0
notifGradientFrame.ZIndex = 0
notifGradientFrame.Parent = notification
local notifGradientCorner = Instance.new("UICorner")
notifGradientCorner.CornerRadius = UDim.new(0, 10)
notifGradientCorner.Parent = notifGradientFrame
local notifGradient = Instance.new("UIGradient")
notifGradient.Rotation = 135
notifGradient.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0,    theme.gradientStart or 0.72),
NumberSequenceKeypoint.new(0.50, 1),
NumberSequenceKeypoint.new(1,    1),
})
notifGradient.Parent = notifGradientFrame
local notificationUIScale = Instance.new("UIScale")
notificationUIScale.Name = "NotificationUIScale"
notificationUIScale.Parent = notification
notificationUIScale.Scale = 0
local notificationInformation = Instance.new("Frame")
notificationInformation.Name = "NotificationInformation"
notificationInformation.AutomaticSize = Enum.AutomaticSize.Y
notificationInformation.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
notificationInformation.BackgroundTransparency = 1
notificationInformation.BorderColor3 = Color3.fromRGB(0, 0, 0)
notificationInformation.BorderSizePixel = 0
notificationInformation.Size = UDim2.fromScale(1, 1)
local notificationTitle = Instance.new("TextLabel")
notificationTitle.Name = "NotificationTitle"
notificationTitle.FontFace = Font.new(
assets.interFont,
Enum.FontWeight.SemiBold,
Enum.FontStyle.Normal
)
notificationTitle.RichText = true
notificationTitle.Text = Settings.Title
notificationTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
notificationTitle.TextSize = 13
notificationTitle.TextTransparency = 0.2
notificationTitle.TextTruncate = Enum.TextTruncate.SplitWord
notificationTitle.TextXAlignment = Enum.TextXAlignment.Left
notificationTitle.TextYAlignment = Enum.TextYAlignment.Top
notificationTitle.AutomaticSize = Enum.AutomaticSize.XY
notificationTitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
notificationTitle.BackgroundTransparency = 1
notificationTitle.BorderColor3 = Color3.fromRGB(0, 0, 0)
notificationTitle.BorderSizePixel = 0
notificationTitle.Size = UDim2.new(1, -12, 0, 0)
local notificationTitleUIPadding = Instance.new("UIPadding")
notificationTitleUIPadding.Name = "NotificationTitleUIPadding"
notificationTitleUIPadding.PaddingRight = UDim.new(0, 25)
notificationTitleUIPadding.Parent = notificationTitle
notificationTitle.Parent = notificationInformation
local notificationDescription = Instance.new("TextLabel")
notificationDescription.Name = "NotificationDescription"
notificationDescription.FontFace = Font.new(
assets.interFont,
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
notificationDescription.Text = Settings.Description
notificationDescription.TextColor3 = Color3.fromRGB(255, 255, 255)
notificationDescription.TextSize = 11
notificationDescription.TextTransparency = 0.5
notificationDescription.TextWrapped = true
notificationDescription.RichText = true
notificationDescription.TextXAlignment = Enum.TextXAlignment.Left
notificationDescription.TextYAlignment = Enum.TextYAlignment.Top
notificationDescription.AutomaticSize = Enum.AutomaticSize.XY
notificationDescription.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
notificationDescription.BackgroundTransparency = 1
notificationDescription.BorderColor3 = Color3.fromRGB(0, 0, 0)
notificationDescription.BorderSizePixel = 0
notificationDescription.Size = UDim2.new(1, -12, 0, 0)
local notificationDescriptionUIPadding = Instance.new("UIPadding")
notificationDescriptionUIPadding.Name = "NotificationDescriptionUIPadding"
notificationDescriptionUIPadding.PaddingRight = UDim.new(0, 25)
notificationDescriptionUIPadding.PaddingTop = UDim.new(0, 17)
notificationDescriptionUIPadding.Parent = notificationDescription
notificationDescription.Parent = notificationInformation
local notificationUIPadding = Instance.new("UIPadding")
notificationUIPadding.Name = "NotificationUIPadding"
notificationUIPadding.PaddingBottom = UDim.new(0, 12)
notificationUIPadding.PaddingLeft = UDim.new(0, 10)
notificationUIPadding.PaddingRight = UDim.new(0, 10)
notificationUIPadding.PaddingTop = UDim.new(0, 10)
notificationUIPadding.Parent = notificationInformation
notificationInformation.Parent = notification
local notificationControls = Instance.new("Frame")
notificationControls.Name = "NotificationControls"
notificationControls.AutomaticSize = Enum.AutomaticSize.Y
notificationControls.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
notificationControls.BackgroundTransparency = 1
notificationControls.BorderColor3 = Color3.fromRGB(0, 0, 0)
notificationControls.BorderSizePixel = 0
notificationControls.Size = UDim2.fromScale(1, 1)
local interactable = Instance.new("TextButton")
interactable.Name = "Interactable"
interactable.FontFace = Font.new(assets.interFont)
interactable.Text = "✓"
interactable.TextColor3 = Color3.fromRGB(255, 255, 255)
interactable.TextSize = 17
interactable.TextTransparency = 0.2
interactable.AnchorPoint = Vector2.new(1, 0.5)
interactable.AutomaticSize = Enum.AutomaticSize.XY
interactable.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
interactable.BackgroundTransparency = 1
interactable.BorderColor3 = Color3.fromRGB(0, 0, 0)
interactable.BorderSizePixel = 0
interactable.LayoutOrder = 1
interactable.Position = UDim2.fromScale(1, 0.5)
interactable.Parent = notificationControls
local uIPadding = Instance.new("UIPadding")
uIPadding.Name = "UIPadding"
uIPadding.PaddingBottom = UDim.new(0, 6)
uIPadding.PaddingRight = UDim.new(0, 13)
uIPadding.PaddingTop = UDim.new(0, 6)
uIPadding.Parent = notificationControls
notificationControls.Parent = notification
local tweens = {
In = Tween(notificationUIScale, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
Scale = Settings.Scale or 1
}),
Out = Tween(notificationUIScale, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
Scale = 0
}),
}
local styles = {
None = function() interactable:Destroy() end,
Confirm = function() interactable.Text = "✓" end,
Cancel = function() interactable.Text = "✗" end
}
local style = styles[Settings.Style] or function() interactable:Destroy() end
style()
if interactable then
interactable.MouseButton1Click:Connect(UIThread.callback(function()
NotificationFunctions:Cancel()
if Settings.Callback then
task.spawn(Settings.Callback)
end
end))
end
local AnimateNotification = task.spawn(function()
tweens.In:Play()
Settings.Lifetime = Settings.Lifetime or 3
if Settings.Lifetime ~= 0 then
task.wait(Settings.Lifetime)
local out = tweens.Out
out:Play()
out.Completed:Wait()
notification:Destroy()
end
end)
function NotificationFunctions:UpdateTitle(New)
notificationTitle.Text = New
end
function NotificationFunctions:UpdateDescription(New)
notificationDescription.Text = New
end
function NotificationFunctions:Resize(X)
local targ = X or 250
notification.Size = UDim2.fromOffset(targ, 0)
end
function NotificationFunctions:Cancel()
task.cancel(AnimateNotification)
local out = tweens.Out
out:Play()
out.Completed:Wait()
notification:Destroy()
end
return NotificationFunctions
end
function WindowFunctions:Dialog(Settings)
local DialogFunctions = {}
local dialogCanvas = Instance.new("CanvasGroup")
dialogCanvas.Name = "DialogCanvas"
dialogCanvas.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
dialogCanvas.BackgroundTransparency = 1
dialogCanvas.BorderColor3 = Color3.fromRGB(0, 0, 0)
dialogCanvas.BorderSizePixel = 0
dialogCanvas.Size = UDim2.fromScale(1, 1)
dialogCanvas.GroupTransparency = 1
dialogCanvas.Parent = base
local dialog = Instance.new("Frame")
dialog.Name = "Dialog"
dialog.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
dialog.BackgroundTransparency = 0.5
dialog.BorderColor3 = Color3.fromRGB(0, 0, 0)
dialog.BorderSizePixel = 0
dialog.Size = UDim2.fromScale(1, 1)
local dialogUICorner = Instance.new("UICorner")
dialogUICorner.Name = "BaseUICorner"
dialogUICorner.CornerRadius = UDim.new(0, 10)
dialogUICorner.Parent = dialog
local prompt = Instance.new("Frame")
prompt.Name = "Prompt"
prompt.AnchorPoint = Vector2.new(0.5, 0.5)
prompt.AutomaticSize = Enum.AutomaticSize.Y
prompt.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
prompt.BorderColor3 = Color3.fromRGB(0, 0, 0)
prompt.BorderSizePixel = 0
prompt.Position = UDim2.fromScale(0.5, 0.5)
prompt.Size = UDim2.fromOffset(280, 0)
local promptUIScale = Instance.new("UIScale")
promptUIScale.Name = "BaseUIScale"
promptUIScale.Parent = prompt
promptUIScale.Scale = 0.95
local globalSettingsUIStroke = Instance.new("UIStroke")
globalSettingsUIStroke.Name = "GlobalSettingsUIStroke"
globalSettingsUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
globalSettingsUIStroke.Color = Color3.fromRGB(255, 255, 255)
globalSettingsUIStroke.Transparency = 0.9
globalSettingsUIStroke.Parent = prompt
local globalSettingsUICorner = Instance.new("UICorner")
globalSettingsUICorner.Name = "GlobalSettingsUICorner"
globalSettingsUICorner.CornerRadius = UDim.new(0, 10)
globalSettingsUICorner.Parent = prompt
local globalSettingsUIPadding = Instance.new("UIPadding")
globalSettingsUIPadding.Name = "GlobalSettingsUIPadding"
globalSettingsUIPadding.PaddingBottom = UDim.new(0, 20)
globalSettingsUIPadding.PaddingLeft = UDim.new(0, 20)
globalSettingsUIPadding.PaddingRight = UDim.new(0, 20)
globalSettingsUIPadding.PaddingTop = UDim.new(0, 20)
globalSettingsUIPadding.Parent = prompt
local paragraph = Instance.new("Frame")
paragraph.Name = "Paragraph"
paragraph.AutomaticSize = Enum.AutomaticSize.Y
paragraph.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
paragraph.BackgroundTransparency = 1
paragraph.BorderColor3 = Color3.fromRGB(0, 0, 0)
paragraph.BorderSizePixel = 0
paragraph.Size = UDim2.new(1, 0, 0, 38)
local paragraphHeader = Instance.new("TextLabel")
paragraphHeader.Name = "ParagraphHeader"
paragraphHeader.FontFace = Font.new(
assets.interFont,
Enum.FontWeight.Medium,
Enum.FontStyle.Normal
)
paragraphHeader.RichText = true
paragraphHeader.Text = Settings.Title
paragraphHeader.TextColor3 = Color3.fromRGB(255, 255, 255)
paragraphHeader.TextSize = 18
paragraphHeader.TextTransparency = 0.4
paragraphHeader.TextWrapped = true
paragraphHeader.AutomaticSize = Enum.AutomaticSize.Y
paragraphHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
paragraphHeader.BackgroundTransparency = 1
paragraphHeader.BorderColor3 = Color3.fromRGB(0, 0, 0)
paragraphHeader.BorderSizePixel = 0
paragraphHeader.Size = UDim2.fromScale(1, 0)
paragraphHeader.Parent = paragraph
local uIListLayout = Instance.new("UIListLayout")
uIListLayout.Name = "UIListLayout"
uIListLayout.Padding = UDim.new(0, 15)
uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout.Parent = paragraph
local paragraphBody = Instance.new("TextLabel")
paragraphBody.Name = "ParagraphBody"
paragraphBody.FontFace = Font.new(assets.interFont)
paragraphBody.RichText = true
paragraphBody.Text = Settings.Description
paragraphBody.TextColor3 = Color3.fromRGB(255, 255, 255)
paragraphBody.TextSize = 14
paragraphBody.TextTransparency = 0.5
paragraphBody.TextWrapped = true
paragraphBody.AutomaticSize = Enum.AutomaticSize.Y
paragraphBody.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
paragraphBody.BackgroundTransparency = 1
paragraphBody.BorderColor3 = Color3.fromRGB(0, 0, 0)
paragraphBody.BorderSizePixel = 0
paragraphBody.LayoutOrder = 1
paragraphBody.Size = UDim2.fromScale(1, 0)
paragraphBody.Parent = paragraph
paragraph.Parent = prompt
local interactions = Instance.new("Frame")
interactions.Name = "Interactions"
interactions.AutomaticSize = Enum.AutomaticSize.Y
interactions.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
interactions.BackgroundTransparency = 1
interactions.BorderColor3 = Color3.fromRGB(0, 0, 0)
interactions.BorderSizePixel = 0
interactions.LayoutOrder = 1
interactions.Size = UDim2.fromScale(1, 0)
local uIListLayout1 = Instance.new("UIListLayout")
uIListLayout1.Name = "UIListLayout"
uIListLayout1.Padding = UDim.new(0, 10)
uIListLayout1.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout1.Parent = interactions
local uIPadding = Instance.new("UIPadding")
uIPadding.Name = "UIPadding"
uIPadding.PaddingTop = UDim.new(0, 20)
uIPadding.Parent = interactions
interactions.Parent = prompt
local uIListLayout2 = Instance.new("UIListLayout")
uIListLayout2.Name = "UIListLayout"
uIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
uIListLayout2.Parent = prompt
prompt.Parent = dialog
ThemeEditor.bind(appearance, prompt, "panel")
ThemeEditor.bind(appearance, globalSettingsUIStroke, "line")
dialog.Parent = dialogCanvas
local canvasIn = Tween(dialogCanvas, TweenInfo.new(0.1, Enum.EasingStyle.Sine), { GroupTransparency = 0 })
local canvasOut = Tween(dialogCanvas, TweenInfo.new(0.1, Enum.EasingStyle.Sine), { GroupTransparency = 1 })
local scaleIn = Tween(promptUIScale, TweenInfo.new(0.1, Enum.EasingStyle.Sine), { Scale = 1 })
local scaleOut = Tween(promptUIScale, TweenInfo.new(0.1, Enum.EasingStyle.Sine), { Scale = 0.95 })
local function dialogIn()
canvasIn:Play()
scaleIn:Play()
canvasIn.Completed:Wait()
dialog.Parent = base
end
local function dialogOut()
if not dialog.Parent then return end
dialog.Parent = dialogCanvas
canvasOut:Play()
scaleOut:Play()
canvasOut.Completed:Wait()
dialogCanvas:Destroy()
end
for _, v in pairs(Settings.Buttons) do
local button = Instance.new("TextButton")
button.Name = "Button"
button.FontFace = Font.new(assets.interFont)
button.Text = v.Name
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 15
button.TextTransparency = 0.5
button.TextTruncate = Enum.TextTruncate.AtEnd
button.AutoButtonColor = false
button.AutomaticSize = Enum.AutomaticSize.Y
button.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
button.BorderColor3 = Color3.fromRGB(0, 0, 0)
button.BorderSizePixel = 0
button.Size = UDim2.fromScale(1, 0)
local uIPadding1 = Instance.new("UIPadding")
uIPadding1.Name = "UIPadding"
uIPadding1.PaddingBottom = UDim.new(0, 9)
uIPadding1.PaddingLeft = UDim.new(0, 10)
uIPadding1.PaddingRight = UDim.new(0, 10)
uIPadding1.PaddingTop = UDim.new(0, 9)
uIPadding1.Parent = button
local baseUICorner1 = Instance.new("UICorner")
baseUICorner1.Name = "BaseUICorner"
baseUICorner1.CornerRadius = UDim.new(0, 10)
baseUICorner1.Parent = button
button.Parent = interactions
local TweenSettings = {
DefaultTransparency = 0,
DefaultTransparency2 = 0.5,
HoverTransparency = 0.3,
HoverTransparency2 = 0.6,
EasingStyle = Enum.EasingStyle.Sine
}
local function ChangeState(State)
if State == "Idle" then
Tween(button, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
BackgroundTransparency = TweenSettings.DefaultTransparency,
TextTransparency = TweenSettings.DefaultTransparency2
}):Play()
elseif State == "Hover" then
Tween(button, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
BackgroundTransparency = TweenSettings.HoverTransparency,
TextTransparency = TweenSettings.HoverTransparency2
}):Play()
end
end
button.MouseButton1Click:Connect(UIThread.callback(function()
if dialogCanvas.GroupTransparency ~= 0 then return end
if v.Callback then
v.Callback()
end
dialogOut()
end))
button.MouseEnter:Connect(UIThread.callback(function()
ChangeState("Hover")
end))
button.MouseLeave:Connect(UIThread.callback(function()
ChangeState("Idle")
end))
end
dialogIn()
function DialogFunctions:UpdateTitle(New)
paragraphHeader.Text = New
end
function DialogFunctions:UpdateDescription(New)
paragraphBody.Text = New
end
function DialogFunctions:Cancel()
dialogOut()
end
return DialogFunctions
end
function WindowFunctions:SetNotificationsState(State)
notifications.Visible = State
end
function WindowFunctions:GetNotificationsState(State)
return notifications.Visible
end
function WindowFunctions:SetState(State)
if windowState == State then return end
windowState = State
base.Visible = State
local page = State and not appearance.resizing and appearance.activePage or nil
ThemeEditor.bouncePage(appearance, page, true)
end
function WindowFunctions:GetState()
return windowState
end
function WindowFunctions:GetCurrentTab()
return currentTab.Text
end
function WindowFunctions:IsTabSelected(name)
return windowState == true and currentTab.Text == tostring(name)
end
local onUnloadCallback
function WindowFunctions:Unload()
if unloaded then return end
unloaded = true
disconnectServices()
if appearance.draftSave then
task.cancel(appearance.draftSave)
appearance.draftSave = nil
SaveGlobalUISettings()
end
if _keyTimerConn then
_keyTimerConn:Disconnect()
_keyTimerConn = nil
end
if onUnloadCallback then
onUnloadCallback()
end
if _viewportConnection then
_viewportConnection:Disconnect()
_viewportConnection = nil
end
if compactGui then
pcall(function() compactGui:Destroy() end)
compactGui = nil
end
macLib:Destroy()
unloaded = true
end
function WindowFunctions.onUnloaded(callback)
onUnloadCallback = callback
end
local function ToggleMenu()
WindowFunctions:SetState(not WindowFunctions:GetState())
end
ConnectService(UserInputService.InputEnded, UIThread.callback(function(inp, gpe)
if gpe then return end
if inp.KeyCode == MenuKeybind then
ToggleMenu()
end
end))
minimize.MouseButton1Click:Connect(UIThread.callback(ToggleMenu))
lixLogo.MouseButton1Click:Connect(UIThread.callback(ToggleMenu))
exit.MouseButton1Click:Connect(UIThread.callback(function()
WindowFunctions:Dialog({
Title = Settings.Title,
Description = "Are you sure you want to exit the menu? You will lose any unsaved configurations.",
Buttons = {
{
Name = "Confirm",
Callback = function()
WindowFunctions:Unload()
end,
},
{
Name = "Cancel"
}
}
})
end))
function WindowFunctions:SetKeybind(Keycode)
MenuKeybind = Keycode
end
function WindowFunctions:SetAcrylicBlurState(State)
acrylicBlur = State
base.BackgroundTransparency = ThemeEditor.windowTransparency(theme, State)
ThemeEditor.setAcrylic(appearance, State)
if appearance.paintOverlay then appearance.paintOverlay() end
UpdateOrientation(true)
end
function WindowFunctions:GetAcrylicBlurState()
return acrylicBlur
end
function WindowFunctions:SetAcrylicTransparency(value)
if value == nil then
appearance.acrylicTransparency = nil
else
local n = tonumber(value)
if n then
appearance.acrylicTransparency = math.clamp(n, 0, 1)
end
end
UpdateOrientation(true)
end
function WindowFunctions:GetAcrylicTransparency()
return appearance.acrylicTransparency
end
local function _SetUserInfoState(State)
lixLogo.Visible = true
gameTitle.Text = Settings.Title or ""
gameTitle.Visible = gameTitle.Text ~= ""
end
local showUserInfo
if Settings.ShowUserInfo ~= nil then
showUserInfo = Settings.ShowUserInfo
else
showUserInfo = true
end
_SetUserInfoState(showUserInfo)
function WindowFunctions:SetUserInfoState(State)
_SetUserInfoState(State)
end
function WindowFunctions:GetUserInfoState(State)
return showUserInfo
end
function WindowFunctions:SetSize(Size)
_windowBaseSize = Size
base.Size = Size
if appearance.WallpaperWidth then appearance.FitWallpaper(appearance.WallpaperWidth,appearance.WallpaperHeight,Size.X.Offset) end
applyAutomaticScale()
task.defer(clampWindowToViewport)
end
function WindowFunctions:GetSize(Size)
return base.Size
end
function WindowFunctions:SetScale(Scale)
_manualScale = true
if autoScaleToggle and autoScaleToggle:GetState() then autoScaleToggle:UpdateState(false) end
baseUIScale.Scale = Scale
_appliedScale = Scale
if appearance.WallpaperWidth then appearance.FitWallpaper(appearance.WallpaperWidth,appearance.WallpaperHeight,_windowBaseSize.X.Offset) end
task.defer(clampWindowToViewport)
end
function WindowFunctions:GetScale()
return _appliedScale
end
_isLoadingUISettings = true
ThemeEditor.apply(appearance, theme)
windowState = true
LoadGlobalUISettings()
if savedAutoScale~=nil then _manualScale=savedAutoScale~=true end
if autoScaleToggle then autoScaleToggle:UpdateState(not _manualScale) end
_isLoadingUISettings = false
if appearance.autoSaveTheme~=false then ThemeShare.AutoSave(appearance);appearance.draftEdited=true;SaveGlobalUISettings() end
applyAutomaticScale()
ThemeEditor.addResizeGrip(appearance, base, getViewportSize, function(size, origin, scale)
appearance.resizedSize = size
_windowBaseSize = UDim2.fromOffset(size.X, size.Y)
appearance.windowMoved = true
base.Size = _windowBaseSize
base.Position = UDim2.fromOffset(origin.X + size.X * scale / 2, origin.Y + size.Y * scale / 2)
if appearance.WallpaperWidth then appearance.FitWallpaper(appearance.WallpaperWidth,appearance.WallpaperHeight,size.X) end
end, SaveGlobalUISettings)
local _keyTimerConn = nil
local _lastKeyExpiresAt = nil
local _lastKeyTier = nil
function WindowFunctions:SetKeyTimer(expiresAt, tier)
_lastKeyExpiresAt = expiresAt
_lastKeyTier = tier
if _keyTimerConn then
_keyTimerConn:Disconnect()
_keyTimerConn = nil
end
local access = tier == "Premium" and "Premium" or "Free"
local prefix = "Access: " .. access
if expiresAt == nil or expiresAt == "" then
keyTimerInfoLabel:UpdateName(prefix)
return
end
local function parseCompact(value)
if type(value) ~= "string" then
return nil
end
local month, day, year, hour, minute =
value:match("^(%d+)/(%d+)/(%d+)_(%d+):(%d+)$")
if not month then
return nil
end
year = tonumber(year)
if year < 100 then
year = 2000 + year
end
return os.time({
year = year,
month = tonumber(month),
day = tonumber(day),
hour = tonumber(hour),
min = tonumber(minute),
sec = 0
})
end
local function parseISO(value)
if type(value) ~= "string" then
return nil
end
local year, month, day, hour, minute, second =
value:match("^(%d+)-(%d+)-(%d+)T(%d+):(%d+):([%d%.]+)")
if not year then
return nil
end
return os.time({
year = tonumber(year),
month = tonumber(month),
day = tonumber(day),
hour = tonumber(hour),
min = tonumber(minute),
sec = math.floor(tonumber(second))
})
end
local expiry
if type(expiresAt) == "number" then
if expiresAt == 0
or expiresAt == -1
or expiresAt == math.huge
then
keyTimerInfoLabel:UpdateName(prefix)
return
end
expiry = expiresAt
elseif type(expiresAt) == "string" then
expiry = parseCompact(expiresAt) or parseISO(expiresAt)
end
if not expiry then
keyTimerInfoLabel:UpdateName("Key expiry unavailable")
return
end
local function formatRemaining(seconds)
seconds = math.floor(seconds)
if seconds <= 0 then
return "Key expired"
end
local days = math.floor(seconds / 86400)
local hours = math.floor((seconds % 86400) / 3600)
local minutes = math.floor((seconds % 3600) / 60)
local secs = seconds % 60
if days > 0 then
return string.format("%s · %dd %dh left", prefix, days, hours)
elseif hours > 0 then
return string.format("%s · %dh %dm left", prefix, hours, minutes)
else
return string.format("%s · %dm %ds left", prefix, minutes, secs)
end
end
local lastDisplayedSecond
local function updateTimer()
local remaining = expiry - os.time()
local currentSecond = math.floor(remaining)
if currentSecond ~= lastDisplayedSecond then
lastDisplayedSecond = currentSecond
keyTimerInfoLabel:UpdateName(formatRemaining(remaining))
end
if remaining <= 0 and _keyTimerConn then
_keyTimerConn:Disconnect()
_keyTimerConn = nil
end
end
updateTimer()
_keyTimerConn = ConnectService(RunService.Heartbeat, UIThread.callback(updateTimer))
end
function WindowFunctions:GetKeyTimer()
return _lastKeyExpiresAt, _lastKeyTier
end
local ClassParser = {
["Toggle"] = {
Save = function(Flag, data)
return {
type = "Toggle",
flag = Flag,
state = data.State or false
}
end,
Load = function(Flag, data)
if MacLib.Options[Flag] and type(data.state) == "boolean" then
MacLib.Options[Flag]:UpdateState(data.state)
end
end
},
["Slider"] = {
Save = function(Flag, data)
return {
type = "Slider",
flag = Flag,
value = (data.Value and tostring(data.Value)) or false
}
end,
Load = function(Flag, data)
if MacLib.Options[Flag] and data.value then
MacLib.Options[Flag]:UpdateValue(data.value)
end
end
},
["Input"] = {
Save = function(Flag, data)
return {
type = "Input",
flag = Flag,
text = data.Text
}
end,
Load = function(Flag, data)
if MacLib.Options[Flag] and data.text and type(data.text) == "string" then
MacLib.Options[Flag]:UpdateText(data.text)
end
end
},
["Keybind"] = {
Save = function(Flag, data)
return {
type = "Keybind",
flag = Flag,
bind = (typeof(data.Bind) == "EnumItem" and data.Bind.Name) or nil
}
end,
Load = function(Flag, data)
if MacLib.Options[Flag] and data.bind then
MacLib.Options[Flag]:Bind(Enum.KeyCode[data.bind])
end
end
},
["Dropdown"] = {
Save = function(Flag, data)
return {
type = "Dropdown",
flag = Flag,
value = data.Value
}
end,
Load = function(Flag, data)
if MacLib.Options[Flag] and data.value then
MacLib.Options[Flag]:UpdateSelection(data.value)
end
end
},
["Colorpicker"] = {
Save = function(Flag, data)
local function Color3ToHex(color)
return string.format("#%02X%02X%02X", math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255))
end
return {
type = "Colorpicker",
flag = Flag,
color = Color3ToHex(data.Color) or nil,
alpha = data.Alpha
}
end,
Load = function(Flag, data)
local function HexToColor3(hex)
local r = tonumber(hex:sub(2, 3), 16) / 255
local g = tonumber(hex:sub(4, 5), 16) / 255
local b = tonumber(hex:sub(6, 7), 16) / 255
return Color3.new(r, g, b)
end
if MacLib.Options[Flag] and data.color then
MacLib.Options[Flag]:SetColor(HexToColor3(data.color))
if data.alpha then
MacLib.Options[Flag]:SetAlpha(data.alpha)
end
end
end
}
}
local function BuildFolderTree()
if isStudio or not (isfolder and makefolder) then return "Config system unavailable." end
local paths = {
MacLib.Folder,
MacLib.Folder .. "/settings"
}
for i = 1, #paths do
local str = paths[i]
if not isfolder(str) then
makefolder(str)
end
end
end
function MacLib:LoadAutoLoadConfig()
if isStudio or not (isfile and readfile) then return "Config system unavailable." end
if isfile(MacLib.Folder .. "/settings/autoload.txt") then
local name = readfile(MacLib.Folder .. "/settings/autoload.txt")
local suc, err = MacLib:LoadConfig(name)
if not suc then
WindowFunctions:Notify({
Title = "Interface",
Description = "Error loading autoload config: " .. err
})
end
WindowFunctions:Notify({
Title = "Interface",
Description = string.format("Autoloaded config: %q", name),
})
end
end
function MacLib:SetFolder(Folder)
if isStudio then return "Config system unavailable." end
MacLib.Folder = Folder;
BuildFolderTree()
end
function MacLib:SaveConfig(Path)
if isStudio or not writefile then return "Config system unavailable." end
if (not Path) then
return false, "Please select a config file."
end
local fullPath = MacLib.Folder .. "/settings/" .. Path .. ".json"
local data = {
objects = {}
}
local preserved = {}
if type(self.PreserveConfigFlag) == "function" and isfile and readfile and isfile(fullPath) then
local ok, previous = pcall(function()
return HttpService:JSONDecode(readfile(fullPath))
end)
if ok and type(previous) == "table" and type(previous.objects) == "table" then
for _, option in pairs(previous.objects) do
if type(option) == "table" and type(option.flag) == "string" and self.PreserveConfigFlag(option.flag) then
preserved[option.flag] = option
end
end
end
end
for flag, option in next, MacLib.Options do
if not ClassParser[option.Class] then continue end
if option.IgnoreConfig or ThemeEditor.isGlobalFlag(flag) then continue end
table.insert(data.objects, preserved[flag] or ClassParser[option.Class].Save(flag, option))
end
local success, encoded = pcall(HttpService.JSONEncode, HttpService, data)
if not success then
return false, "Unable to encode into JSON data"
end
writefile(fullPath, encoded)
return true
end
function MacLib:LoadConfig(Path, checkpoint)
if isStudio or not (isfile and readfile) then return "Config system unavailable." end
if (not Path) then
return false, "Please select a config file."
end
local file = MacLib.Folder .. "/settings/" .. Path .. ".json"
if not isfile(file) then return false, "Invalid file" end
local success, decoded = pcall(HttpService.JSONDecode, HttpService, readfile(file))
if not success then return false, "Unable to decode JSON data." end
for _, option in next, decoded.objects do
if ClassParser[option.type] and not ThemeEditor.isGlobalFlag(option.flag) then
if type(checkpoint) == "function" then
checkpoint()
local ok, err = pcall(ClassParser[option.type].Load, option.flag, option)
if not ok then warn("MacLib config:", option.flag, err) end
else
task.spawn(function()
ClassParser[option.type].Load(option.flag, option)
end)
end
end
end
return true
end
function MacLib:RefreshConfigList()
if isStudio or not (isfolder and listfiles) then return "Config system unavailable." end
local list = (isfolder(MacLib.Folder) and isfolder(MacLib.Folder .. "/settings")) and listfiles(MacLib.Folder .. "/settings") or {}
local out = {}
for i = 1, #list do
local file = list[i]
if file:sub(-5) == ".json" then
local pos = file:find(".json", 1, true)
local start = pos
local char = file:sub(pos, pos)
while char ~= "/" and char ~= "\\" and char ~= "" do
pos = pos - 1
char = file:sub(pos, pos)
end
if char == "/" or char == "\\" then
local name = file:sub(pos + 1, start - 1)
if name ~= "options" then
table.insert(out, name)
end
end
end
end
return out
end
macLib.Enabled = false
local assetList = {}
for _, assetId in pairs(assets) do
table.insert(assetList, assetId)
end
task.spawn(function()
pcall(function() ContentProvider:PreloadAsync(assetList) end)
end)
macLib.Enabled = true
(function()
compactGui = Instance.new("ScreenGui")
compactGui.Name = "KeroAnimeCrusadersXLocalOverlay"
compactGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
compactGui.ResetOnSpawn = false
compactGui.DisplayOrder = 10000030
pcall(function() compactGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
local guiParent = macLib.Parent
if not guiParent then
pcall(function() guiParent = game:GetService("CoreGui") end)
end
compactGui.Parent = guiParent
macLib.Destroying:Connect(UIThread.callback(function()
if compactGui then compactGui:Destroy() end
end))
local circleToggle = Instance.new("ImageButton")
circleToggle.Name = "CircleToggle"
circleToggle.Active = true
circleToggle.AutoButtonColor = false
circleToggle.BackgroundColor3 = theme.base
circleToggle.BackgroundTransparency = 0
circleToggle.BorderSizePixel = 0
circleToggle.Position = UDim2.fromOffset(14, 64)
circleToggle.Size = UDim2.fromOffset(52, 52)
circleToggle.Image = ""
circleToggle.ImageTransparency = 1
circleToggle.ZIndex = 10020
circleToggle.Parent = compactGui
local circleCorner = Instance.new("UICorner")
circleCorner.CornerRadius = UDim.new(1, 0)
circleCorner.Parent = circleToggle
local circleIcon = Instance.new("ImageLabel")
circleIcon.Name = "HubIcon"
circleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
circleIcon.Position = UDim2.fromScale(0.5, 0.5)
circleIcon.Size = UDim2.fromScale(1, 1)
circleIcon.BackgroundTransparency = 1
circleIcon.ScaleType = Enum.ScaleType.Crop
circleIcon.Image = appearance.iconAsset or ThemeEditor.defaultIcon
circleIcon.ZIndex = circleToggle.ZIndex + 1
circleIcon.Parent = circleToggle
appearance.minimizedIcon = circleIcon
circleCorner:Clone().Parent = circleIcon
local circleStroke = Instance.new("UIStroke")
circleStroke.Name = "CircleStroke"
circleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
circleStroke.Color = ThemeEditor.white
circleStroke.Thickness = 2
circleStroke.Transparency = 0.14
circleStroke.Parent = circleToggle
local ring = Instance.new("UIGradient")
ring.Rotation = 35
ring.Parent = circleStroke
local circleShadow = Instance.new("ImageLabel")
circleShadow.Name = "Shadow"
circleShadow.BackgroundTransparency = 1
circleShadow.Position = UDim2.new(0, -12, 0, -12)
circleShadow.Size = UDim2.new(1, 24, 1, 24)
circleShadow.Image = "rbxassetid://6014261993"
circleShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
circleShadow.ImageTransparency = 0.42
circleShadow.ScaleType = Enum.ScaleType.Slice
circleShadow.SliceCenter = Rect.new(49, 49, 450, 450)
circleShadow.ZIndex = circleToggle.ZIndex - 1
circleShadow.Parent = circleToggle
local function bindOverlayDrag(widget, key, callback)
local saved = appearance.overlayPositions[key]
if saved then widget.Position = UDim2.fromOffset(saved.x, saved.y) end
return ThemeEditor.dragOverlay(compactGui, widget, function(x, y)
appearance.overlayPositions[key] = {x = x, y = y}
SaveGlobalUISettings()
end, callback)
end
WindowFunctions._ClampCircleToggle = bindOverlayDrag(circleToggle, "circle", ToggleMenu)
circleToggle.MouseEnter:Connect(UIThread.callback(function()
ThemeEditor.animate(appearance, circleStroke, TweenInfo.new(0.13), {Thickness = 3, Transparency = 0})
ThemeEditor.animate(appearance, circleIcon, TweenInfo.new(0.13), {Size = UDim2.fromScale(0.83, 0.83)})
end))
circleToggle.MouseLeave:Connect(UIThread.callback(function()
ThemeEditor.animate(appearance, circleStroke, TweenInfo.new(0.13), {Thickness = 2, Transparency = 0.14})
ThemeEditor.animate(appearance, circleIcon, TweenInfo.new(0.13), {Size = UDim2.fromScale(0.77, 0.77)})
end))
WindowFunctions.LogoToggleButton = circleToggle
local compactBar = ThemeEditor.frame(compactGui, "Watermark", 9)
compactBar.Position = UDim2.fromOffset(14, 12)
compactBar.Size = UDim2.new(1, -28, 0, 36)
local widthLimit = Instance.new("UISizeConstraint")
widthLimit.MaxSize = Vector2.new(270, 36)
widthLimit.Parent = compactBar
bindOverlayDrag(compactBar, "watermark")
local border = Instance.new("UIStroke")
border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
border.Parent = compactBar
local watermarkIcon = circleIcon:Clone()
watermarkIcon.Position = UDim2.new(0, 18, 0.5, 0)
watermarkIcon.Size = UDim2.fromOffset(24, 24)
watermarkIcon.Parent = compactBar
appearance.watermarkIcon = watermarkIcon
local function label(text, left, width, bold)
local item = Instance.new("TextLabel")
item.BackgroundTransparency = 1
item.Position = UDim2.fromOffset(left, 0)
item.Size = width
item.Text = text
item.FontFace = Font.new(assets.interFont, bold and Enum.FontWeight.Bold or Enum.FontWeight.Medium, Enum.FontStyle.Normal)
item.TextSize = bold and 14 or 12
item.TextXAlignment = Enum.TextXAlignment.Left
item.TextTruncate = Enum.TextTruncate.AtEnd
item.Parent = compactBar
return item
end
local brand = label("KeroAnimeCrusadersXLocal", 38, UDim2.fromOffset(58, 36), true)
local stats = label("-- FPS  ·  -- ms", 104, UDim2.new(1, -112, 0, 36), false)
local separator = ThemeEditor.frame(compactBar, "Divider", 1)
separator.Position = UDim2.fromOffset(96, 9)
separator.Size = UDim2.fromOffset(1, 18)
appearance.paintOverlay = function()
local palette = appearance.palette
local blends = theme.gradients ~= false
circleToggle.BackgroundColor3 = palette.sidebar
circleStroke.Color = blends and ThemeEditor.white or palette.accent
ring.Color = ColorSequence.new(palette.accent, palette.accentEnd)
ring.Enabled = blends
compactBar.BackgroundColor3 = palette.sidebar
compactBar.BackgroundTransparency = acrylicBlur and 0.23 or 0.06
border.Color = palette.accent
border.Transparency = 0.52
separator.BackgroundColor3 = palette.line
brand.TextColor3 = palette.ink
stats.TextColor3 = palette.ink:Lerp(palette.sidebar, 0.25)
end
local sample
appearance.showWatermark = function()
compactBar.Visible = appearance.watermark == true
if sample then
sample:Disconnect()
sample = nil
end
if not compactBar.Visible then return end
local frames, elapsed = 0, 0
sample = ConnectService(RunService.RenderStepped, UIThread.callback(function(deltaTime)
frames += 1
elapsed += deltaTime
if elapsed < 0.5 then return end
local fps = math.round(frames / elapsed)
local ok, ping = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
local latency = ok and type(ping) == "number" and tostring(math.round(ping * 1000)) or "--"
local time = DateTime.now():FormatLocalTime("HH:mm", "en-us")
stats.Text = string.format("%d FPS  ·  %s ms  ·  %s", fps, latency, time)
frames, elapsed = 0, 0
end))
end
compactGui.Destroying:Connect(UIThread.callback(function()
if sample then sample:Disconnect() end
end))
appearance.paintOverlay()
appearance.showWatermark()
WindowFunctions.CompactTopbarGui = compactGui
WindowFunctions.LogoToggleGui = compactGui
end)()
local camera = Workspace and Workspace.CurrentCamera
if camera then
_viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(UIThread.callback(function()
applyAutomaticScale()
task.defer(clampWindowToViewport)
end))
end
return WindowFunctions
end
return MacLib
end)()
return MacLib