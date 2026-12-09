
-- GROWBLOX CHAT INSPECTOR V9
-- GUI SCANNER - INPUT STRUCTURE

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("GrowBloxInspectorV9")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxInspectorV9"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(360, 430)
frame.Position = UDim2.new(0.5, -180, 0.5, -215)
frame.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 0, 35)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "GROWBLOX INSPECTOR V9"
title.TextColor3 = Color3.new(1,1,1)
title.Parent = frame

local function makeButton(name, text, x, width)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.fromOffset(width, 28)
    b.Position = UDim2.fromOffset(x, 4)
    b.Text = text
    b.Parent = frame
    return b
end

local minimize = makeButton("Minimize", "-", 285, 28)
local close = makeButton("Close", "X", 320, 28)

local scan = Instance.new("TextButton")
scan.Size = UDim2.new(1, -20, 0, 32)
scan.Position = UDim2.fromOffset(10, 40)
scan.Text = "SCAN INPUT STRUCTURE"
scan.Parent = frame

local copy = Instance.new("TextButton")
copy.Size = UDim2.new(1, -20, 0, 30)
copy.Position = UDim2.fromOffset(10, 76)
copy.Text = "COPY RESULTS"
copy.Parent = frame

local output = Instance.new("ScrollingFrame")
output.Size = UDim2.new(1, -20, 1, -120)
output.Position = UDim2.fromOffset(10, 112)
output.BackgroundColor3 = Color3.fromRGB(18,20,27)
output.ScrollBarThickness = 6
output.Parent = frame

local result = Instance.new("TextLabel")
result.Size = UDim2.new(1, -12, 0, 100)
result.Position = UDim2.fromOffset(6, 5)
result.BackgroundTransparency = 1
result.TextColor3 = Color3.fromRGB(220,230,240)
result.TextSize = 12
result.TextXAlignment = Enum.TextXAlignment.Left
result.TextYAlignment = Enum.TextYAlignment.Top
result.TextWrapped = true
result.Font = Enum.Font.Code
result.Parent = output

local function scanObject(obj, lines, depth)
    if not obj then
        table.insert(lines, "OBJECT NOT FOUND")
        return
    end

    table.insert(lines, "")
    table.insert(lines, "OBJECT: " .. obj.Name)
    table.insert(lines, "CLASS: " .. obj.ClassName)
    table.insert(lines, "PATH: " .. obj:GetFullName())

    local function inspect(v, indent)
        local prefix = string.rep("  ", indent)
        local line = prefix .. v.Name .. " [" .. v.ClassName .. "]"

        if v:IsA("TextBox") or v:IsA("TextButton") then
            line = line .. " TEXT=" .. tostring(v.Text)
        end

        if v:IsA("GuiObject") then
            line = line .. " VISIBLE=" .. tostring(v.Visible)
        end

        table.insert(lines, line)

        if v:IsA("LocalScript") or v:IsA("ModuleScript") then
            table.insert(lines, prefix .. "SCRIPT PATH: " .. v:GetFullName())
        end
    end

    for _, child in ipairs(obj:GetChildren()) do
        inspect(child, 1)

        for _, descendant in ipairs(child:GetDescendants()) do
            inspect(descendant, 2)
        end
    end
end

local function doScan()
    local lines = {
        "GROWBLOX CHAT INSPECTION V9",
        "=========================="
    }

    local chat = playerGui:FindFirstChild("ChatGui")
    local hud = chat and chat:FindFirstChild("HUD")
    local console = hud and hud:FindFirstChild("ConsoleClip")
    local bar = console and console:FindFirstChild("Bar")
    local field = bar and bar:FindFirstChild("Field")
    local input = field and field:FindFirstChild("Input")

    if not input then
        table.insert(lines, "CHAT INPUT NOT FOUND")
    else
        table.insert(lines, "CHAT INPUT FOUND:")
        table.insert(lines, input:GetFullName())
        table.insert(lines, "")
        table.insert(lines, "=== INPUT PARENT ===")
        scanObject(input.Parent, lines)
        table.insert(lines, "")
        table.insert(lines, "=== FIELD STRUCTURE ===")
        scanObject(field, lines)
        table.insert(lines, "")
        table.insert(lines, "=== BAR STRUCTURE ===")
        scanObject(bar, lines)
    end

    table.insert(lines, "")
    table.insert(lines, "=== CHATGUI SCRIPTS ===")

    if chat then
        for _, v in ipairs(chat:GetDescendants()) do
            if v:IsA("LocalScript") or v:IsA("ModuleScript") then
                table.insert(lines,
                    v.ClassName .. ": " .. v:GetFullName())
            end
        end
    end

    result.Text = table.concat(lines, "\n")
    result.Size = UDim2.new(
        1, -12, 0, math.max(100, #lines * 16)
    )
    output.CanvasSize = UDim2.new(
        0, 0, 0, result.Size.Y.Offset + 10
    )
end

scan.MouseButton1Click:Connect(doScan)

copy.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(result.Text)
        copy.Text = "COPIED!"
        task.wait(1)
        copy.Text = "COPY RESULTS"
    else
        copy.Text = "Clipboard unavailable"
    end
end)

local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    scan.Visible = not minimized
    copy.Visible = not minimized
    output.Visible = not minimized

    frame.Size = minimized
        and UDim2.fromOffset(360, 38)
        or UDim2.fromOffset(360, 430)
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

doScan()
