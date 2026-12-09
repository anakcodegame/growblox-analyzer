
-- GROWBLOX FULL INSPECTOR V10
-- FULL PLAYERGUI SCANNER
-- GUI ONLY - READ ONLY

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("GrowBloxFullInspectorV10")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxFullInspectorV10"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(390, 480)
frame.Position = UDim2.new(0.5, -195, 0.5, -240)
frame.BackgroundColor3 = Color3.fromRGB(25, 27, 36)
frame.BorderSizePixel = 0
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 0, 35)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "GROWBLOX FULL INSPECTOR V10"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.Parent = frame

local function makeButton(name, text, x, y, w, parent)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.fromOffset(w, 30)
    b.Position = UDim2.fromOffset(x, y)
    b.Text = text
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
    b.Parent = parent
    return b
end

local minimize = makeButton("Minimize", "-", 320, 3, 27, frame)
local close = makeButton("Close", "X", 353, 3, 27, frame)

local scanFull = makeButton("FullScan", "FULL SCAN", 10, 40, 115, frame)
local scanChat = makeButton("ChatScan", "CHAT SCAN", 135, 40, 115, frame)
local scanInput = makeButton("InputScan", "TEXTBOX SCAN", 260, 40, 120, frame)

local scanScripts = makeButton("ScriptScan", "SCRIPT SCAN", 10, 76, 115, frame)
local scanButtons = makeButton("ButtonScan", "BUTTON SCAN", 135, 76, 115, frame)
local scanRemotes = makeButton("RemoteScan", "REMOTE SCAN", 260, 76, 120, frame)

local copy = makeButton("Copy", "COPY ALL RESULTS", 10, 112, 370, frame)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 22)
status.Position = UDim2.fromOffset(10, 145)
status.BackgroundTransparency = 1
status.Text = "Status: Ready"
status.TextColor3 = Color3.fromRGB(120, 220, 150)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local output = Instance.new("ScrollingFrame")
output.Size = UDim2.new(1, -20, 1, -180)
output.Position = UDim2.fromOffset(10, 170)
output.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
output.BorderSizePixel = 0
output.ScrollBarThickness = 7
output.CanvasSize = UDim2.new()
output.Parent = frame

local result = Instance.new("TextLabel")
result.Size = UDim2.new(1, -15, 0, 100)
result.Position = UDim2.fromOffset(7, 5)
result.BackgroundTransparency = 1
result.TextColor3 = Color3.fromRGB(220, 230, 240)
result.TextSize = 11
result.TextXAlignment = Enum.TextXAlignment.Left
result.TextYAlignment = Enum.TextYAlignment.Top
result.TextWrapped = true
result.Font = Enum.Font.Code
result.Parent = output

local results = {}

local function add(text)
    table.insert(results, tostring(text))
end

local function path(obj)
    local ok, value = pcall(function()
        return obj:GetFullName()
    end)
    return ok and value or obj.Name
end

local function scan(mode)
    results = {}

    add("GROWBLOX FULL INSPECTION V10")
    add("============================")
    add("MODE: " .. mode)
    add("PLAYER: " .. player.Name)
    add("")

    local count = 0

    local function record(obj)
        local class = obj.ClassName
        local name = obj.Name
        local fullPath = path(obj)
        local lower = (name .. " " .. fullPath):lower()

        local include = false
        local detail = ""

        if mode == "FULL" then
            include = true

        elseif mode == "CHAT" then
            include = lower:find("chat")
                or lower:find("message")
                or lower:find("console")
                or lower:find("bubble")
                or lower:find("input")

        elseif mode == "TEXTBOX" then
            include = obj:IsA("TextBox")

        elseif mode == "BUTTON" then
            include = obj:IsA("GuiButton")
            if include then
                pcall(function()
                    detail = " TEXT=" .. tostring(obj.Text)
                end)
            end

        elseif mode == "SCRIPT" then
            include = obj:IsA("LocalScript")
                or obj:IsA("ModuleScript")

        elseif mode == "REMOTE" then
            include = obj:IsA("RemoteEvent")
                or obj:IsA("RemoteFunction")
                or obj:IsA("UnreliableRemoteEvent")
        end

        if include then
            count += 1
            add("[" .. count .. "] " .. class)
            add("NAME: " .. name)
            add("PATH: " .. fullPath)

            if obj:IsA("GuiObject") then
                add("VISIBLE: " .. tostring(obj.Visible))
            end

            if detail ~= "" then
                add(detail)
            end

            if obj:IsA("TextBox") then
                add("TEXT: " .. tostring(obj.Text))
                add("PLACEHOLDER: " .. tostring(obj.PlaceholderText))
            end

            add("----------------------------")
        end
    end

    local roots = {}

    if mode == "FULL" or mode == "CHAT"
        or mode == "TEXTBOX" or mode == "BUTTON"
        or mode == "SCRIPT" then

        table.insert(roots, playerGui)
    end

    if mode == "REMOTE" then
        table.insert(roots, game:GetService("ReplicatedStorage"))
    end

    for _, root in ipairs(roots) do
        record(root)

        for _, obj in ipairs(root:GetDescendants()) do
            record(obj)
        end
    end

    add("")
    add("SCAN FINISHED")
    add("TOTAL OBJECTS: " .. count)
    add("============================")

    result.Text = table.concat(results, "\n")
    result.Size = UDim2.new(
        1, -15,
        0, math.max(100, #results * 14)
    )
    output.CanvasSize = UDim2.new(
        0, 0, 0, result.Size.Y.Offset + 15
    )

    status.Text = "Status: Selesai - " .. count .. " objek"
end

scanFull.MouseButton1Click:Connect(function()
    status.Text = "Scanning..."
    scan("FULL")
end)

scanChat.MouseButton1Click:Connect(function()
    status.Text = "Scanning chat..."
    scan("CHAT")
end)

scanInput.MouseButton1Click:Connect(function()
    status.Text = "Scanning TextBox..."
    scan("TEXTBOX")
end)

scanScripts.MouseButton1Click:Connect(function()
    status.Text = "Scanning scripts..."
    scan("SCRIPT")
end)

scanButtons.MouseButton1Click:Connect(function()
    status.Text = "Scanning buttons..."
    scan("BUTTON")
end)

scanRemotes.MouseButton1Click:Connect(function()
    status.Text = "Scanning visible remotes..."
    scan("REMOTE")
end)

copy.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(result.Text)
        status.Text = "Hasil berhasil disalin!"
    else
        status.Text = "Clipboard tidak tersedia"
    end
end)

local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    for _, child in ipairs(frame:GetChildren()) do
        if child ~= title and child ~= minimize
            and child ~= close then
            child.Visible = not minimized
        end
    end

    frame.Size = minimized
        and UDim2.fromOffset(390, 38)
        or UDim2.fromOffset(390, 480)
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

scan("CHAT")
