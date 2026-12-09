
--[[
    GROWBLOX SYSTEM ANALYZER
    Version: 1.0
    Type: Read-only Client Inspector

    Features:
    - Player information
    - Player attributes
    - Leaderstats
    - Backpack and tools
    - PlayerGui inspection
    - Character inspection
    - Nearby Workspace objects
    - Visible ValueObjects
    - Copy report

    No RemoteEvent invocation.
    No server modification.
    No game data modification.
]]

--==================================================
-- SERVICES
--==================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then
    warn("[GBA] LocalPlayer unavailable")
    return
end

--==================================================
-- CONFIG
--==================================================

local CONFIG = {
    Name = "GrowBloxAnalyzer",
    Version = "1.0",

    MaxGuiObjects = 1200,
    MaxWorldObjects = 350,
    MaxWorldScan = 5000,
    MaxValues = 500,

    WorldDistance = 100,
}

--==================================================
-- CLEANUP
--==================================================

local function getUIParent()
    if typeof(gethui) == "function" then
        local success, result = pcall(gethui)
        if success and result then
            return result
        end
    end

    return CoreGui
end

local UIParent = getUIParent()

pcall(function()
    local old = UIParent:FindFirstChild(CONFIG.Name)
    if old then
        old:Destroy()
    end
end)

--==================================================
-- HELPERS
--==================================================

local function safeString(value)
    local success, result = pcall(tostring, value)

    if success then
        return result
    end

    return "<unavailable>"
end

local function getFullName(object)
    local success, result = pcall(function()
        return object:GetFullName()
    end)

    if success then
        return result
    end

    return object.Name
end

local function addLine(lines, value)
    if #lines >= 12000 then
        return
    end

    table.insert(lines, safeString(value))
end

local function section(lines, name)
    addLine(lines, "")
    addLine(lines, "================================")
    addLine(lines, "  " .. name)
    addLine(lines, "================================")
end

local function getAttributes(object, lines)
    local success, attributes = pcall(function()
        return object:GetAttributes()
    end)

    if not success then
        addLine(lines, "Attributes unavailable")
        return
    end

    local found = false

    for name, value in pairs(attributes) do
        found = true
        addLine(lines, name .. " = " .. safeString(value))
    end

    if not found then
        addLine(lines, "No attributes found")
    end
end

--==================================================
-- SCAN PLAYER
--==================================================

local function scanPlayer(lines)
    section(lines, "PLAYER INFORMATION")

    addLine(lines, "Name: " .. LocalPlayer.Name)
    addLine(lines, "DisplayName: " .. LocalPlayer.DisplayName)
    addLine(lines, "UserId: " .. LocalPlayer.UserId)
    addLine(lines, "AccountAge: " .. LocalPlayer.AccountAge)

    section(lines, "PLAYER ATTRIBUTES")

    getAttributes(LocalPlayer, lines)

    section(lines, "LEADERSTATS")

    local stats = LocalPlayer:FindFirstChild("leaderstats")

    if stats then
        for _, object in ipairs(stats:GetChildren()) do
            if object:IsA("ValueBase") then
                addLine(
                    lines,
                    object.Name .. " = " .. safeString(object.Value)
                )
            end
        end
    else
        addLine(lines, "Leaderstats not available")
    end
end

--==================================================
-- SCAN BACKPACK
--==================================================

local function scanBackpack(lines)
    section(lines, "BACKPACK")

    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")

    if backpack then
        for _, object in ipairs(backpack:GetChildren()) do
            addLine(
                lines,
                object.ClassName .. " | " .. object.Name
            )

            getAttributes(object, lines)
        end
    else
        addLine(lines, "Backpack unavailable")
    end

    section(lines, "EQUIPPED TOOLS")

    local character = LocalPlayer.Character
    local found = false

    if character then
        for _, object in ipairs(character:GetChildren()) do
            if object:IsA("Tool") then
                found = true
                addLine(lines, "Tool: " .. object.Name)
            end
        end
    end

    if not found then
        addLine(lines, "No equipped tools")
    end
end

--==================================================
-- SCAN CHARACTER
--==================================================

local function scanCharacter(lines)
    section(lines, "CHARACTER")

    local character = LocalPlayer.Character

    if not character then
        addLine(lines, "Character unavailable")
        return
    end

    addLine(lines, "Character: " .. character.Name)

    getAttributes(character, lines)

    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        addLine(lines, "Health: " .. humanoid.Health)
        addLine(lines, "MaxHealth: " .. humanoid.MaxHealth)
        addLine(lines, "WalkSpeed: " .. humanoid.WalkSpeed)
        addLine(lines, "JumpPower: " .. humanoid.JumpPower)
        addLine(lines, "RigType: " .. safeString(humanoid.RigType))
    end

    for _, object in ipairs(character:GetChildren()) do
        addLine(
            lines,
            object.ClassName .. " | " .. object.Name
        )
    end
end

--==================================================
-- SCAN PLAYER GUI
--==================================================

local function scanGUI(lines)
    section(lines, "PLAYER GUI")

    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

    if not playerGui then
        addLine(lines, "PlayerGui unavailable")
        return
    end

    local descendants = playerGui:GetDescendants()
    local count = 0

    addLine(lines, "Total descendants: " .. #descendants)

    for _, object in ipairs(descendants) do
        count = count + 1

        if count > CONFIG.MaxGuiObjects then
            addLine(lines, "GUI scan limit reached")
            break
        end

        if object:IsA("TextLabel")
            or object:IsA("TextButton")
            or object:IsA("TextBox") then

            local text = object.Text or ""

            addLine(
                lines,
                object.ClassName
                .. " | "
                .. getFullName(object)
                .. " | Text: "
                .. string.sub(text, 1, 250)
            )

        elseif object:IsA("ScreenGui") then

            addLine(
                lines,
                "ScreenGui: " .. getFullName(object)
            )

        elseif object:IsA("ImageButton")
            or object:IsA("ImageLabel") then

            addLine(
                lines,
                object.ClassName
                .. " | "
                .. getFullName(object)
                .. " | Image: "
                .. object.Image
            )
        end
    end
end

--==================================================
-- SCAN VALUE OBJECTS
--==================================================

local function scanValues(lines)
    section(lines, "CLIENT-VISIBLE VALUE OBJECTS")

    local roots = {
        LocalPlayer:FindFirstChild("leaderstats"),
        LocalPlayer:FindFirstChildOfClass("Backpack"),
        LocalPlayer.Character,
        LocalPlayer:FindFirstChildOfClass("PlayerGui"),
    }

    local count = 0

    for _, root in ipairs(roots) do
        if root then
            for _, object in ipairs(root:GetDescendants()) do
                if object:IsA("ValueBase") then
                    count = count + 1

                    if count > CONFIG.MaxValues then
                        addLine(lines, "Value scan limit reached")
                        return
                    end

                    addLine(
                        lines,
                        object.ClassName
                        .. " | "
                        .. getFullName(object)
                        .. " = "
                        .. safeString(object.Value)
                    )
                end
            end
        end
    end

    if count == 0 then
        addLine(lines, "No ValueObjects found")
    end
end

--==================================================
-- SCAN NEARBY WORLD OBJECTS
--==================================================

local function scanWorld(lines)
    section(lines, "NEARBY WORKSPACE OBJECTS")

    local character = LocalPlayer.Character

    if not character then
        addLine(lines, "Character unavailable")
        return
    end

    local root = character:FindFirstChild("HumanoidRootPart")

    if not root then
        addLine(lines, "HumanoidRootPart unavailable")
        return
    end

    local descendants = Workspace:GetDescendants()
    local scanned = 0
    local found = 0

    for _, object in ipairs(descendants) do
        scanned = scanned + 1

        if scanned > CONFIG.MaxWorldScan then
            addLine(lines, "World scan limit reached")
            break
        end

        if object:IsA("BasePart") then
            local success, distance = pcall(function()
                return (object.Position - root.Position).Magnitude
            end)

            if success and distance <= CONFIG.WorldDistance then
                found = found + 1

                if found <= CONFIG.MaxWorldObjects then
                    addLine(
                        lines,
                        object.ClassName
                        .. " | "
                        .. getFullName(object)
                        .. " | Distance: "
                        .. math.floor(distance)
                    )
                end
            end
        end
    end

    addLine(lines, "Objects found: " .. found)
    addLine(lines, "Objects listed: " .. math.min(found, CONFIG.MaxWorldObjects))
end

--==================================================
-- BUILD REPORT
--==================================================

local CurrentReport = ""

local function buildReport()
    local lines = {}

    addLine(lines, "GROWBLOX SYSTEM ANALYZER")
    addLine(lines, "Version: " .. CONFIG.Version)
    addLine(lines, "Date: " .. os.date("%Y-%m-%d %H:%M:%S"))
    addLine(lines, "Player: " .. LocalPlayer.Name)

    scanPlayer(lines)
    scanBackpack(lines)
    scanCharacter(lines)
    scanGUI(lines)
    scanValues(lines)
    scanWorld(lines)

    section(lines, "END OF REPORT")

    addLine(lines, "This report contains client-visible information.")
    addLine(lines, "It does not represent the complete server architecture.")

    CurrentReport = table.concat(lines, "\n")

    return CurrentReport
end

--==================================================
-- UI CREATION
--==================================================

local Screen = Instance.new("ScreenGui")
Screen.Name = CONFIG.Name
Screen.ResetOnSpawn = false
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.Parent = UIParent

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(480, 420)
Main.Position = UDim2.new(0.5, -240, 0.5, -210)
Main.BackgroundColor3 = Color3.fromRGB(23, 25, 32)
Main.BorderSizePixel = 0
Main.Parent = Screen

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(65, 170, 135)
Stroke.Thickness = 1
Stroke.Parent = Main

--==================================================
-- TITLE
--==================================================

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -50, 0, 38)
Title.Position = UDim2.fromOffset(14, 5)
Title.BackgroundTransparency = 1
Title.Text = "GROWBLOX ANALYZER v1.0"
Title.TextColor3 = Color3.fromRGB(100, 230, 175)
Title.TextSize = 17
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(32, 30)
Close.Position = UDim2.new(1, -40, 0, 8)
Close.BackgroundColor3 = Color3.fromRGB(150, 55, 60)
Close.Text = "X"
Close.TextColor3 = Color3.new(1, 1, 1)
Close.TextSize = 14
Close.Font = Enum.Font.GothamBold
Close.Parent = Main

Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 6)

--==================================================
-- STATUS
--==================================================

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -28, 0, 25)
Status.Position = UDim2.fromOffset(14, 43)
Status.BackgroundTransparency = 1
Status.Text = "Status: Ready"
Status.TextColor3 = Color3.fromRGB(190, 195, 205)
Status.TextSize = 12
Status.Font = Enum.Font.Gotham
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Main

--==================================================
-- OUTPUT
--==================================================

local Output = Instance.new("TextBox")
Output.Name = "Report"
Output.Size = UDim2.new(1, -28, 1, -145)
Output.Position = UDim2.fromOffset(14, 73)
Output.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
Output.TextColor3 = Color3.fromRGB(220, 225, 235)
Output.TextSize = 11
Output.Font = Enum.Font.Code
Output.TextXAlignment = Enum.TextXAlignment.Left
Output.TextYAlignment = Enum.TextYAlignment.Top
Output.TextWrapped = false
Output.MultiLine = true
Output.ClearTextOnFocus = false
Output.TextEditable = true
Output.Text = "Press SCAN to inspect client-visible information."
Output.Parent = Main

local OutputCorner = Instance.new("UICorner")
OutputCorner.CornerRadius = UDim.new(0, 7)
OutputCorner.Parent = Output

local OutputPadding = Instance.new("UIPadding")
OutputPadding.PaddingTop = UDim.new(0, 8)
OutputPadding.PaddingLeft = UDim.new(0, 8)
OutputPadding.Parent = Output

--==================================================
-- BUTTON HELPER
--==================================================

local function createButton(name, text, x, width)
    local button = Instance.new("TextButton")

    button.Name = name
    button.Size = UDim2.fromOffset(width, 36)
    button.Position = UDim2.new(0, x, 1, -52)
    button.BackgroundColor3 = Color3.fromRGB(45, 115, 90)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.Parent = Main

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = button

    return button
end

local ScanButton = createButton("Scan", "SCAN", 14, 130)
local CopyButton = createButton("Copy", "COPY REPORT", 154, 160)
local ClearButton = createButton("Clear", "CLEAR", 324, 142)

--==================================================
-- BUTTON EVENTS
--==================================================

local scanning = false

ScanButton.MouseButton1Click:Connect(function()
    if scanning then
        return
    end

    scanning = true
    Status.Text = "Status: Scanning client..."
    ScanButton.Text = "SCANNING..."

    task.spawn(function()
        local success, result = pcall(buildReport)

        if success then
            Output.Text = result
            Status.Text = "Status: Scan completed successfully"
        else
            Status.Text = "Status: Scan error - " .. safeString(result)
        end

        ScanButton.Text = "SCAN"
        scanning = false
    end)
end)

CopyButton.MouseButton1Click:Connect(function()
    if CurrentReport == "" then
        Status.Text = "Status: Scan first"
        return
    end

    if typeof(setclipboard) == "function" then
        local success = pcall(setclipboard, CurrentReport)

        if success then
            Status.Text = "Status: Report copied!"
        else
            Status.Text = "Status: Clipboard failed"
        end
    else
        Output:CaptureFocus()
        Output.CursorPosition = 1
        Status.Text = "Status: Select and copy report manually"
    end
end)

ClearButton.MouseButton1Click:Connect(function()
    CurrentReport = ""
    Output.Text = ""
    Status.Text = "Status: Report cleared"
end)

Close.MouseButton1Click:Connect(function()
    Screen:Destroy()
end)

--==================================================
-- DRAG WINDOW
--==================================================

local UserInputService = game:GetService("UserInputService")

local dragging = false
local dragStart
local startPosition

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = false
    end
end)

--==================================================
-- READY
--==================================================

Status.Text = "Status: Ready - Read Only"

print("[GBA] GrowBlox Analyzer v1.0 loaded")
