
-- GROWBLOX CHAT INSPECTOR V8
-- GUI SCANNER

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("GrowBloxInspectorV8")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxInspectorV8"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(350, 390)
frame.Position = UDim2.new(0.5, -175, 0.5, -195)
frame.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
frame.BorderSizePixel = 0
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 0, 35)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "GROWBLOX INSPECTOR V8"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 15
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

local minimize = makeButton("Minimize", "-", 275, 28)
local close = makeButton("Close", "X", 310, 28)

local scan = Instance.new("TextButton")
scan.Size = UDim2.new(1, -20, 0, 32)
scan.Position = UDim2.fromOffset(10, 40)
scan.Text = "SCAN CHAT"
scan.BackgroundColor3 = Color3.fromRGB(40, 120, 85)
scan.TextColor3 = Color3.new(1,1,1)
scan.Parent = frame

local copy = Instance.new("TextButton")
copy.Size = UDim2.new(1, -20, 0, 30)
copy.Position = UDim2.fromOffset(10, 76)
copy.Text = "COPY RESULTS"
copy.Parent = frame

local output = Instance.new("ScrollingFrame")
output.Size = UDim2.new(1, -20, 1, -120)
output.Position = UDim2.fromOffset(10, 112)
output.BackgroundColor3 = Color3.fromRGB(18, 20, 27)
output.BorderSizePixel = 0
output.ScrollBarThickness = 6
output.CanvasSize = UDim2.new()
output.Parent = frame

local result = Instance.new("TextLabel")
result.Size = UDim2.new(1, -12, 0, 100)
result.Position = UDim2.fromOffset(6, 5)
result.BackgroundTransparency = 1
result.TextColor3 = Color3.fromRGB(220, 230, 240)
result.TextSize = 12
result.TextXAlignment = Enum.TextXAlignment.Left
result.TextYAlignment = Enum.TextYAlignment.Top
result.TextWrapped = true
result.Font = Enum.Font.Code
result.Parent = output

local function addLine(lines, text)
    table.insert(lines, text)
end

local function doScan()
    local lines = {}
    local chat = playerGui:FindFirstChild("ChatGui")

    addLine(lines, "GROWBLOX CHAT INSPECTION V8")
    addLine(lines, "==========================")

    if not chat then
        addLine(lines, "ChatGui tidak ditemukan!")
    else
        local hud = chat:FindFirstChild("HUD")

        if not hud then
            addLine(lines, "HUD tidak ditemukan!")
        else
            local console = hud:FindFirstChild("ConsoleClip")
            local count = 0

            addLine(lines, "SCAN HUD DI LUAR CONSOLECLIP")
            addLine(lines, "--------------------------")

            for _, obj in ipairs(hud:GetDescendants()) do
                local insideConsole = console
                    and obj:IsDescendantOf(console)

                if not insideConsole then
                    if obj:IsA("TextBox")
                    or obj:IsA("TextButton")
                    or obj:IsA("ImageButton")
                    or obj:IsA("LocalScript")
                    or obj:IsA("ModuleScript") then

                        count += 1
                        local txt = ""

                        if obj:IsA("TextBox")
                        or obj:IsA("TextButton") then
                            txt = obj.Text
                        end

                        addLine(lines, "")
                        addLine(lines, "[" .. count .. "] " .. obj.ClassName)
                        addLine(lines, "PATH: " .. obj:GetFullName())
                        addLine(lines, "TEXT: " .. tostring(txt))

                        if obj:IsA("GuiObject") then
                            addLine(lines, "VISIBLE: " .. tostring(obj.Visible))
                        end
                    end
                end
            end

            addLine(lines, "")
            addLine(lines, "TOTAL: " .. count .. " objek")
            addLine(lines, "--------------------------")

            addLine(lines, "STRUKTUR HUD LANGSUNG:")
            for _, child in ipairs(hud:GetChildren()) do
                addLine(lines, child.Name .. " [" .. child.ClassName .. "]")
            end
        end
    end

    result.Text = table.concat(lines, "\n")
    result.Size = UDim2.new(1, -12, 0, math.max(100, #lines * 17))
    output.CanvasSize = UDim2.new(0, 0, 0, result.Size.Y.Offset + 10)
end

scan.MouseButton1Click:Connect(doScan)

copy.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(result.Text)
        copy.Text = "COPIED!"
        task.wait(1)
        copy.Text = "COPY RESULTS"
    else
        copy.Text = "Clipboard tidak tersedia"
    end
end)

local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    scan.Visible = not minimized
    copy.Visible = not minimized
    output.Visible = not minimized
    frame.Size = minimized
        and UDim2.fromOffset(350, 38)
        or UDim2.fromOffset(350, 390)
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

doScan()
