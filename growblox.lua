-- GROWBLOX CHATGUI INSPECTOR
-- Compact GUI | One FULL SCAN button

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("ChatGuiInspector")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "ChatGuiInspector"
gui.ResetOnSpawn = false
gui.Parent = pg

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(310, 245)
main.Position = UDim2.new(0.5, -155, 0.5, -122)
main.BackgroundColor3 = Color3.fromRGB(27, 29, 37)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

local function makeButton(parent, text, size, pos)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.TextSize = 13
    b.Parent = parent
    return b
end

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 28)
bar.BackgroundColor3 = Color3.fromRGB(40, 44, 57)
bar.Active = true
bar.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -82, 1, 0)
title.BackgroundTransparency = 1
title.Text = "CHATGUI INSPECTOR"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 12
title.Parent = bar

local minimize = makeButton(bar, "_", UDim2.fromOffset(26, 25), UDim2.new(1, -54, 0, 1))
local close = makeButton(bar, "X", UDim2.fromOffset(26, 25), UDim2.new(1, -27, 0, 1))

local scan = makeButton(main, "FULL SCAN", UDim2.new(1, -12, 0, 30), UDim2.fromOffset(6, 34))
local output = Instance.new("TextBox")
output.Position = UDim2.fromOffset(6, 70)
output.Size = UDim2.new(1, -12, 1, -108)
output.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
output.TextColor3 = Color3.fromRGB(205, 235, 210)
output.TextSize = 11
output.Font = Enum.Font.Code
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = false
output.MultiLine = true
output.ClearTextOnFocus = false
output.TextEditable = true
output.Text = "Tekan FULL SCAN."
output.Parent = main

local copy = makeButton(main, "COPY", UDim2.new(1, -12, 0, 28), UDim2.new(0, 6, 1, -32))

-- Drag helper: works with mouse and touch.
local function makeDraggable(handle, target)
    local dragging, startInput, startPos, activeInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = target.Position
            activeInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - startInput
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input == activeInput
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

makeDraggable(bar, main)

local mini = Instance.new("Frame")
mini.Size = UDim2.fromOffset(145, 28)
mini.Position = main.Position
mini.BackgroundColor3 = Color3.fromRGB(40, 44, 57)
mini.Active = true
mini.Visible = false
mini.Parent = gui

local miniTitle = makeButton(mini, "CHAT SCANNER  +", UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0))
makeDraggable(mini, mini)

miniTitle.MouseButton1Click:Connect(function()
    main.Position = mini.Position
    mini.Visible = false
    main.Visible = true
end)

minimize.MouseButton1Click:Connect(function()
    mini.Position = main.Position
    main.Visible = false
    mini.Visible = true
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

scan.MouseButton1Click:Connect(function()
    scan.Text = "SCANNING..."
    local lines = {"=== CHATGUI STRUCTURE SCAN ==="}

    local chatGui = pg:FindFirstChild("ChatGui")
    if not chatGui then
        table.insert(lines, "ChatGui tidak ditemukan.")
    else
        local function describe(obj)
            local path = obj:GetFullName()
            local class = obj.ClassName
            table.insert(lines, class .. " | " .. path)

            if obj:IsA("GuiObject") then
                table.insert(lines, "  Visible=" .. tostring(obj.Visible)
                    .. " Active=" .. tostring(obj.Active)
                    .. " Size=" .. tostring(obj.Size))
            end

            if obj:IsA("TextBox") then
                table.insert(lines, "  TextBox Text=" .. obj.Text)
                table.insert(lines, "  Placeholder=" .. obj.PlaceholderText)
                table.insert(lines, "  MultiLine=" .. tostring(obj.MultiLine))
            elseif obj:IsA("TextButton") then
                table.insert(lines, "  Button Text=" .. obj.Text)
            end

            if obj:IsA("UIListLayout") or obj:IsA("UIGridLayout") then
                table.insert(lines, "  Layout=" .. tostring(obj.FillDirection))
            end
        end

        describe(chatGui)
        for _, obj in ipairs(chatGui:GetDescendants()) do
            describe(obj)
        end
    end

    table.insert(lines, "")
    table.insert(lines, "=== END SCAN ===")
    output.Text = table.concat(lines, "\n")
    scan.Text = "FULL SCAN"
end)

copy.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(output.Text)
        copy.Text = "COPIED!"
        task.delay(1, function()
            if copy.Parent then copy.Text = "COPY" end
        end)
    else
        output:CaptureFocus()
        output.CursorPosition = #output.Text + 1
    end
end)
