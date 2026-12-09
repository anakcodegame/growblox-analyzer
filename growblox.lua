
--========================================
-- GROWBLOX CHAT SCANNER v2
-- SCAN + COPY + MINIMIZE + CLOSE
--========================================

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxScannerV2"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parentSuccess = pcall(function()
    gui.Parent = gethui()
end)

if not parentSuccess or not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

-- MAIN FRAME
local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.fromOffset(350, 320)
frame.Position = UDim2.new(0.5, -175, 0.5, -160)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 39)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

-- BUTTON FUNCTION
local function makeButton(text, pos, size)
    local b = Instance.new("TextButton")
    b.Parent = frame
    b.Position = pos
    b.Size = size
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.new(1, 1, 1)
    b.BackgroundColor3 = Color3.fromRGB(55, 60, 80)
    b.BorderSizePixel = 0

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b

    return b
end

-- TITLE
local title = Instance.new("TextLabel")
title.Parent = frame
title.Position = UDim2.fromOffset(10, 5)
title.Size = UDim2.fromOffset(210, 30)
title.Text = "GROWBLOX CHAT SCANNER"
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextColor3 = Color3.new(1, 1, 1)
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left

-- TOP BUTTONS
local minimize = makeButton(
    "—",
    UDim2.new(1, -75, 0, 5),
    UDim2.fromOffset(30, 28)
)

local close = makeButton(
    "X",
    UDim2.new(1, -38, 0, 5),
    UDim2.fromOffset(30, 28)
)

close.BackgroundColor3 = Color3.fromRGB(160, 55, 55)

-- SCAN BUTTON
local scan = makeButton(
    "SCAN CHAT UI",
    UDim2.fromOffset(10, 43),
    UDim2.fromOffset(215, 35)
)

-- COPY BUTTON
local copy = makeButton(
    "COPY",
    UDim2.fromOffset(235, 43),
    UDim2.fromOffset(105, 35)
)

copy.BackgroundColor3 = Color3.fromRGB(35, 125, 90)

-- OUTPUT
local output = Instance.new("TextBox")
output.Parent = frame
output.Position = UDim2.fromOffset(10, 88)
output.Size = UDim2.new(1, -20, 1, -100)
output.BackgroundColor3 = Color3.fromRGB(15, 17, 25)
output.TextColor3 = Color3.fromRGB(180, 240, 190)
output.TextSize = 11
output.Font = Enum.Font.Code
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = true
output.TextEditable = false
output.ClearTextOnFocus = false
output.MultiLine = true
output.Text = "Tekan SCAN CHAT UI untuk mulai."

local outputCorner = Instance.new("UICorner")
outputCorner.CornerRadius = UDim.new(0, 6)
outputCorner.Parent = output

-- SCAN FUNCTION
local function scanChat()
    local lines = {}
    local roots = {
        player:FindFirstChildOfClass("PlayerGui"),
        CoreGui
    }

    local seen = {}

    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("TextBox") and not seen[obj] then
                    seen[obj] = true

                    local line = table.concat({
                        "PATH: " .. obj:GetFullName(),
                        "NAME: " .. obj.Name,
                        "PLACEHOLDER: " .. obj.PlaceholderText,
                        "VISIBLE: " .. tostring(obj.Visible),
                        "SIZE: " .. tostring(obj.AbsoluteSize),
                        "POSITION: " .. tostring(obj.AbsolutePosition),
                        "TEXT: " .. obj.Text,
                        "--------------------------"
                    }, "\n")

                    table.insert(lines, line)
                    print(line)
                end
            end
        end
    end

    if #lines == 0 then
        output.Text = "Tidak ditemukan TextBox."
    else
        output.Text =
            "GROWBLOX CHAT SCAN RESULTS\n" ..
            "TOTAL: " .. #lines .. "\n\n" ..
            table.concat(lines, "\n\n")
    end
end

-- SCAN CLICK
scan.MouseButton1Click:Connect(function()
    output.Text = "Scanning..."
    task.wait()
    scanChat()
end)

-- COPY CLICK
copy.MouseButton1Click:Connect(function()
    local clipboard = setclipboard or toclipboard

    if not clipboard then
        output.Text = output.Text ..
            "\n\n[Clipboard tidak didukung executor]"
        return
    end

    local success = pcall(function()
        clipboard(output.Text)
    end)

    if success then
        copy.Text = "COPIED!"
        task.delay(1.5, function()
            if copy.Parent then
                copy.Text = "COPY"
            end
        end)
    else
        copy.Text = "FAILED"
    end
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

print("[GrowBlox Scanner v2] Loaded!")
