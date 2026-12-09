
-- GROWBLOX FULL INSPECTOR V2
-- Android Executor
-- Compact GUI | Draggable | Copy | Minimize | Close
-- One-pass client-side scan

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- GUI parent compatibility
local function getParent()
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end

    return player:WaitForChild("PlayerGui")
end

local parent = getParent()

pcall(function()
    local old = parent:FindFirstChild("GrowBloxInspectorV2")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxInspectorV2"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = parent

local function make(class, props, target)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        pcall(function()
            obj[k] = v
        end)
    end
    obj.Parent = target
    return obj
end

local main = make("Frame", {
    Size = UDim2.fromOffset(300, 250),
    Position = UDim2.new(0.5,-150,0.5,-125),
    BackgroundColor3 = Color3.fromRGB(25,27,34),
    BorderSizePixel = 0,
    Active = true
}, gui)

make("UICorner", {
    CornerRadius = UDim.new(0,8)
}, main)

local header = make("TextLabel", {
    Size = UDim2.new(1,-100,0,30),
    Position = UDim2.fromOffset(8,0),
    BackgroundTransparency = 1,
    Text = "GROWBLOX INSPECTOR V2",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local function button(text, pos, size, target)
    local b = make("TextButton", {
        Position = pos,
        Size = size,
        BackgroundColor3 = Color3.fromRGB(48,53,66),
        Text = text,
        TextColor3 = Color3.new(1,1,1),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0
    }, target)

    make("UICorner", {
        CornerRadius = UDim.new(0,5)
    }, b)

    return b
end

local minimize = button("_",
    UDim2.new(1,-57,0,4),
    UDim2.fromOffset(24,22),main)

local close = button("X",
    UDim2.new(1,-29,0,4),
    UDim2.fromOffset(24,22),main)

local scan = button("FULL SCAN",
    UDim2.fromOffset(8,34),
    UDim2.new(1,-16,0,30),main)

scan.BackgroundColor3 = Color3.fromRGB(25,110,180)

local copy = button("COPY ALL",
    UDim2.fromOffset(8,69),
    UDim2.new(1,-16,0,27),main)

local status = make("TextLabel", {
    Position = UDim2.fromOffset(9,99),
    Size = UDim2.new(1,-18,0,19),
    BackgroundTransparency = 1,
    Text = "Ready",
    TextColor3 = Color3.fromRGB(190,205,220),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local output = make("TextBox", {
    Position = UDim2.fromOffset(8,121),
    Size = UDim2.new(1,-16,1,-129),
    BackgroundColor3 = Color3.fromRGB(13,15,20),
    TextColor3 = Color3.fromRGB(215,225,235),
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextEditable = true,
    Text = "Press FULL SCAN to begin."
}, main)

make("UICorner", {
    CornerRadius = UDim.new(0,5)
}, output)

-- Dragging helper
local function draggable(frame, handle)
    local dragging = false
    local startInput
    local startPosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            startInput = input.Position
            startPosition = frame.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            local delta = input.Position - startInput
            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

draggable(main,header)

-- Minimized draggable bar
local bar = button("GROWBLOX +",
    UDim2.new(0,12,0.5,0),
    UDim2.fromOffset(130,30),gui)

bar.Visible = false
draggable(bar,bar)

minimize.MouseButton1Click:Connect(function()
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

-- Scanner
local busy = false
local resultText = ""

local keywords = {
    "block","tile","place","break","destroy","mine",
    "collect","drop","pickup","loot","inventory","item",
    "backpack","hotbar","slot","world","grid","remote",
    "plant","seed","harvest","farm","build","tool",
    "interact","action","prompt","click"
}

local function matches(name)
    name = string.lower(name)

    for _, word in ipairs(keywords) do
        if string.find(name,word,1,true) then
            return true
        end
    end

    return false
end

local function scanGame()
    local lines = {}
    local counts = {}
    local matchesCount = 0
    local errors = 0
    local outputLimit = 6000

    local function add(s)
        if #lines < outputLimit then
            lines[#lines+1] = tostring(s)
        end
    end

    add("=== GROWBLOX CLIENT INSPECTION ===")
    add("Player: "..player.Name)
    add("Time: "..os.date("%Y-%m-%d %H:%M:%S"))
    add("")

    status.Text = "Getting accessible objects..."

    local ok, objects = pcall(function()
        return game:GetDescendants()
    end)

    if not ok then
        return "ERROR: "..tostring(objects)
    end

    add("Total accessible instances: "..#objects)
    add("")
    add("=== MATCHING OBJECTS ===")

    local total = #objects

    for i,obj in ipairs(objects) do
        local success = pcall(function()
            local class = obj.ClassName
            counts[class] = (counts[class] or 0) + 1

            local isRelevant =
                class == "RemoteEvent"
                or class == "RemoteFunction"
                or class == "UnreliableRemoteEvent"
                or class == "BindableEvent"
                or class == "BindableFunction"
                or class == "Tool"
                or class == "ProximityPrompt"
                or class == "ClickDetector"
                or class == "LocalScript"
                or class == "ModuleScript"
                or matches(obj.Name)

            if isRelevant then
                matchesCount = matchesCount + 1
                add("["..class.."] "..obj:GetFullName())
            end
        end)

        if not success then
            errors = errors + 1
        end

        if i % 100 == 0 then
            status.Text = "Scanning "..i.." / "..total
            task.wait()
        end
    end

    add("")
    add("=== CLASS COUNTS ===")

    for class,amount in pairs(counts) do
        add(class..": "..amount)
    end

    add("")
    add("=== PLAYER INVENTORY ===")

    local backpack = player:FindFirstChild("Backpack")

    if backpack then
        for _,obj in ipairs(backpack:GetChildren()) do
            add("["..obj.ClassName.."] "..obj.Name)
        end
    else
        add("Backpack not found.")
    end

    local character = player.Character

    if character then
        add("")
        add("=== CHARACTER TOOLS ===")

        for _,obj in ipairs(character:GetChildren()) do
            if obj:IsA("Tool") then
                add("[Tool] "..obj.Name)
            end
        end
    end

    add("")
    add("=== SUMMARY ===")
    add("Total objects: "..total)
    add("Matching objects: "..matchesCount)
    add("Errors: "..errors)
    add("Output line limit: "..outputLimit)
    add("Client-visible objects only.")
    add("Server-only code and event listeners are not exposed.")
    add("=== END ===")

    return table.concat(lines,"\n")
end

scan.MouseButton1Click:Connect(function()
    if busy then return end

    busy = true
    scan.Text = "SCANNING..."
    status.Text = "Starting scan..."

    task.spawn(function()
        local ok,result = pcall(scanGame)

        if ok then
            resultText = result
            output.Text = result
            status.Text = "Complete: "..#result.." characters"
        else
            resultText = "SCAN ERROR:\n"..tostring(result)
            output.Text = resultText
            status.Text = "Scan error - see output"
        end

        scan.Text = "FULL SCAN"
        busy = false
    end)
end)

copy.MouseButton1Click:Connect(function()
    if resultText == "" then
        status.Text = "Run FULL SCAN first."
        return
    end

    local copied = false

    if type(setclipboard) == "function" then
        copied = pcall(setclipboard,resultText)
    elseif type(toclipboard) == "function" then
        copied = pcall(toclipboard,resultText)
    end

    if copied then
        status.Text = "Copied all results!"
    else
        status.Text = "Select output and copy manually."
    end
end)

print("GrowBlox Inspector V2 loaded.")
