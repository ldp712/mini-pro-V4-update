
-- MINI PRO V5 TEST
-- GUI + LEVEL TRACKER + AUTO FARM COMBAT
-- Auto Quest: chua tich hop

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Player = Players.LocalPlayer

local running = false
local tracking = true
local targetLevel = 2800
local attackDistance = 18
local farmHeight = 8
local currentStatus = "READY"

local function getCharacter()
    return Player.Character
end

local function getRootPart(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid(character)
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function getLevel()
    local data = Player:FindFirstChild("Data")
    local level = data and data:FindFirstChild("Level")
    return level and level.Value or 0
end

local function getSea()
    local id = game.PlaceId
    if id == 2753915549 then return "FIRST SEA" end
    if id == 4442272183 then return "SECOND SEA" end
    if id == 7449423635 then return "THIRD SEA" end
    return "UNKNOWN"
end

local function equipMelee()
    local character = getCharacter()
    local backpack = Player:FindFirstChild("Backpack")
    if not character or not backpack then return end

    local equipped = character:FindFirstChildOfClass("Tool")
    if equipped and equipped.ToolTip == "Melee" then
        return equipped
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == "Melee" then
            local humanoid = getHumanoid(character)
            if humanoid then
                humanoid:EquipTool(tool)
                return tool
            end
        end
    end
end

local function findNearestEnemy()
    local character = getCharacter()
    local root = getRootPart(character)
    if not root then return nil end

    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end

    local nearest = nil
    local shortest = math.huge

    for _, mob in ipairs(enemies:GetChildren()) do
        local humanoid = getHumanoid(mob)
        local mobRoot = getRootPart(mob)

        if humanoid and mobRoot and humanoid.Health > 0 then
            local distance = (root.Position - mobRoot.Position).Magnitude
            if distance < shortest then
                shortest = distance
                nearest = mob
            end
        end
    end

    return nearest
end

local function attackEnemy(mob)
    local character = getCharacter()
    local root = getRootPart(character)
    local humanoid = getHumanoid(character)
    local mobRoot = getRootPart(mob)

    if not root or not humanoid or not mobRoot then return end
    if humanoid.Health <= 0 then return end

    local tool = equipMelee()

    root.CFrame = mobRoot.CFrame * CFrame.new(0, farmHeight, attackDistance)

    if tool then
        pcall(function()
            tool:Activate()
        end)
    end
end

-- GUI
local function getGuiRoot()
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    return Player:WaitForChild("PlayerGui")
end

local rootGui = getGuiRoot()
local old = rootGui:FindFirstChild("MiniProV5")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MiniProV5"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = rootGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(310, 360)
main.Position = UDim2.new(0.5, -155, 0.5, -180)
main.BackgroundColor3 = Color3.fromRGB(18,25,39)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0,220,150)
stroke.Thickness = 2
stroke.Parent = main

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1,0,0,42)
header.BackgroundColor3 = Color3.fromRGB(0,145,105)
header.Text = "MINI PRO V5 TEST"
header.TextColor3 = Color3.new(1,1,1)
header.Font = Enum.Font.GothamBold
header.TextSize = 16
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0,12)

local function makeLabel(text, y)
    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(12,y)
    label.Size = UDim2.new(1,-24,0,25)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1,1,1)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Text = text
    label.Parent = main
    return label
end

local levelLabel = makeLabel("LEVEL: Loading...", 50)
local seaLabel = makeLabel("SEA: Loading...", 78)
local mobLabel = makeLabel("TARGET: None", 106)
local statusLabel = makeLabel("STATUS: READY", 134)

local function makeButton(text, y, color)
    local button = Instance.new("TextButton")
    button.Position = UDim2.fromOffset(12,y)
    button.Size = UDim2.new(1,-24,0,36)
    button.BackgroundColor3 = color
    button.TextColor3 = Color3.new(1,1,1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.Text = text
    button.Parent = main
    Instance.new("UICorner",button).CornerRadius = UDim.new(0,8)
    return button
end

local farmButton = makeButton("AUTO FARM: OFF", 175, Color3.fromRGB(120,45,45))
local trackButton = makeButton("TRACKING: ON", 219, Color3.fromRGB(0,125,85))
local closeButton = makeButton("CLOSE", 263, Color3.fromRGB(55,65,80))

farmButton.MouseButton1Click:Connect(function()
    running = not running
    farmButton.Text = running and "AUTO FARM: ON" or "AUTO FARM: OFF"
    farmButton.BackgroundColor3 = running
        and Color3.fromRGB(0,145,90)
        or Color3.fromRGB(120,45,45)
    currentStatus = running and "FARMING" or "STOPPED"
end)

trackButton.MouseButton1Click:Connect(function()
    tracking = not tracking
    trackButton.Text = tracking and "TRACKING: ON" or "TRACKING: OFF"
end)

closeButton.MouseButton1Click:Connect(function()
    running = false
    gui:Destroy()
end)

-- Drag GUI
local dragging = false
local dragStart, startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- AUTO FARM LOOP
task.spawn(function()
    while gui.Parent do
        task.wait(0.25)

        if running then
            local character = getCharacter()
            local humanoid = getHumanoid(character)

            if not character or not humanoid or humanoid.Health <= 0 then
                currentStatus = "WAITING FOR RESPAWN"
            elseif getLevel() >= targetLevel then
                running = false
                currentStatus = "LEVEL COMPLETED"
                farmButton.Text = "AUTO FARM: OFF"
                farmButton.BackgroundColor3 = Color3.fromRGB(120,45,45)
            else
                local mob = findNearestEnemy()

                if mob then
                    mobLabel.Text = "TARGET: " .. mob.Name
                    currentStatus = "ATTACKING"
                    pcall(function()
                        attackEnemy(mob)
                    end)
                else
                    mobLabel.Text = "TARGET: None"
                    currentStatus = "NO ENEMY FOUND"
                end
            end
        end

        if tracking then
            levelLabel.Text = "LEVEL: " .. getLevel()
            seaLabel.Text = "SEA: " .. getSea()
            statusLabel.Text = "STATUS: " .. currentStatus
        end
    end
end)

print("[MINI PRO] V5 TEST LOADED")
