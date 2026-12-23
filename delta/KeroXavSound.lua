-- Standalone intro with optional audio. Tap the intro to skip.

local root = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui",5)
assert(root,"PlayerGui unavailable")
local name = "KeroAODPreview"
local old = root:FindFirstChild(name)
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = name
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = root
local function play()
    local asset = getcustomasset or getsynasset
    assert(asset,"getcustomasset unavailable")
    local bg = Instance.new("TextButton")
    bg.AnchorPoint = Vector2.new(.5,.5)
    bg.Position = UDim2.fromScale(.5,.5)
    local function resize()
        local screen = gui.AbsoluteSize
        local unit = math.floor(math.min(28, screen.X*.78/16, screen.Y*.48/9))
        bg.Size = UDim2.fromOffset(unit*16,unit*9)
    end
    local sizing=gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    bg.Destroying:Connect(function() sizing:Disconnect() end)
    resize()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0,16)
    corner.Parent = bg
    bg.Text = ""
    bg.AutoButtonColor = false
    bg.BackgroundColor3 = Color3.new()
    bg.BackgroundTransparency = 1
    bg.Active = false
    bg.Interactable = false
    bg.Parent = gui
    local sound
    local audioOK,reason=pcall(function()
        local id=asset("KeroXav4.ogg")
        sound=Instance.new("Sound")
        sound.Volume=0.35
        sound.SoundId=id
        sound.Parent=gui
    end)
    if not audioOK then warn(reason) sound=nil end
    local images = {}
    for i=1,20 do
        local path = "KeroXav1_"..i..".jpg"
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.AnchorPoint = Vector2.new(.5,.5)
        img.Position = UDim2.fromScale(.5,.5)
        img.Size = UDim2.fromScale(1,1)
        img.ScaleType = Enum.ScaleType.Fit
        img.ImageRectSize = Vector2.new(512,288)
        img.ImageTransparency = 0.999
        img.Image = asset(path)
        corner:Clone().Parent = img
        img.Parent = bg
        images[i] = img
    end
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(images) end) end)
    local deadline = os.clock()+6
    for i,img in ipairs(images) do
        while not img.IsLoaded do
            if not gui.Parent then return "cancelled" end
            assert(os.clock()<deadline,"Timeout loading sheet "..i)
            task.wait()
        end
    end
    if not gui.Parent then return "cancelled" end
    bg.Interactable = true
    bg.Active = true
    local skip=false
    bg.Activated:Connect(function() skip=true end)
    local render = game:GetService("RunService").RenderStepped
    local limit=os.clock()+1
    while sound and not sound.IsLoaded and gui.Parent and not skip and os.clock()<limit do task.wait() end
    if not gui.Parent or skip then return "skipped" end
    if sound and sound.IsLoaded then
        sound:Play()
    else
        warn("[Kero] audio unavailable")
    end
    local start = os.clock()
    local last,count = -1,0
    while gui.Parent and not skip do
        local t = os.clock()-start
        if t >= 4 then
            if sound then
                print("[Kero] audio duration, position",sound.TimeLength,sound.TimePosition)
                sound:Stop()
            end
            return "loaded 20/20, displayed "..count.."/120" end
        local n = math.min(119,math.floor(t*30))
        local idx = math.floor(n/6)+1
        if n ~= last then
            images[idx].ImageRectOffset = Vector2.new(n%2*512,math.floor(n%6/2)*288)
            last,count = n,count+1
        end
        local fade = math.clamp(math.max(1-t/.14,(t-3.82)/.18),0,1)
        bg.BackgroundTransparency = 1
        for i,img in ipairs(images) do img.ImageTransparency = i==idx and fade or 1 end
        render:Wait()
    end
    return "skipped"
end
local function keyPreview()
    local path = "KeroRacingV1.png"
    local asset = getcustomasset or getsynasset
    local function make(kind,parent,props)
        local obj = Instance.new(kind)
        for k,v in pairs(props) do obj[k]=v end
        obj.Parent=parent
        return obj
    end
    local px, rgb = UDim2.fromOffset, Color3.fromRGB
    local gold,ink,white = rgb(255,232,24),rgb(13,15,20),rgb(252,253,255)
    local holder=make("Frame",gui,{BackgroundTransparency=1,Size=px(480,314),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5)})
    local scale=make("UIScale",holder,{Scale=1})
    local function fit()
        scale.Scale=math.min(1,gui.AbsoluteSize.X/524,gui.AbsoluteSize.Y/360)
    end
    fit()
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    local art=make("ImageLabel",holder,{BackgroundTransparency=1,Size=px(480,230),Image=asset(path),ScaleType=Enum.ScaleType.Fit})
    local bar=make("Frame",holder,{Position=px(29,231),Size=px(422,58),BackgroundColor3=ink,BorderSizePixel=0})
    local function round(obj,n) make("UICorner",obj,{CornerRadius=UDim.new(0,n)}) end
    round(bar,12)
    local edge=make("UIStroke",bar,{Color=rgb(96,100,109),Thickness=1.4})
    for i=0,2 do
        make("Frame",bar,{Position=px(17+i*6,20),Size=px(3,18),Rotation=19,BackgroundColor3=gold,BorderSizePixel=0})
    end
    local input=make("TextBox",bar,{Position=px(46,0),Size=px(248,58),BackgroundTransparency=1,Text="",ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamMedium,TextSize=16,TextColor3=white,PlaceholderText="Enter your key",PlaceholderColor3=rgb(170,175,187),ClipsDescendants=true})
    local function button(parent,pos,size,label,color,bg)
        local b=make("TextButton",parent,{Position=pos,Size=size,Text=label,Font=Enum.Font.GothamBlack,TextSize=15,TextColor3=color,BackgroundColor3=bg,BorderSizePixel=0})
        round(b,8)
        return b
    end
    local go=button(bar,px(304,7),px(111,44),"VERIFY  »",ink,gold)
    local close=button(holder,px(451,-8),px(32,32),"×",white,ink)
    close.TextSize=23
    close.UICorner.CornerRadius=UDim.new(1,0)
    local status=make("TextLabel",holder,{Position=px(30,296),Size=px(420,20),BackgroundTransparency=1,Text="KERO HUB   /   KEY PREVIEW",TextColor3=white,TextStrokeTransparency=.15,Font=Enum.Font.GothamBold,TextSize=12})
    local function submit()
        if not input.Text:find("%S") then
            status.Text="Enter a key first"
            input:CaptureFocus()
        else
            status.Text="Preview only · Key verification is offline"
        end
        status.TextColor3=gold
    end
    close.Activated:Connect(function() gui:Destroy() end)
    input.Focused:Connect(function() edge.Color=gold end)
    input.FocusLost:Connect(function(enter) edge.Color=rgb(96,100,109) if enter then submit() end end)
    go.Activated:Connect(submit)
    local deadline=os.clock()+5
    while gui.Parent and not art.IsLoaded and os.clock()<deadline do task.wait() end
    if gui.Parent then print("[Kero] banner loaded",art.IsLoaded,"scale",scale.Scale) end
end
local ok,result=pcall(play)
if not gui.Parent then return end
if not ok then warn(result) else print("[Kero Xav]",result) end
gui:ClearAllChildren()
local ready,err=pcall(keyPreview)
if not ready then gui:Destroy() warn(err) end
