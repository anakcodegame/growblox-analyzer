
-- GROWBLOX AUTO CHAT v2
-- UI chat detection; no hidden RemoteEvent.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxAutoChatV2"
gui.ResetOnSpawn = false

pcall(function()
    gui.Parent = gethui()
end)
if not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.fromOffset(290, 230)
frame.Position = UDim2.new(0.5, -145, 0.5, -115)
frame.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

local function make(class, parent, text, pos, size)
    local obj = Instance.new(class)
    obj.Parent = parent
    obj.Position = pos
    obj.Size = size
    obj.Text = text
    obj.Font = Enum.Font.Gotham
    obj.TextSize = 13
    obj.BackgroundColor3 = Color3.fromRGB(48, 52, 68)
    obj.TextColor3 = Color3.new(1, 1, 1)
    obj.BorderSizePixel = 0
    return obj
end

make("TextLabel", frame, "GROWBLOX AUTO CHAT",
    UDim2.fromOffset(10, 8), UDim2.fromOffset(155, 27)).BackgroundTransparency = 1

local minimize = make("TextButton", frame, "—",
    UDim2.fromOffset(215, 7), UDim2.fromOffset(28, 27))

local close = make("TextButton", frame, "X",
    UDim2.fromOffset(248, 7), UDim2.fromOffset(30, 27))
close.BackgroundColor3 = Color3.fromRGB(150, 55, 55)

local message = make("TextBox", frame, "",
    UDim2.fromOffset(10, 45), UDim2.fromOffset(270, 35))
message.PlaceholderText = "Masukkan pesan..."
message.ClearTextOnFocus = false

local delayBox = make("TextBox", frame, "5",
    UDim2.fromOffset(10, 88), UDim2.fromOffset(80, 32))
delayBox.PlaceholderText = "Delay"
delayBox.ClearTextOnFocus = false

local once = make("TextButton", frame, "SEND ONCE",
    UDim2.fromOffset(100, 88), UDim2.fromOffset(180, 32))

local toggle = make("TextButton", frame, "START AUTO",
    UDim2.fromOffset(10, 130), UDim2.fromOffset(270, 35))

local status = make("TextLabel", frame, "Status: READY",
    UDim2.fromOffset(10, 177), UDim2.fromOffset(270, 25))
status.BackgroundTransparency = 1

-- Find visible game chat TextBox
local function findChatBox()
    local roots = {
        player:FindFirstChildOfClass("PlayerGui"),
        CoreGui
    }

    local candidates = {}

    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("TextBox")
                and not obj:IsDescendantOf(gui)
                and obj.Visible
                and obj.AbsoluteSize.X > 150
                and obj.AbsoluteSize.Y > 15 then

                    local name = (
                        obj.Name .. " " ..
                        obj.PlaceholderText
                    ):lower()

                    local score = 0
                    if name:find("chat") then score += 5 end
                    if name:find("message") then score += 4 end
                    if name:find("input") then score += 3 end
                    if name:find("bar") then score += 2 end

                    table.insert(candidates, {
                        box = obj,
                        score = score
                    })
                end
            end
        end
    end

    table.sort(candidates, function(a, b)
        return a.score > b.score
    end)

    return candidates[1] and candidates[1].box
end

local function sendMessage()
    local text = message.Text
    if text == "" then
        status.Text = "Status: Isi pesan dulu!"
        return false
    end

    local box = findChatBox()
    if not box then
        status.Text = "Status: Chat TextBox tidak ditemukan"
        warn("Chat TextBox tidak ditemukan. Perlu pemeriksaan UI.")
        return false
    end

    local success = pcall(function()
        box:CaptureFocus()
        task.wait(0.15)
        box.Text = text
        task.wait(0.15)
        box:ReleaseFocus(true)
    end)

    status.Text = success and
        "Status: Pesan dicoba dikirim" or
        "Status: Gagal mengirim"

    return success
end

once.MouseButton1Click:Connect(sendMessage)

local running = false

toggle.MouseButton1Click:Connect(function()
    running = not running
    toggle.Text = running and "STOP AUTO" or "START AUTO"

    if running then
        task.spawn(function()
            while running and gui.Parent do
                sendMessage()

                local delay = tonumber(delayBox.Text) or 5
                task.wait(math.max(delay, 5))
            end
        end)
    end
end)

local minimized = false
local oldSize = frame.Size

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    frame.Size = minimized and
        UDim2.fromOffset(290, 42) or oldSize

    for _, obj in ipairs(frame:GetChildren()) do
        if obj ~= minimize and obj ~= close then
            obj.Visible = not minimized
        end
    end
end)

close.MouseButton1Click:Connect(function()
    running = false
    gui:Destroy()
end)
