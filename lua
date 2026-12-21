
-- MINI PRO V6 - AUTO QUEST + AUTO FARM
-- Delta / Blox Fruits
-- Prototype

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local Player = Players.LocalPlayer

local Running = false
local Busy = false

local QuestData = {
    {1, 9, "Bandit", "Bandit Quest"},
    {10, 14, "Monkey", "Jungle Quest"},
    {15, 29, "Gorilla", "Jungle Quest"},
    {30, 39, "Pirate", "Buggy Quest"},
    {40, 59, "Brute", "Buggy Quest"},
    {60, 74, "Desert Bandit", "Desert Quest"},
    {75, 89, "Desert Officer", "Desert Quest"},
    {90, 99, "Snow Bandit", "Snow Quest"},
    {100, 119, "Snowman", "Snow Quest"},
    {120, 149, "Chief Petty Officer", "Marine Quest"},
    {150, 174, "Sky Bandit", "Sky Quest"},
    {175, 189, "Dark Master", "Sky Quest"},
    {190, 209, "Prisoner", "Prisoner Quest"},
    {210, 249, "Dangerous Prisoner", "Prisoner Quest"},
    {250, 274, "Toga Warrior", "Colosseum Quest"},
    {275, 299, "Gladiator", "Colosseum Quest"},
    {300, 324, "Military Soldier", "Military Quest"},
    {325, 374, "Military Spy", "Military Quest"},
    {375, 399, "Fishman Warrior", "Fishman Quest"},
    {400, 449, "Fishman Commando", "Fishman Quest"},
    {450, 474, "God's Guard", "Sky Quest"},
    {475, 524, "Shanda", "Sky Quest"},
    {525, 549, "Royal Squad", "Sky Quest"},
    {550, 624, "Galley Pirate", "Galley Quest"},
    {625, 699, "Galley Captain", "Galley Quest"},
    {700, 724, "Raider", "Area 1 Quest"},
    {725, 774, "Mercenary", "Area 1 Quest"},
    {775, 799, "Swan Pirate", "Area 2 Quest"},
    {800, 874, "Factory Staff", "Area 2 Quest"},
    {875, 899, "Marine Lieutenant", "Marine Quest"},
    {900, 949, "Marine Captain", "Marine Quest"},
    {950, 999, "Zombie", "Zombie Quest"},
    {1000, 1049, "Vampire", "Zombie Quest"},
    {1050, 1099, "Snow Trooper", "Snow Quest"},
    {1100, 1124, "Winter Warrior", "Snow Quest"},
    {1125, 1174, "Lab Subordinate", "Lab Quest"},
    {1175, 1199, "Horned Warrior", "Lab Quest"},
    {1200, 1249, "Magma Ninja", "Magma Quest"},
    {1250, 1274, "Lava Pirate", "Magma Quest"},
    {1275, 1299, "Ship Deckhand", "Ship Quest"},
    {1300, 1324, "Ship Engineer", "Ship Quest"},
    {1325, 1349, "Ship Steward", "Ship Quest"},
    {1350, 1374, "Ship Officer", "Ship Quest"},
    {1375, 1424, "Arctic Warrior", "Ice Quest"},
    {1425, 1449, "Snow Lurker", "Ice Quest"},
    {1450, 1499, "Sea Soldier", "Sea Quest"},
    {1500, 1524, "Pirate Millionaire", "Port Town Quest"},
    {1525, 1574, "Pistol Billionaire", "Port Town Quest"},
    {1575, 1599, "Dragon Crew Warrior", "Hydra Quest"},
    {1600, 1624, "Dragon Crew Archer", "Hydra Quest"},
    {1625, 1649, "Female Islander", "Great Tree Quest"},
    {1650, 1699, "Giant Islander", "Great Tree Quest"},
    {1700, 1724, "Marine Commodore", "Floating Turtle Quest"},
    {1725, 1774, "Marine Rear Admiral", "Floating Turtle Quest"},
    {1775, 1799, "Fishman Raider", "Floating Turtle Quest"},
    {1800, 1824, "Fishman Captain", "Floating Turtle Quest"},
    {1825, 1849, "Forest Pirate", "Floating Turtle Quest"},
    {1850, 1899, "Mythological Pirate", "Floating Turtle Quest"},
    {1900, 1924, "Jungle Pirate", "Floating Turtle Quest"},
    {1925, 1974, "Musketeer Pirate", "Floating Turtle Quest"},
    {1975, 1999, "Reborn Skeleton", "Haunted Quest"},
    {2000, 2024, "Living Zombie", "Haunted Quest"},
    {2025, 2049, "Demonic Soul", "Haunted Quest"},
    {2050, 2074, "Possessed Mummy", "Haunted Quest"},
    {2075, 2099, "Peanut Scout", "Peanut Quest"},
    {2100, 2124, "Peanut President", "Peanut Quest"},
    {2125, 2149, "Ice Cream Chef", "Ice Cream Quest"},
    {2150, 2199, "Ice Cream Commander", "Ice Cream Quest"},
    {2200, 2224, "Cookie Crafter", "Cake Quest"},
    {2225, 2249, "Cake Guard", "Cake Quest"},
    {2250, 2274, "Baking Staff", "Cake Quest"},
    {2275, 2299, "Head Baker", "Cake Quest"},
    {2300, 2324, "Cocoa Warrior", "Chocolate Quest"},
    {2325, 2349, "Chocolate Bar Battler", "Chocolate Quest"},
    {2350, 2374, "Sweet Thief", "Candy Quest"},
    {2375, 2399, "Candy Rebel", "Candy Quest"},
    {2400, 2424, "Candy Pirate", "Candy Quest"},
    {2425, 2449, "Snow Demon", "Candy Quest"},
    {2450, 2474, "Isle Outlaw", "Tiki Quest"},
    {2475, 2499, "Island Boy", "Tiki Quest"},
    {2500, 2524, "Sun-kissed Warrior", "Tiki Quest"},
    {2525, 2549, "Isle Champion", "Tiki Quest"},
}

local function level()
    local d = Player:FindFirstChild("Data")
    local v = d and d:FindFirstChild("Level")
    return v and v.Value or 1
end

local function getQuest()
    for _, v in ipairs(QuestData) do
        if level() >= v[1] and level() <= v[2] then
            return v
        end
    end
end

local function character()
    return Player.Character
end

local function root()
    local c = character()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function findMob(name)
    local folder = workspace:FindFirstChild("Enemies")
    local r = root()
    if not folder or not r then return nil end

    local best, distance = nil, math.huge

    for _, mob in ipairs(folder:GetChildren()) do
        local h = mob:FindFirstChildOfClass("Humanoid")
        local mr = mob:FindFirstChild("HumanoidRootPart")

        if mob:IsA("Model") and h and mr and h.Health > 0
        and mob.Name:lower():find(name:lower(), 1, true) then
            local d = (r.Position - mr.Position).Magnitude
            if d < distance then
                best, distance = mob, d
            end
        end
    end

    return best
end

-- Tìm NPC quest và tương tác prompt/clickdetector
local function interactNPC()
    local r = root()
    if not r then return false end

    local best, shortest = nil, math.huge

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            local part = obj.Parent
            if part and part:IsA("BasePart") then
                local d = (r.Position - part.Position).Magnitude
                if d < shortest and d < 30 then
                    best, shortest = obj, d
                end
            end
        end
    end

    if best then
        pcall(function()
            fireproximityprompt(best)
        end)
        return true
    end

    return false
end

local function equipMelee()
    local c = character()
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local bag = Player:FindFirstChildOfClass("Backpack")
    if not c or not h or not bag then return end

    for _, tool in ipairs(bag:GetChildren()) do
        if tool:IsA("Tool") then
            local n = tool.Name:lower()
            if not n:find("sword") and not n:find("gun")
            and not n:find("fruit") then
                h:EquipTool(tool)
                return
            end
        end
    end
end

local function attack(mob)
    local r = root()
    local mr = mob:FindFirstChild("HumanoidRootPart")
    local mh = mob:FindFirstChildOfClass("Humanoid")
    if not r or not mr or not mh or mh.Health <= 0 then return end

    equipMelee()
    r.CFrame = mr.CFrame * CFrame.new(0, 0, 7)

    local c = character()
    if c then
        for _, tool in ipairs(c:GetChildren()) do
            if tool:IsA("Tool") then
                pcall(function()
                    tool:Activate()
                end)
            end
        end
    end
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MiniProV6"
gui.ResetOnSpawn = false

local parent = game:GetService("CoreGui")
pcall(function()
    gui.Parent = parent
end)
if not gui.Parent then
    gui.Parent = Player:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(260, 175)
frame.Position = UDim2.new(0.1, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundColor3 = Color3.fromRGB(0, 130, 100)
title.Text = "MINI PRO V6 - AUTO QUEST"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 13

local info = Instance.new("TextLabel", frame)
info.Position = UDim2.fromOffset(8, 42)
info.Size = UDim2.new(1, -16, 0, 65)
info.BackgroundTransparency = 1
info.TextColor3 = Color3.new(1, 1, 1)
info.TextXAlignment = Enum.TextXAlignment.Left
info.TextWrapped = true
info.Font = Enum.Font.Gotham
info.TextSize = 12

local start = Instance.new("TextButton", frame)
start.Position = UDim2.fromOffset(8, 115)
start.Size = UDim2.fromOffset(115, 40)
start.Text = "START"
start.BackgroundColor3 = Color3.fromRGB(0, 150, 80)
start.TextColor3 = Color3.new(1, 1, 1)

local stop = Instance.new("TextButton", frame)
stop.Position = UDim2.fromOffset(137, 115)
stop.Size = UDim2.fromOffset(115, 40)
stop.Text = "STOP"
stop.BackgroundColor3 = Color3.fromRGB(170, 45, 45)
stop.TextColor3 = Color3.new(1, 1, 1)

start.MouseButton1Click:Connect(function()
    Running = true
end)

stop.MouseButton1Click:Connect(function()
    Running = false
end)

-- MAIN LOOP
task.spawn(function()
    while gui.Parent do
        local data = getQuest()
        local mobName = data and data[3] or "Unknown"
        local questName = data and data[4] or "Unknown"

        if Running and not Busy then
            Busy = true

            local mob = findMob(mobName)

            if mob then
                info.Text = "LEVEL: " .. level()
                    .. "\nQUEST: " .. questName
                    .. "\nTARGET: " .. mobName
                    .. "\nSTATUS: FARMING"

                pcall(function()
                    attack(mob)
                end)
            else
                info.Text = "LEVEL: " .. level()
                    .. "\nQUEST: " .. questName
                    .. "\nTARGET: " .. mobName
                    .. "\nSTATUS: FINDING QUEST NPC"

                -- Prototype only: this searches nearby prompts.
                -- It does not identify the correct quest NPC.
                interactNPC()
            end

            Busy = false
        else
            info.Text = "LEVEL: " .. level()
                .. "\nQUEST: " .. questName
                .. "\nTARGET: " .. mobName
                .. "\nSTATUS: " .. (Running and "WORKING" or "STOPPED")
        end

        task.wait(0.4)
    end
end)

print("MINI PRO V6 loaded")
