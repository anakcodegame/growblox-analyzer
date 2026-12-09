
-- GROWBLOX AUTO CHAT
-- Menggunakan UI chat yang terlihat, tanpa remote tersembunyi.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxAutoChat"
gui.ResetOnSpawn = false

pcall(function()
    gui.Parent = CoreGui
end)

if not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(280, 205)
frame.Position = UDim2.new(0.5, -140, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
frame.Active = true
frame.Draggable = true

local function make(class, parent, text, pos, size)
    local obj = Instance.new(class)
    obj.Parent = parent
    obj.Position = pos
    obj.Size = size
    if obj:IsA("TextButton") or obj:IsA("TextLabel") then
        obj.Text = text
    end
    return obj
end

make("TextLabel", frame, "GROWBLOX AUTO CHAT",
    UDim2.fromOffset(10, 8), UDim2.fromOffset(260, 25))

local message = make("TextBox", frame, "",
    UDim2.fromOffset(10, 42), UDim2.fromOffset(260, 35))
message.PlaceholderText = "Tulis pesan..."
message.Text = ""
message.ClearTextOnFocus = false

local delayBox = make("TextBox", frame, "5",
    UDim2.fromOffset(10, 85), UDim2.fromOffset(80, 30))
delayBox.PlaceholderText = "Delay"
delayBox.ClearTextOnFocus = false

local send = make("TextButton", frame, "SEND ONCE",
    UDim2.fromOffset(105, 85), UDim2.fromOffset(165, 30))

local toggle = make("TextButton", frame, "START AUTO",
    UDim2.fromOffset(10, 130), UDim2.fromOffset(260, 35))

local status = make("TextLabel", frame, "Status: OFF",
    UDim2.fromOffset(10, 170), UDim2.fromOffset(260, 25))

-- Belum mengirim otomatis: perlu pemetaan UI chat game yang tepat.
send.MouseButton1Click:Connect(function()
    status.Text = "Status: perlu sambungkan UI chat"
end)

local running = false

toggle.MouseButton1Click:Connect(function()
    running = not running
    toggle.Text = running and "STOP AUTO" or "START AUTO"
    status.Text = running and "Status: ON (belum tersambung)" or "Status: OFF"
end)

gui.Destroying:Connect(function()
    running = false
end)
