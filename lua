
-- MINI PRO V4.2
-- GUI + LEVEL TRACKER

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Player = Players.LocalPlayer

if not Player then
    warn("[MINIPRO] Player not found")
    return
end

-- SAFE GUI ROOT
local function getRoot()
    if type(gethui) == "function" then
        local ok, root = pcall(gethui)
        if ok and root then
            return root
        end
    end

    return Player:WaitForChild("PlayerGui")
end

local success, err = pcall(function()

    local root = getRoot()

    -- REMOVE OLD GUI
    pcall(function()
        local old = root:FindFirstChild("MiniProV42")
        if old then old:Destroy() end
    end)

    -- GUI
    local gui = Instance.new("ScreenGui")
    gui.Name = "MiniProV42"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = root

    local main = Instance.new("Frame")
    main.Size = UDim2.fromOffset(310, 330)
    main.Position = UDim2.new(0.5, -155, 0.5, -165)
    main.BackgroundColor3 = Color3.fromRGB(18,25,39)
    main.BorderSizePixel = 0
    main.Parent = gui

    Instance.new("UICorner",main).CornerRadius =
        UDim.new(0,12)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0,220,150)
    stroke.Thickness = 2
    stroke.Parent = main

    -- HEADER
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1,0,0,45)
    header.BackgroundColor3 = Color3.fromRGB(0,145,105)
    header.BorderSizePixel = 0
    header.Parent = main

    Instance.new("UICorner",header).CornerRadius =
        UDim.new(0,12)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1,-90,1,0)
    title.Position = UDim2.fromOffset(12,0)
    title.BackgroundTransparency = 1
    title.Text = "MINI PRO V4.2"
    title.TextColor3 = Color3.new(1,1,1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local function makeButton(text,x)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(25,28)
        b.Position = UDim2.new(1,x,0,8)
        b.Text = text
        b.TextColor3 = Color3.new(1,1,1)
        b.BackgroundColor3 = Color3.fromRGB(30,55,65)
        b.Font = Enum.Font.GothamBold
        b.Parent = header
        return b
    end

    local minimize = makeButton("-", -65)
    local close = makeButton("X", -32)

    -- BODY
    local body = Instance.new("Frame")
    body.Position = UDim2.fromOffset(10,55)
    body.Size = UDim2.new(1,-20,1,-65)
    body.BackgroundTransparency = 1
    body.Parent = main

    local function makeLabel(text,y)
        local l = Instance.new("TextLabel")
        l.Position = UDim2.fromOffset(5,y)
        l.Size = UDim2.new(1,-10,0,27)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.new(1,1,1)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.Gotham
        l.TextSize = 13
        l.Text = text
        l.Parent = body
        return l
    end

    local levelLabel = makeLabel("LEVEL: Loading...",5)
    local seaLabel = makeLabel("SEA: Loading...",35)
    local targetLabel = makeLabel("TARGET: 2800",65)

    local input = Instance.new("TextBox")
    input.Position = UDim2.fromOffset(5,98)
    input.Size = UDim2.new(1,-10,0,32)
    input.BackgroundColor3 = Color3.fromRGB(40,50,65)
    input.TextColor3 = Color3.new(1,1,1)
    input.Text = "2800"
    input.ClearTextOnFocus = false
    input.Parent = body

    local barBG = Instance.new("Frame")
    barBG.Position = UDim2.fromOffset(5,145)
    barBG.Size = UDim2.new(1,-10,0,8)
    barBG.BackgroundColor3 = Color3.fromRGB(55,65,75)
    barBG.Parent = body

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0,0,1,0)
    bar.BackgroundColor3 = Color3.fromRGB(0,220,140)
    bar.Parent = barBG

    local progressLabel = makeLabel("PROGRESS: 0%",155)
    local remainLabel = makeLabel("REMAINING: -",185)
    local statusLabel = makeLabel("STATUS: READY",215)

    local tracking = true
    local target = 2800

    local toggle = Instance.new("TextButton")
    toggle.Position = UDim2.fromOffset(5,255)
    toggle.Size = UDim2.new(1,-10,0,35)
    toggle.Text = "TRACKING: ON"
    toggle.TextColor3 = Color3.new(1,1,1)
    toggle.BackgroundColor3 = Color3.fromRGB(0,125,85)
    toggle.Parent = body

    toggle.MouseButton1Click:Connect(function()
        tracking = not tracking
        toggle.Text = tracking and
            "TRACKING: ON" or "TRACKING: OFF"
    end)

    input.FocusLost:Connect(function()
        local n = tonumber(input.Text)
        if n then
            target = math.clamp(math.floor(n),1,2800)
        end
        input.Text = tostring(target)
    end)

    -- MINIMIZE
    local minimized = false

    minimize.MouseButton1Click:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        main.Size = minimized and
            UDim2.fromOffset(310,45) or
            UDim2.fromOffset(310,330)
        minimize.Text = minimized and "+" or "-"
    end)

    close.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)

    -- DRAG HEADER ONLY
    local dragging = false
    local dragStart
    local startPos

    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
            if i.Target == header or i.Target == title then
                dragging = true
                dragStart = i.Position
                startPos = main.Position
            end
        end
    end)

    UIS.InputChanged:Connect(function(i)
        if dragging and (
            i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale,startPos.X.Offset+d.X,
                startPos.Y.Scale,startPos.Y.Offset+d.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    -- LEVEL UPDATE
    task.spawn(function()
        while gui.Parent do
            if tracking then
                pcall(function()
                    local data = Player:FindFirstChild("Data")
                    local lv = data and data:FindFirstChild("Level")
                    local level = lv and lv.Value or 0

                    local sea = "Unknown"
                    if game.PlaceId == 2753915549 then
                        sea = "First Sea"
                    elseif game.PlaceId == 4442272183 then
                        sea = "Second Sea"
                    elseif game.PlaceId == 7449423635 then
                        sea = "Third Sea"
                    end

                    local p = math.clamp(level/target,0,1)

                    levelLabel.Text = "LEVEL: "..level
                    seaLabel.Text = "SEA: "..sea
                    targetLabel.Text = "TARGET: "..target
                    progressLabel.Text =
                        "PROGRESS: "..math.floor(p*100).."%"
                    remainLabel.Text =
                        "REMAINING: "..math.max(0,target-level)

                    bar.Size = UDim2.new(p,0,1,0)

                    statusLabel.Text = level >= target
                        and "STATUS: COMPLETED"
                        or "STATUS: RUNNING"
                end)
            else
                statusLabel.Text = "STATUS: PAUSED"
            end

            task.wait(1)
        end
    end)

    print("[MINIPRO] V4.2 GUI CREATED")
end)

if not success then
    warn("[MINIPRO ERROR] "..tostring(err))
end
