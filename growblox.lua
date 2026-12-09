
-- GROWBLOX COMPANION - ANDROID
-- Visual grid companion
-- Tidak memanggil RemoteEvent game.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local parent = (gethui and gethui()) or CoreGui

pcall(function()
    local old = parent:FindFirstChild("GrowBloxCompanion")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxCompanion"
gui.ResetOnSpawn = false
gui.Parent = parent

local function new(class, props, par)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = par
    return obj
end

local main = new("Frame", {
    Size = UDim2.fromOffset(255, 205),
    Position = UDim2.new(.5, -127, .5, -102),
    BackgroundColor3 = Color3.fromRGB(25,27,34),
    BorderSizePixel = 0,
    Active = true
}, gui)

new("UICorner", {CornerRadius=UDim.new(0,9)}, main)

local title = new("TextLabel", {
    Size = UDim2.new(1,-65,0,30),
    Position = UDim2.fromOffset(8,0),
    BackgroundTransparency = 1,
    Text = "GROWBLOX COMPANION",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local function button(parent, text, pos, size)
    local b = new("TextButton", {
        Position = pos,
        Size = size,
        BackgroundColor3 = Color3.fromRGB(48,52,64),
        TextColor3 = Color3.new(1,1,1),
        Text = text,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        BorderSizePixel = 0
    }, parent)
    new("UICorner", {CornerRadius=UDim.new(0,5)}, b)
    return b
end

local close = button(main, "X", UDim2.new(1,-29,0,4), UDim2.fromOffset(24,22))
local mini = button(main, "_", UDim2.new(1,-56,0,4), UDim2.fromOffset(24,22))

local block = new("TextBox", {
    Position = UDim2.fromOffset(9,38),
    Size = UDim2.new(1,-18,0,28),
    BackgroundColor3 = Color3.fromRGB(39,42,52),
    TextColor3 = Color3.new(1,1,1),
    PlaceholderText = "Nama block...",
    Text = "",
    TextSize = 12,
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham
}, main)
new("UICorner", {CornerRadius=UDim.new(0,5)}, block)

local mode = "PLACE"
local modes = {"PLACE","BREAK","COLLECT"}
local modeButtons = {}

for i, name in ipairs(modes) do
    local b = button(main, name,
        UDim2.fromOffset(9+(i-1)*81,75),
        UDim2.fromOffset(77,29))
    modeButtons[name] = b
    b.MouseButton1Click:Connect(function()
        mode = name
        for n, btn in pairs(modeButtons) do
            btn.BackgroundColor3 = n == mode
                and Color3.fromRGB(35,120,190)
                or Color3.fromRGB(48,52,64)
        end
    end)
end

modeButtons.PLACE.BackgroundColor3 = Color3.fromRGB(35,120,190)

local gridVisible = false
local gridSize = 40
local gridLayer = new("Frame", {
    Size = UDim2.fromScale(1,1),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 1
}, gui)

local function drawGrid()
    gridLayer:ClearAllChildren()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local vp = camera.ViewportSize
    for x = 0, vp.X, gridSize do
        new("Frame", {
            Position = UDim2.fromOffset(x,0),
            Size = UDim2.new(0,1,1,0),
            BackgroundColor3 = Color3.fromRGB(90,190,255),
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0
        }, gridLayer)
    end
    for y = 0, vp.Y, gridSize do
        new("Frame", {
            Position = UDim2.fromOffset(0,y),
            Size = UDim2.new(1,0,0,1),
            BackgroundColor3 = Color3.fromRGB(90,190,255),
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0
        }, gridLayer)
    end
end

local gridBtn = button(main, "GRID: OFF",
    UDim2.fromOffset(9,115), UDim2.fromOffset(112,29))

gridBtn.MouseButton1Click:Connect(function()
    gridVisible = not gridVisible
    gridLayer.Visible = gridVisible
    gridBtn.Text = gridVisible and "GRID: ON" or "GRID: OFF"
    if gridVisible then drawGrid() end
end)

local sizeBtn = button(main, "GRID SIZE: 40",
    UDim2.fromOffset(128,115), UDim2.fromOffset(118,29))

sizeBtn.MouseButton1Click:Connect(function()
    gridSize = gridSize + 10
    if gridSize > 100 then gridSize = 20 end
    sizeBtn.Text = "GRID SIZE: "..gridSize
    if gridVisible then drawGrid() end
end)

local status = new("TextLabel", {
    Position = UDim2.fromOffset(9,153),
    Size = UDim2.new(1,-18,0,37),
    BackgroundTransparency = 1,
    Text = "Mode: PLACE | Ready",
    TextColor3 = Color3.fromRGB(190,200,215),
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextWrapped = true
}, main)

local function updateStatus()
    status.Text = "Mode: "..mode.." | Block: "..(block.Text ~= "" and block.Text or "-")
end

block.FocusLost:Connect(updateStatus)
for _, b in pairs(modeButtons) do
    b.MouseButton1Click:Connect(updateStatus)
end

-- Drag main window
local dragging, dragStart, startPos

main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if input.Position.Y <= main.AbsolutePosition.Y + 32 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Draggable minimized bar
local bar = button(gui, "GROWBLOX  +",
    UDim2.new(0,15,0.5,0), UDim2.fromOffset(125,30))
bar.Visible = false

local barDrag, barStart, barPos = false
bar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        barDrag = true
        barStart = input.Position
        barPos = bar.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if barDrag and (input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = input.Position - barStart
        bar.Position = UDim2.new(
            barPos.X.Scale, barPos.X.Offset+d.X,
            barPos.Y.Scale, barPos.Y.Offset+d.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        barDrag = false
    end
end)

mini.MouseButton1Click:Connect(function()
    main.Visible = false
    bar.Visible = true
end)

bar.MouseButton1Click:Connect(function()
    bar.Visible = false
    main.Visible = true
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

print("GrowBlox Companion loaded")
