
--[[
    GROWBLOX ITEM ANALYZER v2.0
    Read-only client-visible inspection
    Does not modify game state.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local Results = {}
local Seen = {}
local Scanned = 0
local MAX_RESULTS = 3000

local function safeName(obj)
    local ok, result = pcall(function()
        return obj:GetFullName()
    end)
    return ok and result or obj.Name
end

local function clean(value)
    local s = tostring(value)
    s = s:gsub("[\r\n]", " ")
    return s:sub(1, 250)
end

local function isInterestingKey(key)
    key = string.lower(tostring(key))
    local words = {
        "item", "id", "name", "rarity", "type",
        "category", "seed", "block", "price",
        "level", "amount", "count", "texture",
        "image", "icon", "grow", "trade",
        "description", "value"
    }

    for _, word in ipairs(words) do
        if key:find(word, 1, true) then
            return true
        end
    end
    return false
end

local function isItemContext(path)
    local p = string.lower(path)
    local words = {
        "item", "catalog", "database", "inventory",
        "backpack", "seed", "block", "crop",
        "shop", "trade", "collection", "itemdata"
    }

    for _, word in ipairs(words) do
        if p:find(word, 1, true) then
            return true
        end
    end
    return false
end

local function addRecord(obj, source)
    if #Results >= MAX_RESULTS then
        return
    end

    local path = safeName(obj)
    local attributes = {}

    local ok, attrs = pcall(function()
        return obj:GetAttributes()
    end)

    if ok then
        for key, value in pairs(attrs) do
            if isInterestingKey(key) then
                attributes[#attributes + 1] =
                    clean(key) .. "=" .. clean(value)
            end
        end
    end

    local valueData = ""
    if obj:IsA("ValueBase") then
        pcall(function()
            valueData = clean(obj.Value)
        end)
    end

    local asset = ""
    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
        pcall(function()
            asset = obj.Image
        end)
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        pcall(function()
            asset = obj.Texture
        end)
    elseif obj:IsA("MeshPart") then
        pcall(function()
            asset = obj.MeshId
        end)
    end

    local relevant =
        #attributes > 0
        or valueData ~= ""
        or asset ~= ""
        or isItemContext(path)
        or obj:IsA("Tool")

    if not relevant then
        return
    end

    local key = path .. "|" .. valueData .. "|" .. asset
    if Seen[key] then
        return
    end
    Seen[key] = true

    Results[#Results + 1] = {
        source = source,
        class = obj.ClassName,
        name = obj.Name,
        path = path,
        value = valueData,
        asset = asset,
        attributes = table.concat(attributes, "; ")
    }
end

local function scanRoot(root, source)
    if not root then return end

    local descendants = {}
    local ok = pcall(function()
        descendants = root:GetDescendants()
    end)

    if not ok then return end

    for _, obj in ipairs(descendants) do
        Scanned += 1
        pcall(function()
            addRecord(obj, source)
        end)
    end

    pcall(function()
        addRecord(root, source)
    end)
end

print("================================")
print("GROWBLOX ITEM ANALYZER v2.0")
print("Starting read-only scan...")
print("================================")

-- Client-replicated objects
scanRoot(ReplicatedStorage, "ReplicatedStorage")

-- Player interface
local playerGui = Player:FindFirstChildOfClass("PlayerGui")
scanRoot(playerGui, "PlayerGui")

-- Player backpack
scanRoot(Player:FindFirstChildOfClass("Backpack"), "Backpack")

-- Character
scanRoot(Player.Character, "Character")

-- Workspace objects
scanRoot(Workspace, "Workspace")

local lines = {}

lines[#lines + 1] = "GROWBLOX ITEM ANALYZER v2.0"
lines[#lines + 1] = "Player: " .. Player.Name
lines[#lines + 1] = "Scanned objects: " .. Scanned
lines[#lines + 1] = "Candidate records: " .. #Results
lines[#lines + 1] = "================================"

for i, item in ipairs(Results) do
    lines[#lines + 1] = string.format(
        "[%d] %s | %s",
        i,
        item.class,
        item.name
    )
    lines[#lines + 1] = "Source: " .. item.source
    lines[#lines + 1] = "Path: " .. item.path

    if item.value ~= "" then
        lines[#lines + 1] = "Value: " .. item.value
    end

    if item.asset ~= "" then
        lines[#lines + 1] = "Asset: " .. item.asset
    end

    if item.attributes ~= "" then
        lines[#lines + 1] =
            "Attributes: " .. item.attributes
    end

    lines[#lines + 1] = "--------------------------------"
end

local report = table.concat(lines, "\n")

print("SCAN COMPLETE")
print("Records: " .. #Results)
print("Report characters: " .. #report)

if setclipboard then
    local ok = pcall(setclipboard, report)
    if ok then
        print("REPORT COPIED TO CLIPBOARD")
    else
        warn("Clipboard failed. Use the output instead.")
    end
else
    warn("Clipboard unavailable in this executor.")
end

print("================================")
print("END OF ANALYSIS")
print("================================")
