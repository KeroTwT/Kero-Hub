return (function(...)
return function(C,config)
local P,WS,S = config.Player,workspace,config.Privacy
local Players,RunService = game:GetService("Players"),game:GetService("RunService")
local disconnectView,remember,syncToggle = C.DisconnectView,C.Remember,C.SyncToggle
local function make(class, properties, parent)
local item = Instance.new(class)
for key, value in pairs(properties) do item[key] = value end
item.Parent = parent
return item
end
local white, secondary = Color3.fromRGB(243, 248, 255), Color3.fromRGB(173, 195, 220)
local mint, coral = Color3.fromRGB(141, 243, 202), Color3.fromRGB(255, 159, 162)
local icons = {
Coins = {"113826256227095", 512, 640}, Exp = {"113826256227095", 64, 256},
Crates = {"124334518624683", 256, 832}, Legs = {"129900432084566", 0, 0},
Candy = {"113826256227095", 448, 0}, Map = {"118976126805967", 256, 448},
Mode = {"118976126805967", 576, 128}, Wave = {"93555120675964", 768, 320},
Clock = {"113826256227095", 832, 512}, Monitor = {"118976126805967", 320, 704},
Macro = {"113826256227095", 0, 832}, Wins = {"93555120675964", 128, 64},
Losses = {"83798598825627", 896, 256}, WinRate = {"83798598825627", 384, 832},
Seeds = {"83798598825627", 512, 384}, Gems = {"129900432084566", 448, 640},
Tix = {"83798598825627", 0, 960}, ["Toilet Paper"] = {"83798598825627", 256, 64},
Snowflakes = {"113826256227095", 448, 0},
}
local rewardColors = {Coins = Color3.fromRGB(248, 207, 113), Exp = Color3.fromRGB(185, 164, 255),
Crates = Color3.fromRGB(126, 202, 255), Legs = Color3.fromRGB(245, 174, 132), Candy = Color3.fromRGB(247, 159, 217),
Snowflakes = Color3.fromRGB(150, 220, 255)}
local function applyIcon(node, name, color)
name=({XP="Exp",EXP="Exp",coins="Coins",xp="Exp",Cash="Coins"})[name] or name
local data = icons[name] or icons.Crates
node.Image, node.ImageRectSize, node.ImageRectOffset = "rbxassetid://" .. data[1], Vector2.new(64, 64), Vector2.new(data[2], data[3])
node.ImageColor3 = color or secondary
end
local function icon(parent, name, x, y, size, color)
local node = make("ImageLabel", {Name = name .. "Icon", BackgroundTransparency = 1,
Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size or 20, size or 20)}, parent)
applyIcon(node, name, color)
return node
end
local function corner(item, radius) make("UICorner", {CornerRadius = UDim.new(0, radius or 20)}, item) end
local function panel(parent, x, y, width, height)
local item = make("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, height),
BackgroundColor3 = Color3.fromRGB(9, 21, 37), BackgroundTransparency = .12, BorderSizePixel = 0}, parent)
corner(item)
make("UIStroke", {Color = Color3.fromRGB(142, 174, 210), Transparency = .55, Thickness = 1}, item)
return item
end
local function label(parent, key, value, x, y, width, height, size, color, bold)
local item = make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y),
Size = UDim2.fromOffset(width, height), Text = value, TextSize = size or 18,
TextColor3 = color or white, Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd, RichText = false}, parent)
if key then C.Nodes[key] = item end
return item
end
function C.Build()
local screen = make("ScreenGui", {Name = "KeroAFKDashboard_" .. config.Key, ResetOnSpawn = false,
IgnoreGuiInset = true, DisplayOrder = 2147483647, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, nil)
C.Gui, C.Nodes, C.TextCache, C.ViewHasFifth = screen, {}, {}, nil
local playerGui = P:FindFirstChildOfClass("PlayerGui")
local parents = {}
if type(gethui) == "function" then local ok, parent = pcall(gethui); if ok and parent then parents[#parents + 1] = parent end end
local coreOK, core = pcall(game.GetService, game, "CoreGui")
if coreOK and core then parents[#parents + 1] = core end
local parented = false
for _, parent in ipairs(parents) do
if pcall(function()
if playerGui and (parent == playerGui or parent:IsDescendantOf(playerGui)) then return end
screen.Parent = parent
end) and screen.Parent == parent then parented = true; break end
end
if not parented then screen:Destroy(); C.Gui = nil; error("Dashboard overlay unavailable on this executor") end
local background = make("ImageLabel", {Name = "Background", Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(6, 13, 26), BorderSizePixel = 0, Image = "rbxassetid://128223656057196",
ScaleType = Enum.ScaleType.Crop}, screen)
make("Frame", {Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(1, 8, 22),
BackgroundTransparency = .46, BorderSizePixel = 0, Active = true}, background)
local scroll = make("ScrollingFrame", {Name = "DashboardContent", BackgroundTransparency = 1,
BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.fromOffset(0, 0), ScrollBarThickness = 3}, screen)
local canvas = make("Frame", {Name = "Canvas", BackgroundTransparency = 1, Size = UDim2.fromOffset(1500, 850)}, scroll)
local scale = make("UIScale", {Scale = 1}, canvas)
local shell = panel(canvas, 80, 80, 1340, 690)
shell.Name, shell.BackgroundTransparency = "DashboardV2", .08
local function line(parent, x, y, width)
return make("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, 1),
BackgroundColor3 = Color3.fromRGB(125, 155, 190), BackgroundTransparency = .82, BorderSizePixel = 0}, parent)
end
local header = make("Frame", {Size = UDim2.fromOffset(1340, 86), BackgroundTransparency = 1}, shell)
local logo = make("ImageLabel", {Position = UDim2.fromOffset(30, 21), Size = UDim2.fromOffset(44, 44),
BackgroundTransparency = 1, Image = "rbxassetid://110505314175305"}, header); corner(logo, 22)
label(header, nil, "KERO HUB", 90, 20, 200, 44, 24, white, true)
label(header, nil, "AFK DASHBOARD", 300, 23, 260, 40, 15, secondary, true)
local button = make("TextButton", {Name = "ReturnToGame", Position = UDim2.new(1, -224, 0, 21),
Size = UDim2.fromOffset(194, 44), BackgroundColor3 = Color3.fromRGB(107, 114, 231), BorderSizePixel = 0,
Text = "Return to game  →", TextColor3 = white, TextSize = 16, Font = Enum.Font.GothamBold}, header)
corner(button, 12)
C.Connections[#C.Connections + 1] = button.Activated:Connect(function() C.Set(false) end)
local divider = line(shell, 30, 86, 1280)
local account = make("Frame", {Position = UDim2.fromOffset(30, 105), Size = UDim2.fromOffset(1280, 88), BackgroundTransparency = 1}, shell)
local avatar = make("ImageLabel", {Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(66, 66),
BackgroundColor3 = Color3.fromRGB(40, 61, 91), Image = "rbxassetid://110505314175305"}, account)
corner(avatar, 33); C.Nodes.Avatar = avatar
label(account, "AccountName", "—", 84, 3, 420, 32, 23, white, true)
label(account, "AccountUser", "—", 84, 38, 230, 27, 15, secondary)
label(account, nil, "● SESSION ACTIVE", 320, 38, 220, 27, 12, mint, true)
label(account, "SessionCaption", "SESSION TIME", 1020, 0, 260, 26, 12, secondary, true)
label(account, "Elapsed", "00:00:00", 1020, 28, 260, 43, 33, white, true)
local clockIcon = icon(account, "Clock", 990, 3, 20)
local accountDivider = line(shell, 30, 201, 1280)
local main = make("Frame", {Position = UDim2.fromOffset(30, 225), Size = UDim2.fromOffset(730, 390), BackgroundTransparency = 1}, shell)
label(main, nil, config.Name:upper(), 0, 0, 550, 26, 14, secondary, true)
local badge = label(main, "StatusBadge", "IDLE", 595, 0, 125, 28, 12, mint, true)
badge.TextXAlignment = Enum.TextXAlignment.Right
label(main, "Headline", "In match", 0, 42, 720, 48, 34, white, true)
label(main, "Detail", "—", 0, 95, 720, 30, 17, secondary)
icon(main, "Map", 0, 153, 20)
label(main, "MapLabel", "Map", 28, 152, 220, 23, 12, secondary)
label(main, "Map", "—", 0, 178, 260, 29, 18, white, true)
icon(main, "Mode", 280, 153, 20)
label(main, "ModeLabel", "Difficulty", 308, 152, 172, 23, 12, secondary)
label(main, "Mode", "—", 280, 178, 200, 29, 18, white, true)
label(main, "Wave", "Wave —", 520, 178, 200, 29, 18, white, true)
icon(main, "Wave", 520, 153, 20)
label(main, nil, "Progress", 548, 152, 172, 23, 12, secondary)
icon(main, "Macro", 0, 239, 20)
label(main, nil, "Macro", 28, 238, 372, 23, 12, secondary)
label(main, "Macro", "None", 0, 267, 510, 28, 18, white, true)
label(main, nil, "Actions", 550, 238, 170, 23, 12, secondary)
label(main, "Action", "—", 550, 267, 170, 28, 18, white, true)
local track = make("Frame", {Position = UDim2.fromOffset(0, 312), Size = UDim2.fromOffset(720, 6),
BackgroundColor3 = Color3.fromRGB(36, 49, 76), BorderSizePixel = 0}, main); corner(track, 3)
local fill = make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(158, 158, 255), BorderSizePixel = 0}, track); corner(fill, 3)
C.Nodes.ProgressTrack, C.Nodes.ProgressFill = track, fill
local stats = make("Frame", {Position = UDim2.fromOffset(0, 343), Size = UDim2.fromOffset(720, 86), BackgroundTransparency = 1}, main)
for i, item in ipairs({{"WINS", "Wins", mint}, {"LOSSES", "Losses", coral}, {"WIN RATE", "WinRate", white}}) do
icon(stats, item[2], (i - 1) * 250, 1, 19, item[3])
label(stats, nil, item[1], 28 + (i - 1) * 250, 0, 172, 22, 12, secondary, true)
label(stats, item[2], "0", (i - 1) * 250, 26, 200, 43, 31, item[3], true)
end
local rewards = make("Frame", {Position = UDim2.fromOffset(820, 225), Size = UDim2.fromOffset(490, 430), BackgroundTransparency = 1}, shell)
label(rewards, nil, "Earned this session", 0, 0, 490, 31, 23, white, true)
label(rewards, "Completed", "0 matches completed", 0, 39, 490, 24, 14, secondary)
local rewardGrid = make("ScrollingFrame", {Name = "RewardGrid", Position = UDim2.fromOffset(0,85),
Size = UDim2.fromOffset(490,205), BackgroundTransparency = 1, BorderSizePixel = 0,
ScrollBarThickness = 3, CanvasSize = UDim2.fromOffset(0,205)}, rewards)
C.RewardGrid = rewardGrid
for i = 1, 32 do
local x, y = ((i - 1) % 2) * 251, math.floor((i - 1) / 2) * 102
local row = panel(rewardGrid, x, y, 237, 90)
row.BackgroundColor3, row.BackgroundTransparency = Color3.fromRGB(28, 42, 63), .32
C.Nodes["RewardRow" .. i] = row
C.Nodes["RewardIcon" .. i] = icon(row, "Coins", 17, 13, 24)
label(row, "RewardName" .. i, "—", 53, 12, 169, 25, 13, secondary)
label(row, "RewardValue" .. i, "—", 17, 44, 205, 36, 27, mint, true)
end
local rewardIconFields = {}
C.SetRewardIcon = function(i, field)
if rewardIconFields[i] == field then return end
rewardIconFields[i] = field
applyIcon(C.Nodes["RewardIcon" .. i], field, rewardColors[field] or mint)
C.Nodes["RewardValue" .. i].TextColor3 = rewardColors[field] or mint
end
local latestCaption = label(rewards, nil, "LATEST RESULT", 0, 305, 490, 22, 12, secondary, true)
local latest = label(rewards, "Latest", "No completed matches yet", 0, 337, 490, 34, 17, white, true)
C.LayoutRewards = function(count)
C.RewardGrid.CanvasSize = UDim2.fromOffset(0,math.max(205,math.ceil(count/2)*102))
end
local footer = make("Frame", {Position = UDim2.fromOffset(30, 635), Size = UDim2.fromOffset(1280, 42), BackgroundTransparency = 1}, shell)
icon(footer, "Monitor", 0, 5, 19)
label(footer, "Render", "3D rendering paused", 28, 0, 402, 30, 13, secondary)
local note = label(footer, "RewardNote", "Confirmed match rewards · this session", 720, 0, 560, 30, 12, secondary)
note.TextXAlignment = Enum.TextXAlignment.Right
local function layout()
local camera = WS.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1500, 850)
local portrait = viewport.X / math.max(1, viewport.Y) < 1.15
local desktopHeight = 850
local designWidth, designHeight = portrait and 800 or 1500, portrait and 1300 or desktopHeight
local factor = portrait and math.max(.1, (viewport.X - 16) / 800)
or math.max(.1, math.min((viewport.X - 24) / 1500, (viewport.Y - 24) / desktopHeight))
scale.Scale = factor
canvas.Size = UDim2.fromOffset(designWidth, designHeight)
canvas.Position = portrait and UDim2.fromOffset(8, 8) or UDim2.fromOffset((viewport.X - 1500 * factor) / 2, (viewport.Y - desktopHeight * factor) / 2)
scroll.CanvasSize = UDim2.fromOffset(0, portrait and designHeight * factor + 16 or 0)
shell.Position, shell.Size = UDim2.fromOffset(portrait and 10 or 80, portrait and 10 or 80), UDim2.fromOffset(portrait and 780 or 1340, portrait and 1280 or 690)
header.Size = UDim2.fromOffset(portrait and 780 or 1340, 86)
divider.Size, accountDivider.Size = UDim2.fromOffset(portrait and 720 or 1280, 1), UDim2.fromOffset(portrait and 720 or 1280, 1)
C.Nodes.SessionCaption.Position, C.Nodes.Elapsed.Position = UDim2.fromOffset(portrait and 520 or 1020, 0), UDim2.fromOffset(portrait and 520 or 1020, 28)
clockIcon.Position = UDim2.fromOffset(portrait and 490 or 990, 3)
rewards.Position = UDim2.fromOffset(portrait and 30 or 820, portrait and 700 or 225)
footer.Position = UDim2.fromOffset(30, portrait and 1215 or 635)
note.Position, note.Size = UDim2.fromOffset(portrait and 300 or 720, 0), UDim2.fromOffset(portrait and 420 or 560, 42)
note.TextWrapped = portrait
end
C.ViewLayout = layout
layout()
if WS.CurrentCamera then C.Connections[#C.Connections + 1] = WS.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() C.UI(layout) end) end
C.Connections[#C.Connections + 1] = screen.Destroying:Connect(function()
if C.Gui ~= screen or C.Closing then return end
C.UI(function()
C.Gui, C.Enabled = nil, false
disconnectView()
if C.RenderDisabled then
if pcall(RunService.Set3dRenderingEnabled, RunService, true) then C.RenderDisabled = false end
end
remember(false); syncToggle(false)
end)
end)
task.spawn(function()
if S.HideName or S.HideUser then return end
local ok, image = pcall(Players.GetUserThumbnailAsync, Players, P.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
if ok and type(image) == "string" then C.UI(function()
if C.Gui == screen and not S.HideName and not S.HideUser then C.AvatarImage = image; avatar.Image = image end
end) end
end)
end
return C.Build
end
end)()