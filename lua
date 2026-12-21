
-- MINI PRO - AUTO CHEST ONLY
-- Blox Fruits | Delta

if getgenv().ChestFarmRunning then
    getgenv().ChestFarmRunning = false
    return
end

getgenv().ChestFarmRunning = true

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local Speed = 250

local function getRoot()
    local char = Player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getPart(obj)
    if obj:IsA("BasePart") then
        return obj
    elseif obj:IsA("Model") then
        return obj.PrimaryPart
            or obj:FindFirstChildWhichIsA("BasePart", true)
    end
end

local function findChests()
    local chests = {}
    local checked = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if string.find(string.lower(obj.Name), "chest") then
            local part = getPart(obj)

            if part and part.Parent and not checked[part] then
                checked[part] = true
                table.insert(chests, part)
            end
        end
    end

    return chests
end

local function nearestChest()
    local root = getRoot()
    if not root then return nil end

    local nearest, minDistance = nil, math.huge

    for _, chest in ipairs(findChests()) do
        local distance = (root.Position - chest.Position).Magnitude

        if distance < minDistance then
            nearest = chest
            minDistance = distance
        end
    end

    return nearest
end

local function collectChest(chest)
    local root = getRoot()
    if not root or not chest or not chest.Parent then return end

    local distance = (root.Position - chest.Position).Magnitude
    local duration = math.max(distance / Speed, 0.15)

    local tween = TweenService:Create(
        root,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        {CFrame = chest.CFrame * CFrame.new(0, 3, 0)}
    )

    tween:Play()

    local started = os.clock()

    while getgenv().ChestFarmRunning
        and chest.Parent
        and os.clock() - started < duration + 2 do
        task.wait(0.1)
    end

    tween:Cancel()

    if not getgenv().ChestFarmRunning then return end
    if not chest.Parent then return end

    root = getRoot()
    if not root then return end

    if firetouchinterest then
        pcall(function()
            firetouchinterest(root, chest, 0)
            task.wait(0.15)
            firetouchinterest(root, chest, 1)
        end)
    end

    task.wait(0.3)
end

task.spawn(function()
    while getgenv().ChestFarmRunning do
        local chest = nearestChest()

        if chest then
            collectChest(chest)
        else
            task.wait(1)
        end

        task.wait(0.1)
    end
end)

print("MINI PRO AUTO CHEST STARTED")
