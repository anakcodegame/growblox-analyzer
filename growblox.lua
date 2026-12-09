
-- GROWBLOX AUTO CHAT V6

local Players = game:GetService("Players")
local VIM = game:GetService("VirtualInputManager")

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
local busy = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxAutoChatV6"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(290, 250)
frame.Position = UDim2.new(0.5, -145, 0.5, -125)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
frame.Parent = gui

local function button(text, y, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 34)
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
title.Text = "GROWBLOX AUTO CHAT V6"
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
message.Position = UDim2.fromOffset(10, 38)
message.PlaceholderText = "Tulis pesan..."
message.Text = ""
message.ClearTextOnFocus = false
message.TextColor3 = Color3.new(1, 1, 1)
message.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
message.Parent = frame

local delayBox = Instance.new("TextBox")
delayBox.Size = UDim2.new(1, -20, 0, 30)
delayBox.Position = UDim2.fromOffset(10, 80)
delayBox.PlaceholderText = "Delay detik"
delayBox.Text = "5"
delayBox.ClearTextOnFocus = false
delayBox.TextColor3 = Color3.new(1, 1, 1)
delayBox.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
delayBox.Parent = frame

local sendOnce = button(
    "SEND ONCE",
    117,
    Color3.fromRGB(40, 120, 80)
)

local autoButton = button(
    "AUTO SEND: OFF",
    156,
    Color3.fromRGB(130, 70, 50)
)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 25)
status.Position = UDim2.fromOffset(10, 205)
status.BackgroundTransparency = 1
status.Text = "Status: Ready"
status.TextColor3 = Color3.new(1, 1, 1)
status.Parent = frame

-- SEND FUNCTION
local function sendMessage()
    if busy then return end

    local msg = message.Text
    if msg == "" then
        status.Text = "Status: Pesan kosong!"
        return
    end

    busy = true

    local success, err = pcall(function()
        chatInput.Text = msg
        chatInput:CaptureFocus()
        task.wait(0.15)

        VIM:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
        task.wait(0.05)
        VIM:SendKeyEvent(false, Enum.KeyCode.Return, false, game)

        task.wait(0.2)
    end)

    if success then
        status.Text = "Status: Submit dicoba"
    else
        status.Text = "Status: Gagal - " .. tostring(err)
    end

    busy = false
end

sendOnce.MouseButton1Click:Connect(sendMessage)

autoButton.MouseButton1Click:Connect(function()
    running = not running

    if running then
        autoButton.Text = "AUTO SEND: ON"
        status.Text = "Status: Auto aktif"
    else
        autoButton.Text = "AUTO SEND: OFF"
        status.Text = "Status: Auto berhenti"
    end
end)

task.spawn(function()
    while gui.Parent do
        if running and not busy then
            local delay = math.clamp(
                tonumber(delayBox.Text) or 5,
                1,
                3600
            )

            sendMessage()
            task.wait(delay)
        else
            task.wait(0.2)
        end
    end
end)

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    message.Visible = not minimized
    delayBox.Visible = not minimized
    sendOnce.Visible = not minimized
    autoButton.Visible = not minimized
    status.Visible = not minimized

    frame.Size = minimized
        and UDim2.fromOffset(290, 32)
        or UDim2.fromOffset(290, 250)
end)

close.MouseButton1Click:Connect(function()
    running = false
    gui:Destroy()
end)
