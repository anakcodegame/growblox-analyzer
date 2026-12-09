
--========================================
-- GROWBLOX CHAT INSPECTOR V4
-- SCAN + COPY + MINIMIZE + CLOSE
--========================================

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Cleanup GUI lama
pcall(function()
    local old = player.PlayerGui:FindFirstChild("GrowBloxInspectorV4")
    if old then old:Destroy() end
end)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxInspectorV4"
gui.ResetOnSpawn = false

local ok = pcall(function()
    gui.Parent = gethui()
end)

if not ok or not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

-- FRAME
local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.fromOffset(350, 320)
frame.Position = UDim2.new(0.5, -175, 0.5, -160)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 39)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

local function button(text, x, y, w, h)
    local b = Instance.new("TextButton")
    b.Parent = frame
    b.Position = UDim2.fromOffset(x, y)
    b.Size = UDim2.fromOffset(w, h)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.new(1, 1, 1)
    b.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
    b.BorderSizePixel = 0
    return b
end

-- TITLE
local title = Instance.new("TextLabel")
title.Parent = frame
title.Position = UDim2.fromOffset(10, 5)
title.Size = UDim2.fromOffset(220, 30)
title.Text = "GROWBLOX CHAT INSPECTOR"
title.TextColor3 = Color3.new(1, 1, 1)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 12

-- HEADER BUTTONS
local minimize = button("—", 265, 5, 30, 28)
local close = button("X", 305, 5, 30, 28)
close.BackgroundColor3 = Color3.fromRGB(155, 50, 50)

-- ACTION BUTTONS
local scan = button("SCAN CHAT", 10, 43, 210, 34)
local copy = button("COPY", 230, 43, 105, 34)
copy.BackgroundColor3 = Color3.fromRGB(35, 125, 90)

-- OUTPUT
local output = Instance.new("TextBox")
output.Parent = frame
output.Position = UDim2.fromOffset(10, 87)
output.Size = UDim2.fromOffset(330, 220)
output.BackgroundColor3 = Color3.fromRGB(12, 15, 23)
output.TextColor3 = Color3.fromRGB(180, 240, 190)
output.Font = Enum.Font.Code
output.TextSize = 11
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = true
output.MultiLine = true
output.ClearTextOnFocus = false
output.TextEditable = false
output.Text = "Tekan SCAN CHAT."

local results = ""

-- CHAT SCAN
local function runScan()
    scan.Text = "SCANNING..."

    local lines = {}
    local chat = player:FindFirstChild("PlayerGui")
        and player.PlayerGui:FindFirstChild("ChatGui")

    if not chat then
        results = "ChatGui tidak ditemukan."
    else
        local console = chat:FindFirstChild("HUD")
        console = console and console:FindFirstChild("ConsoleClip")

        if not console then
            results = "ConsoleClip tidak ditemukan."
        else
            table.insert(lines, "GROWBLOX CHAT INSPECTION")
            table.insert(lines, "========================")

            local input = console:FindFirstChild("Bar", true)
            input = input and input:FindFirstChild("Field", true)
            input = input and input:FindFirstChild("Input", true)

            if input and input:IsA("TextBox") then
                table.insert(lines, "CHAT INPUT FOUND")
                table.insert(lines, "PATH: " .. input:GetFullName())
                table.insert(lines, "VISIBLE: " .. tostring(input.Visible))
                table.insert(lines, "SIZE: " .. tostring(input.AbsoluteSize))
                table.insert(lines, "POSITION: " .. tostring(input.AbsolutePosition))
                table.insert(lines, "------------------------")
            else
                table.insert(lines, "Chat input not found.")
            end

            for _, obj in ipairs(console:GetDescendants()) do
                if obj:IsA("GuiButton") then
                    table.insert(lines,
                        "BUTTON: " .. obj:GetFullName()
                        .. "\nTEXT: " ..
                        (obj:IsA("TextButton") and obj.Text or "")
                        .. "\nVISIBLE: " .. tostring(obj.Visible)
                    )
                end

                if obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
                    table.insert(lines,
                        "SCRIPT: " .. obj.ClassName
                        .. " | " .. obj:GetFullName()
                    )
                end
            end

            if #lines == 3 then
                table.insert(lines, "No additional components found.")
            end

            results = table.concat(lines, "\n")
        end
    end

    output.Text = results
    scan.Text = "SCAN CHAT"
end

scan.MouseButton1Click:Connect(runScan)

-- COPY
copy.MouseButton1Click:Connect(function()
    local clipboard = setclipboard or toclipboard

    if not clipboard then
        copy.Text = "UNAVAILABLE"
        return
    end

    local success = pcall(function()
        clipboard(results ~= "" and results or output.Text)
    end)

    copy.Text = success and "COPIED!" or "FAILED!"

    task.delay(1.5, function()
        if copy.Parent then
            copy.Text = "COPY"
        end
    end)
end)

-- MINIMIZE
local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    scan.Visible = not minimized
    copy.Visible = not minimized
    output.Visible = not minimized

    frame.Size = minimized
        and UDim2.fromOffset(350, 40)
        or UDim2.fromOffset(350, 320)
end)

-- CLOSE
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

print("[GrowBlox Inspector V4] Loaded")
