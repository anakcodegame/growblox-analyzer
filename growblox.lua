--[[
    STRUCTURE
    Config   : single settings block
    Core     : inventory grid finder (PlayerGui), slot reader, Backpack/tool reader
    Features : stats aggregation, auto refresh loop
    UI       : ScreenGui panel (list, total, refresh, unload)
    Note     : grid = frame dengan >= MinSlots GuiButton berukuran sama
]]

local Config = {
    RefreshInterval = 3,
    MinSlots = 8,
    MaxScanDepth = 20,
    NameAttributes = { "ItemName", "Item", "Name", "DisplayName" },
    Colors = {
        Base = Color3.fromRGB(18, 18, 20),
        Surface = Color3.fromRGB(28, 28, 31),
        Text = Color3.fromRGB(228, 228, 231),
        Muted = Color3.fromRGB(140, 140, 147),
        Accent = Color3.fromRGB(229, 169, 61),
        Danger = Color3.fromRGB(229, 77, 77),
        Stroke = Color3.fromRGB(46, 46, 51),
    },
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local Connections = {}
local Running = true
local Stats = {}

-- helpers
local function trim(s)
    return (string.gsub(tostring(s or ""), "^%s*(.-)%s*$", "%1"))
end

local function isQuantity(text)
    local t = trim(text)
    return string.match(t, "^[xX]?%s*(%d+)$") ~= nil, tonumber(string.match(t, "(%d+)$"))
end

local function addItem(name, amount)
    if not name or name == "" or not amount or amount <= 0 then return end
    Stats[name] = (Stats[name] or 0) + amount
end

-- Backpack + equipped tools
local function scanTools()
    local function readContainer(container)
        if not container then return end
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("Tool") then
                local amt = child:GetAttribute("Amount") or child:GetAttribute("Count") or 1
                addItem(child.Name, tonumber(amt) or 1)
            end
        end
    end
    readContainer(LP:FindFirstChildOfClass("Backpack"))
    readContainer(LP.Character)
end

-- read name + quantity from a single slot button
local function readSlot(slot)
    local name, qty

    for _, attr in ipairs(Config.NameAttributes) do
        local v = slot:GetAttribute(attr)
        if v and trim(v) ~= "" then name = trim(v) break end
    end

    local qtyAttr = slot:GetAttribute("Amount") or slot:GetAttribute("Count")
    if qtyAttr then qty = tonumber(qtyAttr) end

    for _, d in ipairs(slot:GetDescendants()) do
        if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
            local isNum, num = isQuantity(d.Text)
            if isNum and not qty then
                qty = num
            elseif not isNum and not name then
                name = trim(d.Text)
            end
        end
    end

    if not name then name = slot.Name end
    return name, qty
end

-- find inventory grid: a container holding several same-size visible buttons
local function findGrids(root, out, depth)
    depth = depth or 0
    if depth > Config.MaxScanDepth then return out end

    local buttons = {}
    for _, c in ipairs(root:GetChildren()) do
        if c:IsA("GuiButton") and c.Visible then
            table.insert(buttons, c)
        end
    end
    if #buttons >= Config.MinSlots then
        table.insert(out, { container = root, slots = buttons })
    end

    for _, c in ipairs(root:GetChildren()) do
        findGrids(c, out, depth + 1)
    end
    return out
end

local function scanGrids()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return end

    for _, grid in ipairs(findGrids(pg, {}, 0)) do
        for _, slot in ipairs(grid.slots) do
            local name, qty = readSlot(slot)
            if name and qty then addItem(name, qty) end
        end
    end
end

local function refreshStats()
    Stats = {}
    scanTools()
    scanGrids()
end

-- UI
local gui = Instance.new("ScreenGui")
gui.Name = "NullInv"
gui.ResetOnSpawn = false
gui.Parent = (gethui and gethui()) or CoreGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(260, 340)
panel.Position = UDim2.new(0, 20, 0.5, -170)
panel.BackgroundColor3 = Config.Colors.Base
panel.Parent = gui
do
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = panel
    local s = Instance.new("UIStroke") s.Thickness = 1 s.Color = Config.Colors.Stroke s.Parent = panel
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 10) p.PaddingBottom = UDim.new(0, 10)
    p.PaddingLeft = UDim.new(0, 10) p.PaddingRight = UDim.new(0, 10)
    p.Parent = panel
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 22)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextColor3 = Config.Colors.Text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "Inventory Stats"
title.Parent = panel

local total = Instance.new("TextLabel")
total.Size = UDim2.new(1, 0, 0, 16)
total.Position = UDim2.new(0, 0, 0, 24)
total.BackgroundTransparency = 1
total.Font = Enum.Font.ProggyClean
total.TextSize = 13
total.TextColor3 = Config.Colors.Muted
total.TextXAlignment = Enum.TextXAlignment.Left
total.Text = "Items: 0"
total.Parent = panel

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, 0, 1, -100)
list.Position = UDim2.new(0, 0, 0, 46)
list.BackgroundColor3 = Config.Colors.Surface
list.BorderSizePixel = 0
list.ScrollBarThickness = 3
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = panel
do
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = list
    local l = Instance.new("UIListLayout") l.Padding = UDim.new(0, 6) l.SortOrder = Enum.SortOrder.LayoutOrder l.Parent = list
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 10) p.PaddingBottom = UDim.new(0, 10)
    p.PaddingLeft = UDim.new(0, 10) p.PaddingRight = UDim.new(0, 10)
    p.Parent = list
end

local function makeButton(text, pos, size, color)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = Config.Colors.Surface
    b.TextColor3 = color or Config.Colors.Text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 14
    b.Text = text
    b.AutoButtonColor = false
    b.Parent = panel
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = b
    local s = Instance.new("UIStroke") s.Thickness = 1 s.Color = Config.Colors.Stroke s.Parent = b
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(36, 36, 41) }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = Config.Colors.Surface }):Play()
    end)
    b.MouseButton1Down:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.08), { Size = size - UDim2.fromOffset(4, 2) }):Play()
    end)
    b.MouseButton1Up:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.08), { Size = size }):Play()
    end)
    return b
end

local refreshBtn = makeButton("REFRESH", UDim2.new(0, 0, 1, -44), UDim2.new(0.5, -4, 0, 34))
local unloadBtn = makeButton("UNLOAD", UDim2.new(0.5, 4, 1, -44), UDim2.new(0.5, -4, 0, 34), Config.Colors.Danger)

local function renderList()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end

    local names = {}
    for name in pairs(Stats) do table.insert(names, name) end
    table.sort(names)

    local count = 0
    for i, name in ipairs(names) do
        count += Stats[name]
        local row = Instance.new("TextLabel")
        row.Size = UDim2.new(1, 0, 0, 18)
        row.LayoutOrder = i
        row.BackgroundTransparency = 1
        row.Font = Enum.Font.ProggyClean
        row.TextSize = 13
        row.TextColor3 = Config.Colors.Text
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.Text = string.format("%s  x%d", name, Stats[name])
        row.Parent = list
    end
    total.Text = string.format("Items: %d (%d kinds)", count, #names)
end

local function doRefresh()
    refreshStats()
    renderList()
end

refreshBtn.MouseButton1Click:Connect(doRefresh)

-- auto refresh loop
task.spawn(function()
    while Running do
        doRefresh()
        task.wait(Config.RefreshInterval)
    end
end)

-- unload: stop loop, disconnect, destroy UI
local function unload()
    Running = false
    for _, c in ipairs(Connections) do c:Disconnect() end
    if gui then gui:Destroy() end
end
table.insert(Connections, unloadBtn.MouseButton1Click:Connect(unload))

getgenv().NullInvUnload = unload
-- @akiranull
