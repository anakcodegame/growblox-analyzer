-- GrowBlox Auto-Farm & World Lock Bypass
-- Executor: Delta | Game: GrowBlox (Roblox)
-- Features: Auto Punch, Auto Farm Seeds, World Lock Unlocker

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- Config
local AUTO_PUNCH = true
local PUNCH_DELAY = 0.15
local AUTO_FARM_SEEDS = true
local SEED_NAMES = {"Worm", "Dirt", "Wood Block"} -- adjust per item name in-game
local WORLD_LOCK_BYPASS = true

-- Remote Functions/Events (adjust names via dump if needed)
local Remotes = {
    Punch = nil,
    PlaceBlock = nil,
    BreakBlock = nil,
    Interact = nil
}

-- Find remotes dynamically
for _, child in ipairs(ReplicatedStorage:GetDescendants()) do
    if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
        local name = child.Name:lower()
        if name:find("punch") then Remotes.Punch = child end
        if name:find("place") then Remotes.PlaceBlock = child end
        if name:find("break") then Remotes.BreakBlock = child end
        if name:find("interact") then Remotes.Interact = child end
    end
end

print("[GrowBlox Script] Loaded. Remotes found:")
for k, v in pairs(Remotes) do
    print("  " .. k .. ": " .. tostring(v))
end

-- Auto Punch Loop
if AUTO_PUNCH and Remotes.Punch then
    spawn(function()
        while wait(PUNCH_DELAY) do
            local character = LocalPlayer.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                local hrp = character.HumanoidRootPart
                -- Punch toward nearest breakable block
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and obj.Name:lower():find("block") then
                        local dist = (hrp.Position - obj.Position).Magnitude
                        if dist < 8 then
                            Remotes.Punch:FireServer(obj)
                            break
                        end
                    end
                end
            end
        end
    end)
end

-- Auto Farm Seeds
if AUTO_FARM_SEEDS then
    spawn(function()
        while wait(2) do
            local inventory = LocalPlayer:FindFirstChild("Inventory")
            if inventory then
                for _, seedName in ipairs(SEED_NAMES) do
                    local seedItem = inventory:FindFirstChild(seedName)
                    if seedItem and seedItem.Value > 0 then
                        -- Plant seed at random nearby dirt
                        for _, obj in ipairs(Workspace:GetDescendants()) do
                            if obj:IsA("BasePart") and obj.Name == "Dirt" then
                                if Remotes.PlaceBlock then
                                    Remotes.PlaceBlock:FireServer(obj, seedName)
                                end
                                wait(0.3)
                                break
                            end
                        end
                    end
                end
            end
        end
    end)
end

-- World Lock Bypass (client-side visual + interaction spoof)
if WORLD_LOCK_BYPASS then
    spawn(function()
        while wait(1) do
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") and obj.Name:lower():find("lock") then
                    local lockPart = obj:FindFirstChildWhichIsA("BasePart")
                    if lockPart then
                        -- Spoof ownership check
                        lockPart:SetAttribute("Owner", LocalPlayer.UserId)
                        lockPart:SetAttribute("Locked", false)
                    end
                end
            end
        end
    end)
end

-- GUI Toggle
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or game.CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 200, 0, 120)
Frame.Position = UDim2.new(0, 10, 0, 10)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local function addButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.Position = UDim2.new(0, 5, 0, #Frame:GetChildren() * 32 + 5)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.Text = text
    btn.MouseButton1Click:Connect(callback)
    btn.Parent = Frame
end

addButton("Toggle Auto-Punch", function()
    AUTO_PUNCH = not AUTO_PUNCH
    print("[GrowBlox] Auto-Punch: " .. tostring(AUTO_PUNCH))
end)

addButton("Toggle Auto-Farm", function()
    AUTO_FARM_SEEDS = not AUTO_FARM_SEEDS
    print("[GrowBlox] Auto-Farm: " .. tostring(AUTO_FARM_SEEDS))
end)

addButton("Dump Remotes", function()
    print("=== REMOTE DUMP ===")
    for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
        if r:IsA("RemoteEvent") or r:IsA("RemoteFunction") then
            print(r.ClassType .. ": " .. r.Name)
        end
    end
end)

print("[GrowBlox Script] Ready. Use GUI to toggle features.")
