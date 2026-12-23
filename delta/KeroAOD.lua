-- Standalone silent intro. Tap the intro to skip.
local embedded = nil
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
    bg.AnchorPoint = Vector2.new(.5,.58)
    bg.Position = UDim2.fromScale(.5,.5)
    local function resize()
        local screen = gui.AbsoluteSize
        local unit = math.floor(math.min(64, screen.X*.78/7, screen.Y*.48/4))
        bg.Size = UDim2.fromOffset(unit*7,unit*4)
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
    -- Keep the title inside the intro lifetime and scale it with the artwork.
    local title = Instance.new("TextLabel")
    title.Name = "KeroTitle"
    title.AnchorPoint = Vector2.new(.5,.5)
    title.Size = UDim2.fromScale(.48,.18)
    title.BackgroundTransparency = 1
    title.Text = "Kero Hub"
    title.Font = Enum.Font.FredokaOne
    title.TextScaled = true
    title.TextColor3 = Color3.new(1,1,1)
    title.TextTransparency = 1
    title.ZIndex = 3
    local outline = Instance.new("UIStroke")
    outline.Color = Color3.fromRGB(59,22,54)
    outline.Thickness = 2
    outline.Transparency = 1
    outline.Parent = title
    local tint = Instance.new("UIGradient")
    tint.Rotation = 75
    tint.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255,255,255)),
        ColorSequenceKeypoint.new(.45, Color3.fromRGB(255,227,242)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255,121,183))
    })
    tint.Parent = title
    title.Parent = bg
    local sparks = {}
    for _,side in ipairs({-1,1}) do
        for j=1,2 do
            local dot = Instance.new("Frame")
            dot.AnchorPoint = Vector2.new(.5,.5)
            dot.Position = UDim2.fromScale(.5+side*(.51+j*.064), j==1 and .54 or .33)
            local size = j==1 and .21 or .11
            dot.Size = UDim2.fromScale(size,size)
            dot.SizeConstraint = Enum.SizeConstraint.RelativeYY
            dot.Rotation = 45
            dot.BorderSizePixel = 0
            dot.BackgroundColor3 = j==1 and Color3.fromRGB(255,140,194) or Color3.fromRGB(255,236,153)
            dot.BackgroundTransparency = 1
            dot.ZIndex = 3
            dot.Parent = title
            table.insert(sparks,dot)
        end
    end
    local images = {}
    for i=1,8 do
        local path = "KeroAOD45_v3_"..i..".png"
        if embedded then
            local decode = base64_decode or base64decode or (crypt and (crypt.base64_decode or (crypt.base64 and crypt.base64.decode)))
            assert(decode and writefile,"Missing base64 decoder or writefile")
            writefile(path,decode(embedded[i]))
        end
        local img = Instance.new("ImageLabel")
        img.BackgroundTransparency = 1
        img.AnchorPoint = Vector2.new(.5,.5)
        img.Position = UDim2.fromScale(.5,.5)
        img.Size = UDim2.fromScale(1,1)
        img.ScaleType = Enum.ScaleType.Fit
        img.ImageRectSize = Vector2.new(504,288)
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
    local start = os.clock()
    local last,count = -1,0
    while gui.Parent and not skip do
        local t = os.clock()-start
        if t >= 2.8 then return "loaded 8/8, displayed "..count.."/45" end
        local n = math.min(44,math.floor(t*18))
        local idx = math.floor(n/6)+1
        if n ~= last then
            images[idx].ImageRectOffset = Vector2.new(n%2*504,math.floor(n%6/2)*288)
            last,count = n,count+1
        end
        local fade = math.clamp(math.max(1-t/.14,(t-2.5)/.3),0,1)
        bg.BackgroundTransparency = 1
        for i,img in ipairs(images) do img.ImageTransparency = i==idx and fade or 1 end
        local reveal = 1 - (1 - math.clamp((t-1.18)/.36,0,1))^3
        local opacity = reveal*(1-fade)
        title.Position = UDim2.fromScale(.5,1.065+.065*(1-reveal))
        title.TextTransparency = 1-opacity
        outline.Transparency = 1-opacity
        for _,dot in ipairs(sparks) do dot.BackgroundTransparency = 1-opacity end
        render:Wait()
    end
    return "skipped"
end
local function keyPreview()
    local path = "KeroRacingV1.png"
    if embedded then
        local decode = base64_decode or base64decode or (crypt and (crypt.base64_decode or (crypt.base64 and crypt.base64.decode)))
        writefile(path,decode(embedded[9]))
    end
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
if not ok then warn(result) else print("[Kero AOD]",result) end
gui:ClearAllChildren()
local ready,err=pcall(keyPreview)
if not ready then gui:Destroy() warn(err) end
