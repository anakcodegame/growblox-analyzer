
-- GROWBLOX SYSTEM ANALYZER v1.1
-- Read-only GUI inspector
-- Focus: visible panels, positions, sizes, text, and scrolling frames

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then
    warn("LocalPlayer belum tersedia")
    return
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function getUIParent()
    if typeof(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    return CoreGui
end

local old = getUIParent():FindFirstChild("GBAnalyzerV11")
if old then old:Destroy() end

local Screen = Instance.new("ScreenGui")
Screen.Name = "GBAnalyzerV11"
Screen.ResetOnSpawn = false
Screen.Parent = getUIParent()

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(340, 210)
Main.Position = UDim2.new(0, 30, 0.35, 0)
Main.BackgroundColor3 = Color3.fromRGB(25, 27, 35)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = Screen

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(40, 44, 58)
Title.Text = "GROWBLOX ANALYZER v1.1"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = Main

local function makeButton(text, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 35)
    b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = Color3.fromRGB(65, 90, 140)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = Main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local ScanButton = makeButton("SCAN VISIBLE GUI", 48)
local CopyButton = makeButton("COPY REPORT", 91)
local CloseButton = makeButton("CLOSE", 134)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -20, 0, 25)
Status.Position = UDim2.fromOffset(10, 175)
Status.BackgroundTransparency = 1
Status.Text = "Ready"
Status.TextColor3 = Color3.fromRGB(190, 210, 190)
Status.Font = Enum.Font.Gotham
Status.TextSize = 12
Status.Parent = Main

-- Drag window
local dragging = false
local dragStart, startPos

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

Title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        local moveInput = input
        moveInput.Changed:Connect(function()
            if moveInput.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

local lastReport = ""

local function isEffectivelyVisible(obj)
    local current = obj
    while current and current ~= PlayerGui do
        if current:IsA("GuiObject") and not current.Visible then
            return false
        end
        if current:IsA("ScreenGui") and not current.Enabled then
            return false
        end
        current = current.Parent
    end
    return true
end

local function getPath(obj)
    local parts = {}
    local current = obj
    local count = 0

    while current and current ~= PlayerGui and count < 12 do
        table.insert(parts, 1, current.Name)
        current = current.Parent
        count += 1
    end

    return table.concat(parts, ".")
end

local function safeText(obj)
    if obj:IsA("TextLabel") or obj:IsA("TextButton")
    or obj:IsA("TextBox") then
        return tostring(obj.Text):sub(1, 100)
    end
    return ""
end

local function scan()
    local lines = {}
    local counts = {}
    local panels = {}
    local textItems = {}
    local images = {}
    local scrolls = {}

    local descendants = PlayerGui:GetDescendants()

    table.insert(lines, "GROWBLOX SYSTEM ANALYZER v1.1")
    table.insert(lines, "Time: " .. os.date("%Y-%m-%d %H:%M:%S"))
    table.insert(lines, "Total GUI descendants: " .. #descendants)
    table.insert(lines, "")

    for _, obj in ipairs(descendants) do
        if obj:IsDescendantOf(Screen) then
            continue
        end

        counts[obj.ClassName] = (counts[obj.ClassName] or 0) + 1

        if not obj:IsA("GuiObject") or not isEffectivelyVisible(obj) then
            continue
        end

        local path = getPath(obj)
        local pos = obj.AbsolutePosition
        local size = obj.AbsoluteSize

        if obj:IsA("Frame") or obj:IsA("ScrollingFrame") then
            table.insert(panels, {
                path = path,
                class = obj.ClassName,
                x = math.floor(pos.X),
                y = math.floor(pos.Y),
                w = math.floor(size.X),
                h = math.floor(size.Y),
                name = obj.Name
            })
        end

        local txt = safeText(obj)
        if txt ~= "" and #textItems < 180 then
            table.insert(textItems,
                obj.ClassName .. " | " .. path ..
                " | Text: " .. txt
            )
        end

        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            local id = obj.Image
            if id and id ~= "" then
                images[id] = (images[id] or 0) + 1
            end
        end

        if obj:IsA("ScrollingFrame") then
            table.insert(scrolls,
                path ..
                " | Position: " .. tostring(obj.CanvasPosition) ..
                " | CanvasSize: " .. tostring(obj.CanvasSize) ..
                " | Window: " .. tostring(obj.AbsoluteSize)
            )
        end
    end

    table.insert(lines, "==============================")
    table.insert(lines, "CLASS COUNTS")
    table.insert(lines, "==============================")

    for className, amount in pairs(counts) do
        table.insert(lines, className .. ": " .. amount)
    end

    table.sort(panels, function(a, b)
        return (a.w * a.h) > (b.w * b.h)
    end)

    table.insert(lines, "")
    table.insert(lines, "==============================")
    table.insert(lines, "VISIBLE PANELS (largest first)")
    table.insert(lines, "==============================")

    for i = 1, math.min(#panels, 100) do
        local p = panels[i]
        table.insert(lines,
            p.class .. " | " .. p.path ..
            " | X=" .. p.x .. " Y=" .. p.y ..
            " W=" .. p.w .. " H=" .. p.h
        )
    end

    table.insert(lines, "")
    table.insert(lines, "==============================")
    table.insert(lines, "VISIBLE TEXT / BUTTONS")
    table.insert(lines, "==============================")

    for _, item in ipairs(textItems) do
        table.insert(lines, item)
    end

    table.insert(lines, "")
    table.insert(lines, "==============================")
    table.insert(lines, "SCROLLING FRAMES")
    table.insert(lines, "==============================")

    for _, item in ipairs(scrolls) do
        table.insert(lines, item)
    end

    table.insert(lines, "")
    table.insert(lines, "==============================")
    table.insert(lines, "UNIQUE IMAGE IDS")
    table.insert(lines, "==============================")

    local imageCount = 0
    for id, amount in pairs(images) do
        imageCount += 1
        if imageCount <= 100 then
            table.insert(lines, id .. " | occurrences: " .. amount)
        end
    end

    table.insert(lines, "Unique image IDs: " .. imageCount)

    lastReport = table.concat(lines, "\n")
    Status.Text = "Scan selesai: " .. #descendants .. " objek"
    print(lastReport)
end

ScanButton.MouseButton1Click:Connect(function()
    Status.Text = "Scanning..."
    task.spawn(scan)
end)

CopyButton.MouseButton1Click:Connect(function()
    if lastReport == "" then
        Status.Text = "Scan dulu!"
        return
    end

    if typeof(setclipboard) == "function" then
        setclipboard(lastReport)
        Status.Text = "Report copied!"
    else
        Status.Text = "Clipboard tidak tersedia; cek console"
        print(lastReport)
    end
end)

CloseButton.MouseButton1Click:Connect(function()
    Screen:Destroy()
end)

print("GrowBlox Analyzer v1.1 loaded")
