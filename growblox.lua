
-- GROWBLOX AUTO CHAT v1.0
-- Client-side chat UI

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local player = Players.LocalPlayer
local running = false
local delayTime = 5
local message = "Hello GrowBlox!"

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxAutoChat"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 190)
frame.Position = UDim2.new(0.5, -140, 0.5, -95)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundTransparency = 1
title.Text = "GROWBLOX AUTO CHAT"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local input = Instance.new("TextBox")
input.Position = UDim2.fromOffset(12, 42)
input.Size = UDim2.new(1, -24, 0, 35)
input.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
input.TextColor3 = Color3.new(1, 1, 1)
input.PlaceholderText = "Masukkan pesan..."
input.Text = message
input.ClearTextOnFocus = false
input.Font = Enum.Font.Gotham
input.TextSize = 13
input.Parent = frame

local delayBox = Instance.new("TextBox")
delayBox.Position = UDim2.fromOffset(12, 85)
delayBox.Size = UDim2.fromOffset(100, 30)
delayBox.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
delayBox.TextColor3 = Color3.new(1, 1, 1)
delayBox.Text = "5"
delayBox.PlaceholderText = "Delay"
delayBox.Font = Enum.Font.Gotham
delayBox.TextSize = 13
delayBox.Parent = frame

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(120, 85)
status.Size = UDim2.fromOffset(148, 30)
status.BackgroundTransparency = 1
status.Text = "Status: OFF"
status.TextColor3 = Color3.fromRGB(255, 100, 100)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = frame

local function sendMessage()
    local text = input.Text
    if text == "" then return end

    local channels = TextChatService:FindFirstChild("TextChannels")
    local channel = channels and channels:FindFirstChild("RBXGeneral")

    if channel then
        channel:SendAsync(text)
    else
        warn("Default chat channel not found.")
    end
end

local sendButton = Instance.new("TextButton")
sendButton.Position = UDim2.fromOffset(12, 128)
sendButton.Size = UDim2.fromOffset(120, 38)
sendButton.Text = "SEND ONCE"
sendButton.BackgroundColor3 = Color3.fromRGB(50, 110, 180)
sendButton.TextColor3 = Color3.new(1, 1, 1)
sendButton.Font = Enum.Font.GothamBold
sendButton.TextSize = 12
sendButton.Parent = frame

sendButton.MouseButton1Click:Connect(sendMessage)

local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(140, 128)
toggle.Size = UDim2.fromOffset(128, 38)
toggle.Text = "START AUTO"
toggle.BackgroundColor3 = Color3.fromRGB(35, 145, 85)
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 12
toggle.Parent = frame

toggle.MouseButton1Click:Connect(function()
    running = not running

    if running then
        toggle.Text = "STOP AUTO"
        toggle.BackgroundColor3 = Color3.fromRGB(180, 65, 65)
        status.Text = "Status: ON"
        status.TextColor3 = Color3.fromRGB(100, 255, 130)

        task.spawn(function()
            while running do
                delayTime = math.clamp(
                    tonumber(delayBox.Text) or 5,
                    5,
                    3600
                )

                sendMessage()
                task.wait(delayTime)
            end
        end)
    else
        toggle.Text = "START AUTO"
        toggle.BackgroundColor3 = Color3.fromRGB(35, 145, 85)
        status.Text = "Status: OFF"
        status.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
end)

print("GrowBlox Auto Chat loaded!")
