
--========================================
-- AUTO CHEST V3
-- CHEST FARM + SERVER HOP
--========================================

if getgenv().ChestFarmRunning then
    getgenv().ChestFarmRunning = false
    return
end

getgenv().ChestFarmRunning = true

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local Speed = 250
local HOP_DELAY = 3

local TargetItems = {
    ["Fist of Darkness"] = true,
    ["God's Chalice"] = true
}

local Visited = {}

-- CHECK ITEM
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

-- CHARACTER
local function GetRoot()
    local Character = Player.Character
    return Character and Character:FindFirstChild("HumanoidRootPart")
end

-- CHEST PART
local function GetChestPart(Object)
    if Object:IsA("BasePart") then
        return Object
    elseif Object:IsA("Model") then
        return Object.PrimaryPart
            or Object:FindFirstChildWhichIsA("BasePart", true)
    end
end

-- FIND CHESTS
local function FindChests()
    local Result = {}

    for _, Object in ipairs(workspace:GetDescendants()) do
        if string.find(string.lower(Object.Name), "chest") then
            local Part = GetChestPart(Object)

            if Part and Part.Parent and not Visited[Part] then
                table.insert(Result, Part)
            end
        end
    end

    return Result
end

-- NEAREST CHEST
local function GetNearestChest()
    local Root = GetRoot()
    if not Root then return nil end

    local Nearest
    local Shortest = math.huge

    for _, Chest in ipairs(FindChests()) do
        local Distance =
            (Root.Position - Chest.Position).Magnitude

        if Distance < Shortest then
            Shortest = Distance
            Nearest = Chest
        end
    end

    return Nearest
end

-- COLLECT
local function CollectChest(Chest)
    local Root = GetRoot()
    if not Root or not Chest or not Chest.Parent then
        return
    end

    Visited[Chest] = true

    local Distance =
        (Root.Position - Chest.Position).Magnitude

    local Duration = math.max(Distance / Speed, 0.15)

    local Tween = TweenService:Create(
        Root,
        TweenInfo.new(Duration, Enum.EasingStyle.Linear),
        {CFrame = Chest.CFrame * CFrame.new(0, 3, 0)}
    )

    Tween:Play()

    local Start = os.clock()

    while getgenv().ChestFarmRunning
        and Chest.Parent
        and os.clock() - Start < Duration + 2 do

        if HasTargetItem() then break end
        task.wait(0.1)
    end

    Tween:Cancel()

    if not getgenv().ChestFarmRunning then return end
    if HasTargetItem() then return end

    Root = GetRoot()

    if Root and Chest.Parent and firetouchinterest then
        pcall(function()
            firetouchinterest(Root, Chest, 0)
            task.wait(0.15)
            firetouchinterest(Root, Chest, 1)
        end)
    end

    task.wait(0.3)
end

-- SERVER HOP
local function ServerHop()
    if HasTargetItem() then return end

    print("CHESTS FINISHED - SEARCHING NEW SERVER")

    local URL = "https://games.roblox.com/v1/games/"
        .. game.PlaceId
        .. "/servers/Public?sortOrder=Asc&limit=100"

    local Request = request
        or http_request
        or (syn and syn.request)

    if not Request then
        warn("HTTP REQUEST NOT SUPPORTED")
        return
    end

    local Success, Response = pcall(function()
        return Request({
            Url = URL,
            Method = "GET"
        })
    end)

    if not Success or not Response or Response.StatusCode ~= 200 then
        warn("CANNOT GET SERVER LIST")
        return
    end

    local Data = HttpService:JSONDecode(Response.Body)

    for _, Server in ipairs(Data.data or {}) do
        if Server.id ~= game.JobId
            and Server.playing < Server.maxPlayers then

            if queue_on_teleport then
                queue_on_teleport(
                    'loadstring(game:HttpGet("https://raw.githubusercontent.com/ldp712/mini-pro-V4-update/refs/heads/main/lua"))()'
                )
            end

            local OK, Error = pcall(function()
                TeleportService:TeleportToPlaceInstance(
                    game.PlaceId,
                    Server.id,
                    Player
                )
            end)

            if OK then
                return
            else
                warn(Error)
            end
        end
    end

    warn("NO AVAILABLE SERVER FOUND")
end

-- MAIN
task.spawn(function()
    print("AUTO CHEST V3 STARTED")

    while getgenv().ChestFarmRunning do
        local Item = HasTargetItem()

        if Item then
            getgenv().ChestFarmRunning = false
            print("ITEM FOUND: " .. Item)
            print("AUTO CHEST STOPPED")
            break
        end

        local Chest = GetNearestChest()

        if Chest then
            CollectChest(Chest)
        else
            task.wait(HOP_DELAY)

            if not HasTargetItem() then
                ServerHop()
                break
            end
        end

        task.wait(0.1)
    end
end)

print("AUTO CHEST V3 LOADED")
