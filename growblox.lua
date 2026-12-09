
-- GrowScan Monitor | UI inspection only
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local old
pcall(function()
    old = (gethui and gethui()) or game:GetService("CoreGui")
end)
old = old or player:WaitForChild("PlayerGui")

pcall(function()
    local existing = old:FindFirstChild("GrowScanMonitor")
    if existing then existing:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "GrowScanMonitor"
gui.ResetOnSpawn = false
gui.Parent = old

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(340, 370)
main.Position = UDim2.new(0.5, -170, 0.5, -185)
main.BackgroundColor3 = Color3.fromRGB(25, 27, 33)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 9)

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local header = make("TextButton", main, {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = Color3.fromRGB(42, 47, 58),
    Text = "GROWSCAN MONITOR",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    AutoButtonColor = false
})
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)

local output = make("TextBox", main, {
    Position = UDim2.fromOffset(8, 42),
    Size = UDim2.new(1, -16, 1, -94),
    BackgroundColor3 = Color3.fromRGB(15, 17, 22),
    TextColor3 = Color3.fromRGB(220, 225, 235),
    Text = "Tekan FULL SCAN untuk memeriksa panel.",
    Font = Enum.Font.Code,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    ClearTextOnFocus = false,
    MultiLine = true
})
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 6)

local function button(text, x, width, color)
    return make("TextButton", main, {
        Position = UDim2.new(0, x, 1, -43),
        Size = UDim2.fromOffset(width, 34),
        BackgroundColor3 = color,
        Text = text,
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 11
    })
end

local scanBtn = button("FULL SCAN", 8, 105, Color3.fromRGB(35, 115, 85))
local copyBtn = button("COPY", 119, 65, Color3.fromRGB(55, 90, 145))
local minBtn = button("MIN", 190, 55, Color3.fromRGB(90, 90, 105))
local closeBtn = button("CLOSE", 251, 81, Color3.fromRGB(145, 55, 55))

local minimized = make("TextButton", gui, {
    Size = UDim2.fromOffset(165, 32),
    Position = UDim2.new(0.5, -82, 0, 60),
    BackgroundColor3 = Color3.fromRGB(42, 47, 58),
    Text = "GROWSCAN  |  TAP TO OPEN",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    Visible = false
})
Instance.new("UICorner", minimized).CornerRadius = UDim.new(0, 8)

-- Drag support for both main window and minimized bar
local function makeDraggable(target, handle)
    local dragging, startPos, startInput, origin
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            origin = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            target.Position = UDim2.new(
                origin.X.Scale, origin.X.Offset + delta.X,
                origin.Y.Scale, origin.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(main, header)
makeDraggable(minimized, minimized)

local function scanPanel(root, label, lines)
    table.insert(lines, "\n===== " .. label .. " =====")
    if not root then
        table.insert(lines, "Panel tidak ditemukan.")
        return
    end

    local descendants = root:GetDescendants()
    table.insert(lines, "Jumlah descendant: " .. #descendants)

    for _, obj in ipairs(descendants) do
        local info = obj:GetFullName() .. " [" .. obj.ClassName .. "]"
        if obj:IsA("TextLabel") or obj:IsA("TextButton")
        or obj:IsA("TextBox") then
            info = info .. " Text=\"" .. obj.Text:sub(1, 100) .. "\""
        elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            info = info .. " Image=\"" .. tostring(obj.Image) .. "\""
        end
        table.insert(lines, info)
    end
end

local function fullScan()
    output.Text = "Memindai panel..."
    task.wait()

    local lines = {}
    local pg = player:FindFirstChild("PlayerGui")
    local menu = pg and pg:FindFirstChild("MenuGui")
    local growScan = menu and menu:FindFirstChild("GrowScan")
    local area = growScan and growScan:FindFirstChild("Area")
    local panel = area and area:FindFirstChild("Panel")

    scanPanel(panel and panel:FindFirstChild("WorldBlocks"),
        "WORLDBLOCKS", lines)
    scanPanel(panel and panel:FindFirstChild("FloatingItems"),
        "FLOATINGITEMS", lines)

    table.insert(lines, 1, "GROWSCAN MONITOR REPORT")
    table.insert(lines, 2, "Waktu: " .. os.date("%H:%M:%S"))
    output.Text = table.concat(lines, "\n")
end

scanBtn.MouseButton1Click:Connect(fullScan)

copyBtn.MouseButton1Click:Connect(function()
    local copied = false
    if setclipboard then
        copied = pcall(setclipboard, output.Text)
    end
    copyBtn.Text = copied and "COPIED!" or "NO CLIP"
    task.delay(1.5, function()
        if copyBtn.Parent then copyBtn.Text = "COPY" end
    end)
end)

minBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    minimized.Visible = true
end)

minimized.MouseButton1Click:Connect(function()
    minimized.Visible = false
    main.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

fullScan()
