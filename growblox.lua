
-- GROWBLOX CHAT SCANNER GUI
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxScanner"
gui.ResetOnSpawn = false

local success = pcall(function()
    gui.Parent = gethui()
end)

if not success or not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.fromOffset(340, 300)
frame.Position = UDim2.new(0.5, -170, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 39)
frame.Active = true
frame.Draggable = true

local function button(parent, text, pos, size)
    local b = Instance.new("TextButton")
    b.Parent = parent
    b.Text = text
    b.Position = pos
    b.Size = size
    b.BackgroundColor3 = Color3.fromRGB(55, 60, 80)
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 13
    return b
end

local title = Instance.new("TextLabel")
title.Parent = frame
title.Size = UDim2.new(1, -90, 0, 35)
title.Position = UDim2.fromOffset(10, 5)
title.Text = "GROWBLOX CHAT SCANNER"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.TextSize = 14

local mini = button(frame, "—",
    UDim2.new(1,-75,0,5), UDim2.fromOffset(30,28))

local close = button(frame, "X",
    UDim2.new(1,-38,0,5), UDim2.fromOffset(30,28))

local scan = button(frame, "SCAN CHAT UI",
    UDim2.fromOffset(10,45), UDim2.new(1,-20,0,35))

local output = Instance.new("TextLabel")
output.Parent = frame
output.Position = UDim2.fromOffset(10,90)
output.Size = UDim2.new(1,-20,1,-100)
output.BackgroundColor3 = Color3.fromRGB(15,17,25)
output.TextColor3 = Color3.fromRGB(180,240,190)
output.TextSize = 11
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = true
output.Text = "Tekan SCAN CHAT UI untuk mulai."
output.Font = Enum.Font.Code

local minimized = false

mini.MouseButton1Click:Connect(function()
    minimized = not minimized
    scan.Visible = not minimized
    output.Visible = not minimized
    frame.Size = minimized
        and UDim2.fromOffset(340,40)
        or UDim2.fromOffset(340,300)
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

scan.MouseButton1Click:Connect(function()
    local lines = {}
    local roots = {
        player:FindFirstChildOfClass("PlayerGui"),
        game:GetService("CoreGui")
    }

    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("TextBox") then
                    local line = obj:GetFullName()
                        .. " | Placeholder: "
                        .. obj.PlaceholderText
                        .. " | Visible: "
                        .. tostring(obj.Visible)

                    table.insert(lines, line)
                    print(line)
                end
            end
        end
    end

    output.Text = #lines == 0
        and "Tidak ditemukan TextBox."
        or table.concat(lines, "\n\n")
end)
