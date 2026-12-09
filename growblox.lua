-- GROWBLOX CHAT EVENT INSPECTOR
local P = game:GetService("Players").LocalPlayer
local PG = P:WaitForChild("PlayerGui")
local UIS = game:GetService("UserInputService")

local old = PG:FindFirstChild("ChatEventInspector")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "ChatEventInspector"
gui.ResetOnSpawn = false
gui.Parent = PG

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(290, 190)
main.Position = UDim2.new(.5, -145, .5, -95)
main.BackgroundColor3 = Color3.fromRGB(28,28,36)
main.Active = true
main.Parent = gui

local function button(parent, text, size, pos)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.Text = text
    b.TextSize = 12
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(55,60,75)
    b.Parent = parent
    return b
end

local top = Instance.new("Frame")
top.Size = UDim2.new(1,0,0,25)
top.BackgroundColor3 = Color3.fromRGB(42,46,58)
top.Active = true
top.Parent = main

local name = Instance.new("TextLabel")
name.Size = UDim2.new(1,-60,1,0)
name.BackgroundTransparency = 1
name.Text = "CHAT EVENT INSPECTOR"
name.TextColor3 = Color3.new(1,1,1)
name.TextSize = 11
name.Parent = top

local miniBtn = button(top,"_",UDim2.fromOffset(25,23),UDim2.new(1,-52,0,1))
local closeBtn = button(top,"X",UDim2.fromOffset(25,23),UDim2.new(1,-26,0,1))
local scanBtn = button(main,"FULL SCAN",UDim2.new(1,-10,0,27),UDim2.fromOffset(5,30))

local out = Instance.new("TextBox")
out.Position = UDim2.fromOffset(5,62)
out.Size = UDim2.new(1,-10,1,-96)
out.BackgroundColor3 = Color3.fromRGB(12,14,19)
out.TextColor3 = Color3.fromRGB(210,235,210)
out.Font = Enum.Font.Code
out.TextSize = 10
out.TextXAlignment = Enum.TextXAlignment.Left
out.TextYAlignment = Enum.TextYAlignment.Top
out.TextWrapped = false
out.MultiLine = true
out.ClearTextOnFocus = false
out.TextEditable = true
out.Text = "Tekan FULL SCAN"
out.Parent = main

local copyBtn = button(main,"COPY",UDim2.new(1,-10,0,25),UDim2.new(0,5,1,-29))

local function drag(handle,target)
    local moving, start, origin
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            moving, start, origin = true, i.Position, target.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if moving and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position-start
            target.Position = UDim2.new(origin.X.Scale,origin.X.Offset+d.X,
                origin.Y.Scale,origin.Y.Offset+d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then moving = false end
    end)
end
drag(top,main)

local mini = Instance.new("Frame")
mini.Size = UDim2.fromOffset(135,26)
mini.BackgroundColor3 = Color3.fromRGB(42,46,58)
mini.Active = true
mini.Visible = false
mini.Parent = gui

local restore = button(mini,"CHAT SCAN  +",UDim2.fromScale(1,1),UDim2.fromOffset(0,0))
drag(mini,mini)

restore.MouseButton1Click:Connect(function()
    main.Position = mini.Position
    mini.Visible = false
    main.Visible = true
end)

miniBtn.MouseButton1Click:Connect(function()
    mini.Position = main.Position
    main.Visible = false
    mini.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then setclipboard(out.Text) end
end)

scanBtn.MouseButton1Click:Connect(function()
    local result = {"=== CHAT UI EVENT INSPECTION ==="}
    local chat = PG:FindFirstChild("ChatGui")
    if not chat then
        table.insert(result,"ChatGui tidak ditemukan")
    else
        local paths = {
            "HUD.ConsoleClip.Bar.Field.Input",
            "HUD.ChatButton",
            "HUD.ConsoleClip.Tabs.Filter"
        }

        for _,path in ipairs(paths) do
            local obj = chat
            for part in string.gmatch(path,"[^%.]+") do
                obj = obj and obj:FindFirstChild(part)
            end

            table.insert(result,"\n--- "..path.." ---")
            if not obj then
                table.insert(result,"Tidak ditemukan")
            else
                table.insert(result,obj.ClassName.." | "..obj:GetFullName())
                if obj:IsA("TextBox") then
                    table.insert(result,"Text: "..obj.Text)
                    table.insert(result,"Focused: "..tostring(obj:IsFocused()))
                end
                for _,child in ipairs(obj:GetDescendants()) do
                    table.insert(result,child.ClassName.." | "..child:GetFullName())
                end
            end
        end
    end

    table.insert(result,"\n=== END ===")
    out.Text = table.concat(result,"\n")
end)