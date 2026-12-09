-- GrowBlox Auto Chat
-- GUI kecil + draggable + START/STOP

local Players = game:GetService("Players")
local VIM = game:GetService("VirtualInputManager")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local input = player.PlayerGui.ChatGui.HUD.ConsoleClip.Bar.Field.Input

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxAutoChat"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(240, 115)
frame.Position = UDim2.new(0.5, -120, 0.5, -57)
frame.BackgroundColor3 = Color3.fromRGB(30,30,36)
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,25)
title.Text = "GROWBLOX AUTO CHAT"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.Parent = frame

local message = Instance.new("TextBox")
message.Position = UDim2.fromOffset(8,32)
message.Size = UDim2.new(1,-16,0,28)
message.PlaceholderText = "Tulis pesan..."
message.Text = ""
message.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(8,68)
toggle.Size = UDim2.new(1,-16,0,30)
toggle.Text = "START"
toggle.Parent = frame

local running = false

toggle.MouseButton1Click:Connect(function()
    running = not running
    toggle.Text = running and "STOP" or "START"

    while running do
        if message.Text ~= "" then
            input:CaptureFocus()
            input.Text = message.Text
            task.wait(0.2)
            VIM:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
            task.wait(0.1)
            VIM:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
        end
        task.wait(5)
    end
end)end)
