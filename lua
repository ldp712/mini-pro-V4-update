
--========================================
-- AUTO CHEST - STOP WHEN ITEM FOUND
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
local Speed = 250

-- ITEM CAN DUNG
local TargetItems = {
    ["Fist of Darkness"] = true,
    ["God's Chalice"] = true
}

-- KIEM TRA ITEM CUA CHINH MINH
local function HasTargetItem()
    local Backpack = Player:FindFirstChild("Backpack")
    local Character = Player.Character

    for Name in pairs(TargetItems) do
        if (Backpack and Backpack:FindFirstChild(Name))
        or (Character and Character:FindFirstChild(Name)) then
            return Name
        end
    end

    return nil
end

-- LAY NHAN VAT
local function GetRoot()
    local Character = Player.Character
    return Character and Character:FindFirstChild("HumanoidRootPart")
end

-- TIM PART CUA RUONG
local function GetChestPart(Object)
    if Object:IsA("BasePart") then
        return Object
    elseif Object:IsA("Model") then
        return Object.PrimaryPart
            or Object:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

-- TIM DANH SACH RUONG
local function FindChests()
    local Result = {}
    local Checked = {}

    for _, Object in ipairs(workspace:GetDescendants()) do
        if string.find(string.lower(Object.Name), "chest") then
            local Part = GetChestPart(Object)

            if Part and Part.Parent and not Checked[Part] then
                Checked[Part] = true
                table.insert(Result, Part)
            end
        end
    end

    return Result
end

-- TIM RUONG GAN NHAT
local function GetNearestChest()
    local Root = GetRoot()
    if not Root then return nil end

    local Nearest = nil
    local Shortest = math.huge

    for _, Chest in ipairs(FindChests()) do
        if Chest.Parent then
            local Distance =
                (Root.Position - Chest.Position).Magnitude

            if Distance < Shortest then
                Shortest = Distance
                Nearest = Chest
            end
        end
    end

    return Nearest
end

-- DI CHUYEN DEN RUONG
local function CollectChest(Chest)
    local Root = GetRoot()

    if not Root or not Chest or not Chest.Parent then
        return
    end

    local Distance =
        (Root.Position - Chest.Position).Magnitude

    local Duration = math.max(Distance / Speed, 0.15)

    local Tween = TweenService:Create(
        Root,
        TweenInfo.new(Duration, Enum.EasingStyle.Linear),
        {
            CFrame = Chest.CFrame * CFrame.new(0, 3, 0)
        }
    )

    Tween:Play()

    local Start = os.clock()

    while getgenv().ChestFarmRunning
        and Chest.Parent
        and os.clock() - Start < Duration + 2 do

        if HasTargetItem() then
            break
        end

        task.wait(0.1)
    end

    Tween:Cancel()

    if not getgenv().ChestFarmRunning then return end
    if HasTargetItem() then return end
    if not Chest.Parent then return end

    Root = GetRoot()
    if not Root then return end

    if firetouchinterest then
        pcall(function()
            firetouchinterest(Root, Chest, 0)
            task.wait(0.15)
            firetouchinterest(Root, Chest, 1)
        end)
    end

    task.wait(0.3)
end

-- VONG LAP CHINH
task.spawn(function()
    print("AUTO CHEST STARTED")

    while getgenv().ChestFarmRunning do

        local Item = HasTargetItem()

        if Item then
            getgenv().ChestFarmRunning = false
            print("FOUND ITEM: " .. Item)
            print("AUTO CHEST STOPPED")
            break
        end

        local Chest = GetNearestChest()

        if Chest then
            CollectChest(Chest)
        else
            task.wait(1)
        end

        task.wait(0.1)
    end

    print("AUTO CHEST FINISHED")
end)

-- LENH DUNG THU CONG:
-- getgenv().ChestFarmRunning = false
