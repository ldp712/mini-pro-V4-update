
-- MINI PRO - AUTO CHEST ONLY
-- Delta Android | Blox Fruits
-- No auto server hop

if getgenv().ChestFarmRunning then
    getgenv().ChestFarmRunning = false
    warn("[ChestFarm] Đang dừng script cũ...")
    return
end

getgenv().ChestFarmRunning = true

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

local MAX_CHESTS = 60
local TWEEN_SPEED = 250
local TOUCH_WAIT = 1.5
local CONFIRM_WAIT = 5

local ChestCount = 0
local Visited = {}
local StartedAt = os.clock()

local function Running()
    return getgenv().ChestFarmRunning == true
end

local function GetRoot()
    local character = Player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function HasTargetItem()
    local names = {
        ["fist of darkness"] = true,
        ["god's chalice"] = true
    }

    local backpack = Player:FindFirstChild("Backpack")
    local character = Player.Character

    for _, container in ipairs({backpack, character}) do
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if names[string.lower(item.Name)] then
                    return item.Name
                end
            end
        end
    end

    return nil
end

local function GetPart(obj)
    if obj:IsA("BasePart") then
        return obj
    end

    if obj:IsA("Model") then
        if obj.PrimaryPart then
            return obj.PrimaryPart
        end

        return obj:FindFirstChildWhichIsA("BasePart", true)
    end

    return nil
end

local function IsChest(obj)
    return (obj:IsA("Model") or obj:IsA("BasePart"))
        and string.find(string.lower(obj.Name), "chest", 1, true) ~= nil
end

local function HasChestAncestor(obj)
    local parent = obj.Parent

    while parent and parent ~= workspace do
        if IsChest(parent) then
            return true
        end
        parent = parent.Parent
    end

    return false
end

local function FindChests()
    local result = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if IsChest(obj) and not HasChestAncestor(obj) then
            local part = GetPart(obj)

            if part and not Visited[obj] then
                table.insert(result, {
                    Object = obj,
                    Part = part,
                    Distance = (GetRoot() and
                        (GetRoot().Position - part.Position).Magnitude) or math.huge
                })
            end
        end
    end

    table.sort(result, function(a, b)
        return a.Distance < b.Distance
    end)

    return result
end

local function StillExists(obj)
    return obj and obj:IsDescendantOf(workspace)
end

local function MoveTo(part)
    local root = GetRoot()
    if not root or not part or not part.Parent then
        return false
    end

    local distance = (root.Position - part.Position).Magnitude
    local duration = math.max(distance / TWEEN_SPEED, 0.15)

    local tween = TweenService:Create(
        root,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        {CFrame = part.CFrame + Vector3.new(0, 2, 0)}
    )

    tween:Play()

    local finished = false
    local connection

    connection = tween.Completed:Connect(function()
        finished = true
        if connection then
            connection:Disconnect()
        end
    end)

    local timeout = os.clock() + duration + 3

    while Running() and not finished and os.clock() < timeout do
        RunService.Heartbeat:Wait()
    end

    if not Running() then
        tween:Cancel()
        return false
    end

    return true
end

local function TouchChest(obj, part)
    if not StillExists(obj) or not part.Parent then
        return false
    end

    local root = GetRoot()
    if not root then
        return false
    end

    if typeof(firetouchinterest) == "function" then
        pcall(function()
            firetouchinterest(root, part, 0)
            task.wait(0.15)
            firetouchinterest(root, part, 1)
        end)
    end

    task.wait(TOUCH_WAIT)

    local deadline = os.clock() + CONFIRM_WAIT

    while Running() and os.clock() < deadline do
        if not StillExists(obj) then
            return true
        end

        if HasTargetItem() then
            return true
        end

        if typeof(firetouchinterest) == "function" then
            pcall(function()
                firetouchinterest(root, part, 0)
                task.wait(0.1)
                firetouchinterest(root, part, 1)
            end)
        end

        task.wait(0.5)
    end

    return not StillExists(obj)
end

-- Status GUI
local oldGui = Player.PlayerGui:FindFirstChild("ChestFarmStatus")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "ChestFarmStatus"
gui.ResetOnSpawn = false
gui.Parent = Player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 250, 0, 82)
label.Position = UDim2.new(0, 12, 0, 100)
label.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
label.BackgroundTransparency = 0.15
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextSize = 14
label.Font = Enum.Font.GothamBold
label.TextWrapped = true
label.Parent = gui

local function UpdateStatus(message)
    if label and label.Parent then
        label.Text =
            "AUTO CHEST | " .. ChestCount .. "/" .. MAX_CHESTS ..
            "\nThời gian chạy: " ..
            tostring(math.floor(os.clock() - StartedAt)) .. " giây" ..
            "\n" .. message
    end
end

-- Main
task.spawn(function()
    UpdateStatus("Đang tìm rương...")

    while Running() do
        local item = HasTargetItem()

        if item then
            UpdateStatus("Đã có " .. item .. " - Đã dừng")
            break
        end

        if ChestCount >= MAX_CHESTS then
            UpdateStatus("Đã đủ 60 rương - Dừng")
            break
        end

        local chests = FindChests()

        if #chests == 0 then
            UpdateStatus("Không còn rương chưa nhặt - Dừng")
            break
        end

        local target = chests[1]
        local obj = target.Object
        local part = target.Part

        UpdateStatus("Đang tới: " .. obj.Name)

        if MoveTo(part) and Running() then
            UpdateStatus("Đang nhặt: " .. obj.Name)

            if TouchChest(obj, part) then
                ChestCount = ChestCount + 1
                Visited[obj] = true
                UpdateStatus("Nhặt thành công!")
            else
                Visited[obj] = true
                UpdateStatus("Không xác nhận được rương: " .. obj.Name)
                task.wait(1)
            end
        end

        task.wait(0.3)
    end

    getgenv().ChestFarmRunning = false
    UpdateStatus("ĐÃ DỪNG | " .. ChestCount .. " rương")

    warn("[ChestFarm] Đã dừng. Số rương xác nhận: " .. ChestCount)
end)
