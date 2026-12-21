
-- MINI PRO V6 - AUTO FARM MELEE
-- Blox Fruits | Delta Executor
-- Prototype: level target + melee combat

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
local Running = false
local AttackDistance = 8
local FarmConnection

local function getCharacter()
    return Player.Character
end

local function getRoot()
    local char = getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getLevel()
    local data = Player:FindFirstChild("Data")
    local level = data and data:FindFirstChild("Level")
    return level and level.Value or 1
end

-- Mục tiêu theo level (bảng thử nghiệm)
local LevelData = {
    {1, 9, "Bandit"},
    {10, 14, "Monkey"},
    {15, 29, "Gorilla"},
    {30, 39, "Pirate"},
    {40, 59, "Brute"},
    {60, 74, "Desert Bandit"},
    {75, 89, "Desert Officer"},
    {90, 99, "Snow Bandit"},
    {100, 119, "Snowman"},
    {120, 149, "Chief Petty Officer"},
    {150, 174, "Sky Bandit"},
    {175, 189, "Dark Master"},
    {190, 209, "Prisoner"},
    {210, 249, "Dangerous Prisoner"},
    {250, 274, "Toga Warrior"},
    {275, 299, "Gladiator"},
    {300, 324, "Military Soldier"},
    {325, 374, "Military Spy"},
    {375, 399, "Fishman Warrior"},
    {400, 449, "Fishman Commando"},
    {450, 474, "God's Guard"},
    {475, 524, "Shanda"},
    {525, 549, "Royal Squad"},
    {550, 624, "Galley Pirate"},
    {625, 699, "Galley Captain"},
    {700, 724, "Raider"},
    {725, 774, "Mercenary"},
    {775, 799, "Swan Pirate"},
    {800, 874, "Factory Staff"},
    {875, 899, "Marine Lieutenant"},
    {900, 949, "Marine Captain"},
    {950, 999, "Zombie"},
    {1000, 1049, "Vampire"},
    {1050, 1099, "Snow Trooper"},
    {1100, 1124, "Winter Warrior"},
    {1125, 1174, "Lab Subordinate"},
    {1175, 1199, "Horned Warrior"},
    {1200, 1249, "Magma Ninja"},
    {1250, 1274, "Lava Pirate"},
    {1275, 1299, "Ship Deckhand"},
    {1300, 1324, "Ship Engineer"},
    {1325, 1349, "Ship Steward"},
    {1350, 1374, "Ship Officer"},
    {1375, 1424, "Arctic Warrior"},
    {1425, 1449, "Snow Lurker"},
    {1450, 1499, "Sea Soldier"},
    {1500, 1524, "Pirate Millionaire"},
    {1525, 1574, "Pistol Billionaire"},
    {1575, 1599, "Dragon Crew Warrior"},
    {1600, 1624, "Dragon Crew Archer"},
    {1625, ೇ1649, "Female Islander"},
    {1650, 1699, "Giant Islander"},
    {1700, 1724, "Marine Commodore"},
    {1725, 1774, "Marine Rear Admiral"},
    {1775, 1799, "Fishman Raider"},
    {1800, 1824, "Fishman Captain"},
    {1825, 1849, "Forest Pirate"},
    {1850, 1899, "Mythological Pirate"},
    {1900, 1924, "Jungle Pirate"},
    {1925, 1974, "Musketeer Pirate"},
    {1975, 1999, "Reborn Skeleton"},
    {2000, 2024, "Living Zombie"},
    {2025, 2049, "Demonic Soul"},
    {2050, 2074, "Posessed Mummy"},
    {2075, 2099, "Peanut Scout"},
    {2100, 2124, "Peanut President"},
    {2125, 2149, "Ice Cream Chef"},
    {2150, 2199, "Ice Cream Commander"},
    {2200, 2224, "Cookie Crafter"},
    {2225, 2249, "Cake Guard"},
    {2250, 2274, "Baking Staff"},
    {2275, 2299, "Head Baker"},
    {2300, 2324, "Cocoa Warrior"},
    {2325, 2349, "Chocolate Bar Battler"},
    {2350, 2374, "Sweet Thief"},
    {2375, 2399, "Candy Rebel"},
    {2400, 2424, "Candy Pirate"},
    {2425, 2449, "Snow Demon"},
    {2450, 2474, "Isle Outlaw"},
    {2475, 2499, "Island Boy"},
    {2500, 2524, "Sun-kissed Warrior"},
    {2525, 2549, "Isle Champion"},
    {2550, 2574, "Marine Commodore"},
    {2575, 2599, "Marine Rear Admiral"},
    {2600, 2800, "Tiki"}
}

local function getTargetName()
    local lv = getLevel()
    for _, row in ipairs(LevelData) do
        if lv >= row[1] and lv <= row[2] then
            return row[3]
        end
    end
    return "Bandit"
end

local function findTarget()
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end

    local root = getRoot()
    if not root then return nil end

    local targetName = getTargetName()
    local nearest, shortest = nil, math.huge

    for _, mob in ipairs(enemies:GetChildren()) do
        if mob:IsA("Model")
        and string.find(string.lower(mob.Name), string.lower(targetName), 1, true) then

            local hum = mob:FindFirstChildOfClass("Humanoid")
            local mobRoot = mob:FindFirstChild("HumanoidRootPart")

            if hum and mobRoot and hum.Health > 0 then
                local distance = (root.Position - mobRoot.Position).Magnitude
                if distance < shortest then
                    nearest = mob
                    shortest = distance
                end
            end
        end
    end

    return nearest
end

local function equipMelee()
    local char = getCharacter()
    local hum = getHumanoid()
    if not char or not hum then return end

    local backpack = Player:FindFirstChildOfClass("Backpack")
    if not backpack then return end

    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            local lower = string.lower(tool.Name)
            if not string.find(lower, "sword")
            and not string.find(lower, "gun")
            and not string.find(lower, "fruit") then
                hum:EquipTool(tool)
                return
            end
        end
    end
end

local function attackTarget(mob)
    local root = getRoot()
    local hum = getHumanoid()
    if not root or not hum then return end

    local mobRoot = mob:FindFirstChild("HumanoidRootPart")
    local mobHum = mob:FindFirstChildOfClass("Humanoid")
    if not mobRoot or not mobHum or mobHum.Health <= 0 then return end

    equipMelee()

    -- Di chuyển đến gần mục tiêu
    root.CFrame = mobRoot.CFrame * CFrame.new(0, 0, AttackDistance)

    -- Đánh bằng Tool đang trang bị
    local char = getCharacter()
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                pcall(function()
                    tool:Activate()
                end)
            end
        end
    end
end

-- GUI
pcall(function()
    local old = CoreGui:FindFirstChild("MiniProV6")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "MiniProV6"
gui.ResetOnSpawn = false

pcall(function()
    gui.Parent = CoreGui
end)
if not gui.Parent then
    gui.Parent = Player:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 230, 0, 155)
frame.Position = UDim2.new(0.05, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

local corner = Instance.new("UICorner", frame)
corner.CornerRadius = UDim.new(0, 9)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundTransparency = 1
title.Text = "MINI PRO V6 | AUTO FARM"
title.TextColor3 = Color3.fromRGB(255, 220, 80)
title.Font = Enum.Font.GothamBold
title.TextSize = 13

local info = Instance.new("TextLabel", frame)
info.Position = UDim2.new(0, 8, 0, 38)
info.Size = UDim2.new(1, -16, 0, 48)
info.BackgroundTransparency = 1
info.TextColor3 = Color3.new(1, 1, 1)
info.Font = Enum.Font.Gotham
info.TextSize = 12
info.TextWrapped = true
info.Text = "Level: ..."

local start = Instance.new("TextButton", frame)
start.Position = UDim2.new(0, 10, 0, 95)
start.Size = UDim2.new(0, 100, 0, 35)
start.Text = "START"
start.BackgroundColor3 = Color3.fromRGB(35, 160, 75)
start.TextColor3 = Color3.new(1, 1, 1)
start.Font = Enum.Font.GothamBold
start.TextSize = 13

local stop = Instance.new("TextButton", frame)
stop.Position = UDim2.new(0, 120, 0, 95)
stop.Size = UDim2.new(0, 100, 0, 35)
stop.Text = "STOP"
stop.BackgroundColor3 = Color3.fromRGB(180, 55, 55)
stop.TextColor3 = Color3.new(1, 1, 1)
stop.Font = Enum.Font.GothamBold
stop.TextSize = 13

start.MouseButton1Click:Connect(function()
    Running = true
    start.Text = "RUNNING"
end)

stop.MouseButton1Click:Connect(function()
    Running = false
    start.Text = "START"
end)

-- Main loop
task.spawn(function()
    while gui.Parent do
        if Running then
            local targetName = getTargetName()
            local target = findTarget()

            info.Text = "Level: " .. getLevel()
                .. "\nTarget: " .. targetName
                .. "\nStatus: " .. (target and "Farming" or "Finding mob")

            if target then
                pcall(function()
                    attackTarget(target)
                end)
            end
        else
            info.Text = "Level: " .. getLevel()
                .. "\nTarget: " .. getTargetName()
                .. "\nStatus: STOPPED"
        end

        task.wait(0.2)
    end
end)
