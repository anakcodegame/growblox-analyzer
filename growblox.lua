
-- GROWBLOX FULL CHAT SCANNER
-- Satu tombol: FULL SCAN
-- Hanya inspeksi objek yang bisa diakses, tidak mengirim pesan.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxFullScanner"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 420, 0, 390)
frame.Position = UDim2.new(0.5, -210, 0.5, -195)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 35)
title.Position = UDim2.fromOffset(6, 4)
title.BackgroundTransparency = 1
title.Text = "GROWBLOX FULL CHAT SCANNER"
title.TextColor3 = Color3.new(1, 1, 1)
title.Parent = frame

local scan = Instance.new("TextButton")
scan.Size = UDim2.new(1, -16, 0, 38)
scan.Position = UDim2.fromOffset(8, 42)
scan.Text = "FULL SCAN"
scan.Parent = frame

local copy = Instance.new("TextButton")
copy.Size = UDim2.new(0.48, -8, 0, 32)
copy.Position = UDim2.fromOffset(8, 350)
copy.Text = "COPY"
copy.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.new(0.48, -8, 0, 32)
close.Position = UDim2.new(0.52, 0, 0, 350)
close.Text = "CLOSE"
close.Parent = frame

local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -16, 0, 258)
output.Position = UDim2.fromOffset(8, 86)
output.BackgroundColor3 = Color3.fromRGB(12, 12, 17)
output.TextColor3 = Color3.fromRGB(210, 240, 210)
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = false
output.MultiLine = true
output.ClearTextOnFocus = false
output.TextEditable = false
output.Text = "Tekan FULL SCAN untuk mulai."
output.Parent = frame

local function fullScan()
    local lines = {}
    local function add(s)
        table.insert(lines, tostring(s))
    end

    add("=== GROWBLOX FULL CHAT SCAN ===")
    add("Player: " .. player.Name)
    add("")

    local guiObjects = {}
    local scripts = {}
    local remotes = {}

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("GuiObject") then
            local n = obj.Name:lower()
            if n:find("chat") or n:find("console")
                or n:find("input") or n:find("field")
                or n:find("send") or n:find("message")
                or n:find("button") then
                table.insert(guiObjects, obj)
            end
        end

        if obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
            table.insert(scripts, obj)
        end
    end

    add("=== CHAT UI OBJECTS ===")
    for _, obj in ipairs(guiObjects) do
        add(obj.ClassName .. " | " .. obj:GetFullName())

        if obj:IsA("TextBox") then
            add("  Text: " .. obj.Text)
            add("  Visible: " .. tostring(obj.Visible))
            add("  Active: " .. tostring(obj.Active))
        elseif obj:IsA("TextButton") then
            add("  Text: " .. obj.Text)
            add("  Visible: " .. tostring(obj.Visible))
        end
    end

    add("")
    add("=== GUI SCRIPTS (METADATA ONLY) ===")
    for _, obj in ipairs(scripts) do
        add(obj.ClassName .. " | " .. obj:GetFullName())
    end

    add("")
    add("=== REPLICATED STORAGE REMOTES ===")
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            table.insert(remotes, obj)
        end
    end

    for _, obj in ipairs(remotes) do
        add(obj.ClassName .. " | " .. obj:GetFullName())
    end

    add("")
    add("=== SCAN FINISHED ===")
    add("Jumlah UI terkait: " .. #guiObjects)
    add("Jumlah script GUI: " .. #scripts)
    add("Jumlah remote: " .. #remotes)
    add("Catatan: daftar remote bukan bukti bahwa remote tersebut mengirim chat.")

    output.Text = table.concat(lines, "\n")
end

scan.MouseButton1Click:Connect(fullScan)

copy.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(output.Text)
    end
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)
