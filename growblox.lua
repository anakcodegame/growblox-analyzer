-- GROWBLOX AUTO CHAT V5
-- GUI + input chat berdasarkan hasil scan

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local chatInput = playerGui
    :WaitForChild("ChatGui")
    :WaitForChild("HUD")
    :WaitForChild("ConsoleClip")
    :WaitForChild("Bar")
    :WaitForChild("Field")
    :WaitForChild("Input")

local running = false
local minimized = false
local delayTime = 5

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxAutoChatV5"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 245)
frame.Position = UDim2.new(0.5, -140, 0.5, -122)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
frame.Parent = gui

local function makeButton(text, y, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 32)
    b.Position = UDim2.fromOffset(10, y)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.BackgroundColor3 = color
    b.Parent = frame
    return b
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 0, 30)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "GROWBLOX AUTO CHAT V5"
title.TextColor3 = Color3.new(1, 1, 1)
title.Parent = frame

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(25, 25)
minimize.Position = UDim2.new(1, -60, 0, 3)
minimize.Text = "-"
minimize.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(25, 25)
close.Position = UDim2.new(1, -30, 0, 3)
close.Text = "X"
close.Parent = frame

local message = Instance.new("TextBox")
message.Size = UDim2.new(1, -20, 0, 35)
message.Position = UDim2.fromOffset(10, 40)
message.PlaceholderText = "Tulis pesan..."
message.Text = ""
message.ClearTextOnFocus = false
message.TextColor3 = Color3.new(1, 1, 1)
message.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
message.Parent = frame

local delayBox = Instance.new("TextBox")
delayBox.Size = UDim2.new(1, -20, 0, 30)
delayBox.Position = UDim2.fromOffset(10, 82)
delayBox.PlaceholderText = "Delay detik (contoh: 5)"
delayBox.Text = "5"
delayBox.ClearTextOnFocus = false
delayBox.TextColor3 = Color3.new(1, 1, 1)
delayBox.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
delayBox.Parent = frame

local send = makeButton("SEND ONCE", 120, Color3.fromRGB(40, 120, 80))
local toggle = makeButton("AUTO CHAT: OFF", 158, Color3.fromRGB(130, 70, 50))

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 25)
status.Position = UDim2.fromOffset(10, 198)
status.BackgroundTransparency = 1
status.Text = "Status: Ready"
status.TextColor3 = Color3.new(1, 1, 1)
status.Parent = frame

-- Mengisi input saja; belum mengirim pesan.
local function fillChat()
    local msg = message.Text
    if msg == "" then
        status.Text = "Status: Pesan kosong!"
        return false
    end

    chatInput.Text = msg
    status.Text = "Status: Input terisi"
    return true
end

send.MouseButton1Click:Connect(fillChat)

toggle.MouseButton1Click:Connect(function()
    running = not running

    if running then
        toggle.Text = "AUTO CHAT: ON"
        status.Text = "Status: Auto aktif"
    else
        toggle.Text = "AUTO CHAT: OFF"
        status.Text = "Status: Auto berhenti"
    end
end)

task.spawn(function()
    while gui.Parent do
        if running then
            local n = tonumber(delayBox.Text)
            delayTime = math.clamp(n or 5, 1, 3600)

            if fillChat() then
                task.wait(delayTime)
            else
                running = false
            end
        else
            task.wait(0.2)
        end
    end
end)

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    message.Visible = not minimized
    delayBox.Visible = not minimized
    send.Visible = not minimized
    toggle.Visible = not minimized
    status.Visible = not minimized
    frame.Size = minimized
        and UDim2.fromOffset(280, 32)
        or UDim2.fromOffset(280, 245)
end)

close.MouseButton1Click:Connect(function()
    running = false
    gui:Destroy()
end)