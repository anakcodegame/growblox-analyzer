
-- GROWBLOX FULL INSPECTOR
-- One-pass client-side inspection
-- Compact draggable GUI + COPY ALL + MINIMIZE + CLOSE

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local function getParent()
    if typeof(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    return game:GetService("CoreGui")
end

local parent = getParent()

pcall(function()
    local old = parent:FindFirstChild("GrowBloxFullInspector")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "GrowBloxFullInspector"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = parent

local function make(class, props, target)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        pcall(function() obj[k] = v end)
    end
    obj.Parent = target
    return obj
end

local main = make("Frame", {
    Size = UDim2.fromOffset(310, 260),
    Position = UDim2.new(.5, -155, .5, -130),
    BackgroundColor3 = Color3.fromRGB(24,26,33),
    BorderSizePixel = 0,
    Active = true
}, gui)

make("UICorner", {CornerRadius=UDim.new(0,9)}, main)

local header = make("TextLabel", {
    Size = UDim2.new(1,-100,0,30),
    Position = UDim2.fromOffset(9,0),
    BackgroundTransparency = 1,
    Text = "GROWBLOX FULL INSPECTOR",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local function button(parentObj, text, pos, size)
    local b = make("TextButton", {
        Position = pos,
        Size = size,
        BackgroundColor3 = Color3.fromRGB(48,53,66),
        Text = text,
        TextColor3 = Color3.new(1,1,1),
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        AutoButtonColor = true
    }, parentObj)
    make("UICorner", {CornerRadius=UDim.new(0,5)}, b)
    return b
end

local minimize = button(main, "_",
    UDim2.new(1,-57,0,4), UDim2.fromOffset(24,22))

local close = button(main, "X",
    UDim2.new(1,-29,0,4), UDim2.fromOffset(24,22))

local scan = button(main, "FULL SCAN",
    UDim2.fromOffset(9,34), UDim2.new(1,-18,0,30))

scan.BackgroundColor3 = Color3.fromRGB(30,115,185)

local copy = button(main, "COPY ALL",
    UDim2.fromOffset(9,69), UDim2.new(1,-18,0,27))

local status = make("TextLabel", {
    Position = UDim2.fromOffset(9,99),
    Size = UDim2.new(1,-18,0,20),
    BackgroundTransparency = 1,
    Text = "Ready - press FULL SCAN",
    TextColor3 = Color3.fromRGB(180,195,215),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local output = make("TextBox", {
    Position = UDim2.fromOffset(9,122),
    Size = UDim2.new(1,-18,1,-131),
    BackgroundColor3 = Color3.fromRGB(14,16,21),
    TextColor3 = Color3.fromRGB(210,220,230),
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextEditable = true,
    Text = "Scan belum dijalankan."
}, main)

make("UICorner", {CornerRadius=UDim.new(0,5)}, output)

-- Main window drag
local function enableDrag(frame, dragArea)
    local dragging = false
    local startPos, startInput

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            startInput = input.Position
            startPos = frame.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - startInput
            frame.Position = UDim2.new(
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
end

enableDrag(main, header)

-- Draggable minimized bar
local bar = button(gui, "GROWBLOX SCAN  +",
    UDim2.new(0,12,.5,0), UDim2.fromOffset(145,32))
bar.Visible = false

enableDrag(bar, bar)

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

local resultText = ""
local busy = false

local keywords = {
    "block","tile","place","break","destroy","mine",
    "collect","drop","pickup","loot","inventory","item",
    "backpack","hotbar","slot","world","grid","remote",
    "plant","seed","harvest","farm","build","shop",
    "tool","interact","action","click","prompt","chat"
}

local function relevant(name)
    name = string.lower(name)
    for _, word in ipairs(keywords) do
        if string.find(name, word, 1, true) then
            return true
        end
    end
    return false
end

local function safePath(obj)
    local ok, path = pcall(function()
        return obj:GetFullName()
    end)
    return ok and path or obj.Name
end

local function scanGame()
    local lines = {}
    local counts = {}
    local total = 0
    local failed = 0

    local function add(text)
        lines[#lines+1] = text
    end

    local function count(class)
        counts[class] = (counts[class] or 0) + 1
    end

    add("=== GROWBLOX FULL CLIENT INSPECTION ===")
    add("Player: "..player.Name)
    add("Date: "..os.date("%Y-%m-%d %H:%M:%S"))
    add("")

    local ok, objects = pcall(function()
        return game:GetDescendants()
    end)

    if not ok then
        add("ERROR: Cannot enumerate game descendants.")
        return table.concat(lines,"\n")
    end

    total = #objects

    add("TOTAL ACCESSIBLE INSTANCES: "..total)
    add("")
    add("=== CLASS COUNTS ===")

    for _, obj in ipairs(objects) do
        local success = pcall(function()
            count(obj.ClassName)
        end)
        if not success then failed = failed + 1 end
    end

    for class, amount in pairs(counts) do
        add(class..": "..amount)
    end

    add("")
    add("=== REMOTES / BINDABLES ===")

    for _, obj in ipairs(objects) do
        pcall(function()
            local c = obj.ClassName
            if c == "RemoteEvent"
            or c == "RemoteFunction"
            or c == "UnreliableRemoteEvent"
            or c == "BindableEvent"
            or c == "BindableFunction" then
                add("["..c.."] "..safePath(obj))
            end
        end)
    end

    add("")
    add("=== SCRIPTS (NAMES AND PATHS ONLY) ===")

    for _, obj in ipairs(objects) do
        pcall(function()
            local c = obj.ClassName
            if c == "LocalScript" or c == "ModuleScript" then
                add("["..c.."] "..safePath(obj))
            end
        end)
    end

    add("")
    add("=== TOOLS / PROMPTS / CLICK DETECTORS ===")

    for _, obj in ipairs(objects) do
        pcall(function()
            local c = obj.ClassName
            if c == "Tool"
            or c == "ProximityPrompt"
            or c == "ClickDetector" then
                add("["..c.."] "..safePath(obj))
            end
        end)
    end

    add("")
    add("=== MATCHING OBJECT NAMES ===")

    for _, obj in ipairs(objects) do
        pcall(function()
            if relevant(obj.Name) then
                add("["..obj.ClassName.."] "..safePath(obj))
            end
        end)
    end

    add("")
    add("=== PLAYER INVENTORY / CHARACTER ===")

    local targets = {
        player:FindFirstChild("Backpack"),
        player.Character,
        player:FindFirstChild("PlayerGui")
    }

    for _, target in ipairs(targets) do
        if target then
            add("TARGET: "..safePath(target))
            pcall(function()
                for _, child in ipairs(target:GetDescendants()) do
                    if child:IsA("Tool") or relevant(child.Name) then
                        add("["..child.ClassName.."] "..safePath(child))
                    end
                end
            end)
        end
    end

    add("")
    add("=== WORKSPACE MATCHES ===")

    local workspaceObjects = workspace:GetDescendants()
    local shown = 0

    for _, obj in ipairs(workspaceObjects) do
        if relevant(obj.Name) then
            add("["..obj.ClassName.."] "..safePath(obj))
            shown = shown + 1
            if shown >= 3000 then
                add("LIMIT: Workspace matches truncated at 3000.")
                break
            end
        end
    end

    add("")
    add("=== SUMMARY ===")
    add("Accessible instances: "..total)
    add("Workspace matches: "..shown)
    add("Protected object errors: "..failed)
    add("Note: Server-only objects and script source are not exposed by this scan.")
    add("Note: Event connection listeners are not inspected.")
    add("=== END INSPECTION ===")

    return table.concat(lines,"\n")
end

scan.MouseButton1Click:Connect(function()
    if busy then return end
    busy = true
    scan.Text = "SCANNING..."
    status.Text = "Inspecting accessible client objects..."

    task.spawn(function()
        local ok, result = pcall(scanGame)

        if ok then
            resultText = result
            output.Text = result
            status.Text = "Scan complete - "..#result.." characters"
        else
            resultText = "SCAN ERROR:\n"..tostring(result)
            output.Text = resultText
            status.Text = "Scan finished with error"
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
        copied = pcall(setclipboard, resultText)
    elseif type(toclipboard) == "function" then
        copied = pcall(toclipboard, resultText)
    end

    status.Text = copied and "Copied all scan results!" or
        "Clipboard unsupported - select output and copy manually."
end)

print("GrowBlox Full Inspector loaded.")
