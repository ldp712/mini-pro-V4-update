
--========================================
-- MINI PRO V2 - AUTO CHEST ONLY
-- Blox Fruits | Delta
--========================================

if getgenv().ChestFarmRunning then
    getgenv().ChestFarmRunning = false
    return
end

getgenv().ChestFarmRunning = true

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

-- SETTINGS
local Speed = 250
local TouchDelay = 0.15

--========================================
-- CHECK TARGET ITEMS
--========================================

local function hasTargetItem()
    local targets = {
        ["Fist of Darkness"] = true,
        ["God's Chalice"] = true
    }

    local backpack = Player:FindFirstChild("Backpack")
    local character = Player.Character

    for name in pairs(targets) do
        if (backpack and backpack:FindFirstChild(name))
        or (character and character:FindFirstChild(name)) then
            return name
        end
    end

    return nil
end

--========================================
-- CHARACTER
--========================================

local function getRoot()
    local character = Player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

--========================================
-- CHEST DETECTION
--========================================

local function getChestPart(obj)
    if obj:IsA("BasePart") then
        return obj
    end

    if obj:IsA("Model") then
        return obj.PrimaryPart
            or obj:FindFirstChildWhichIsA("BasePart", true)
    end

    return nil
end

local function findChests()
    local result = {}
    local seen = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if string.find(string.lower(obj.Name), "chest") then
            local part = getChestPart(obj)

            if part and part.Parent and not seen[part] then
                seen[part] = true
                table.insert(result, part)
            end
        end
    end

    return result
end

local function getNearestChest()
    local root = getRoot()
    if not root then return nil end

    local nearest = nil
    local shortest = math.huge

    for _, chest in ipairs(findChests()) do
        if chest.Parent then
            local distance = (root.Position - chest.Position).Magnitude

            if distance < shortest then
                shortest = distance
                nearest = chest
            end
        end
    end

    return nearest
end

--========================================
-- MOVE TO CHEST
--========================================

local function collectChest(chest)
    local root = getRoot()

    if not root or not chest or not chest.Parent then
        return
    end

    local distance = (root.Position - chest.Position).Magnitude
    local duration = math.max(distance / Speed, 0.15)

    local tween = TweenService:Create(
        root,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        {
            CFrame = chest.CFrame * CFrame.new(0, 3, 0)
        }
    )

    tween:Play()

    local startTime = os.clock()

    while getgenv().ChestFarmRunning
        and chest.Parent
        and os.clock() - startTime < duration + 2 do

        if hasTargetItem() then
            break
        end

        task.wait(0.1)
    end

    tween:Cancel()

    if not getgenv().ChestFarmRunning then return end
    if hasTargetItem() then return end
    if not chest.Parent then return end

    if firetouchinterest then
        pcall(function()
            firetouchinterest(root, chest, 0)
            task.wait(TouchDelay)
            firetouchinterest(root, chest, 1)
        end)
    end

    task.wait(0.3)
end

--========================================
-- MAIN LOOP
--========================================

task.spawn(function()
    print("AUTO CHEST: STARTED")

    while getgenv().ChestFarmRunning do

        -- STOP WHEN ITEM FOUND
        local item = hasTargetItem()

        if item then
            getgenv().ChestFarmRunning = false
            print("FOUND: " .. item)
            print("AUTO CHEST: STOPPED")
            break
        end

        -- FIND NEXT CHEST
        local chest = getNearestChest()

        if chest then
            collectChest(chest)
        else
            task.wait(1)
        end

        task.wait(0.1)
    end

    print("AUTO CHEST: FINISHED")
end)

--========================================
-- MANUAL STOP COMMAND
--========================================
-- getgenv().ChestFarmRunning = false
