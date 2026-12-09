
-- GROWBLOX CHAT SCANNER V3
-- Lightweight PlayerGui scanner

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Cleanup old GUI
pcall(function()
    local old = player.PlayerGui:FindFirstChild("GrowBloxScannerV3")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxScannerV3"
gui.ResetOnSpawn = false

local ok = pcall(function()
    gui.Parent = gethui()
end)

if not ok or not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.fromOffset(340, 300)
frame.Position = UDim2.new(0.5, -170, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(25,28,39)
frame.Active = true
frame.Draggable = true

local function makeButton(text, x, y, w)
    local b = Instance.new("TextButton")
    b.Parent = frame
    b.Position = UDim2.fromOffset(x,y)
    b.Size = UDim2.fromOffset(w,32)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(55,65,85)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    return b
end

local title = Instance.new("TextLabel")
title.Parent = frame
title.Position = UDim2.fromOffset(10,5)
title.Size = UDim2.fromOffset(200,30)
title.Text = "GROWBLOX CHAT SCANNER V3"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.TextSize = 12

local minimize = makeButton("—",255,5,30)
local close = makeButton("X",295,5,30)
local scan = makeButton("SCAN",10,43,155)
local copy = makeButton("COPY",175,43,155)

local output = Instance.new("TextBox")
output.Parent = frame
output.Position = UDim2.fromOffset(10,85)
output.Size = UDim2.fromOffset(320,205)
output.BackgroundColor3 = Color3.fromRGB(12,15,23)
output.TextColor3 = Color3.fromRGB(170,240,190)
output.Font = Enum.Font.Code
output.TextSize = 11
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = true
output.MultiLine = true
output.ClearTextOnFocus = false
output.TextEditable = false
output.Text = "Tekan SCAN untuk mulai."

local results = ""
local scanning = false

local function scanUI()
    if scanning then return end
    scanning = true
    scan.Text = "SCANNING..."

    task.spawn(function()
        local lines = {}
        local count = 0
        local root = player:FindFirstChildOfClass("PlayerGui")

        if not root then
            results = "PlayerGui tidak ditemukan."
            output.Text = results
            scanning = false
            scan.Text = "SCAN"
            return
        end

        local success, descendants = pcall(function()
            return root:GetDescendants()
        end)

        if not success then
            results = "Gagal membaca PlayerGui."
        else
            for i, obj in ipairs(descendants) do
                if obj:IsA("TextBox") then
                    count += 1

                    if #lines < 60 then
                        table.insert(lines,
                            "[" .. count .. "] " ..
                            obj:GetFullName() ..
                            "\nPlaceholder: " .. obj.PlaceholderText ..
                            "\nVisible: " .. tostring(obj.Visible) ..
                            "\nSize: " .. tostring(obj.AbsoluteSize)
                        )
                    end
                end

                if i % 300 == 0 then
                    output.Text = "Scanning... " ..
                        i .. "/" .. #descendants ..
                        "\nTextBox ditemukan: " .. count
                    task.wait()
                end
            end

            results =
                "SCAN SELESAI\n" ..
                "Objek diperiksa: " .. #descendants ..
                "\nTextBox ditemukan: " .. count ..
                "\n\n" .. table.concat(lines,"\n\n")

            if count == 0 then
                results ..= "\n\nTidak ada TextBox di PlayerGui."
            end
        end

        output.Text = results
        scan.Text = "SCAN"
        scanning = false
    end)
end

scan.MouseButton1Click:Connect(scanUI)

copy.MouseButton1Click:Connect(function()
    local fn = setclipboard or toclipboard

    if not fn then
        output.Text = results .. "\n\nClipboard tidak didukung."
        return
    end

    local success = pcall(function()
        fn(results ~= "" and results or output.Text)
    end)

    copy.Text = success and "COPIED!" or "FAILED!"
    task.delay(1.5,function()
        if copy.Parent then copy.Text = "COPY" end
    end)
end)

local minimized = false

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    scan.Visible = not minimized
    copy.Visible = not minimized
    output.Visible = not minimized

    frame.Size = minimized
        and UDim2.fromOffset(340,40)
        or UDim2.fromOffset(340,300)
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

print("GrowBlox Scanner V3 Loaded")
