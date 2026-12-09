
-- GrowScan List Inspector | read-only
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local old = parent:FindFirstChild("GrowListInspector")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "GrowListInspector"
gui.ResetOnSpawn = false
gui.Parent = parent

local win = Instance.new("Frame")
win.Size = UDim2.fromOffset(330, 340)
win.Position = UDim2.new(.5, -165, .5, -170)
win.BackgroundColor3 = Color3.fromRGB(25,27,33)
win.Parent = gui
Instance.new("UICorner", win).CornerRadius = UDim.new(0,8)

local head = Instance.new("TextButton")
head.Size = UDim2.new(1,0,0,34)
head.Text = "GROWSCAN LIST INSPECTOR"
head.TextColor3 = Color3.new(1,1,1)
head.BackgroundColor3 = Color3.fromRGB(45,50,62)
head.Parent = win

local out = Instance.new("TextBox")
out.Position = UDim2.fromOffset(7,40)
out.Size = UDim2.new(1,-14,1,-86)
out.BackgroundColor3 = Color3.fromRGB(14,16,21)
out.TextColor3 = Color3.fromRGB(220,225,235)
out.Text = "Tekan INSPECT"
out.TextSize = 10
out.Font = Enum.Font.Code
out.TextXAlignment = Enum.TextXAlignment.Left
out.TextYAlignment = Enum.TextYAlignment.Top
out.TextWrapped = true
out.MultiLine = true
out.ClearTextOnFocus = false
out.Parent = win

local function btn(label,x,w)
    local b = Instance.new("TextButton")
    b.Position = UDim2.new(0,x,1,-39)
    b.Size = UDim2.fromOffset(w,31)
    b.Text = label
    b.TextSize = 10
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(55,85,125)
    b.Parent = win
    return b
end

local inspect = btn("INSPECT",7,82)
local copy = btn("COPY",94,65)
local minimize = btn("MIN",164,55)
local close = btn("CLOSE",224,98)

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(160,30)
mini.Position = UDim2.new(.5,-80,0,60)
mini.Text = "GROW LIST | OPEN"
mini.Visible = false
mini.Parent = gui

local function drag(obj,handle)
    local active,start,origin
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then
            active=true
            start=i.Position
            origin=obj.Position
            i.Changed:Connect(function()
                if i.UserInputState==Enum.UserInputState.End then
                    active=false
                end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if active and (i.UserInputType==Enum.UserInputType.Touch
        or i.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=i.Position-start
            obj.Position=UDim2.new(origin.X.Scale,origin.X.Offset+d.X,
                origin.Y.Scale,origin.Y.Offset+d.Y)
        end
    end)
end
drag(win,head)
drag(mini,mini)

local function inspectList(name, lines)
    local pg=player:FindFirstChild("PlayerGui")
    local menu=pg and pg:FindFirstChild("MenuGui")
    local gs=menu and menu:FindFirstChild("GrowScan")
    local area=gs and gs:FindFirstChild("Area")
    local panel=area and area:FindFirstChild("Panel")
    local section=panel and panel:FindFirstChild(name)
    local list=section and section:FindFirstChild("List")

    table.insert(lines,"\n=== "..name..".List ===")
    if not list then
        table.insert(lines,"List tidak ditemukan")
        return
    end

    local children=list:GetChildren()
    table.insert(lines,"Direct children: "..#children)
    for index,obj in ipairs(children) do
        local s=string.format(
            "%d | %s | %s | Visible=%s | LayoutOrder=%s",
            index,obj.Name,obj.ClassName,
            tostring(obj.Visible),
            tostring(obj.LayoutOrder)
        )
        if obj:IsA("TextLabel") or obj:IsA("TextButton")
        or obj:IsA("TextBox") then
            s=s.." | Text="..obj.Text:sub(1,120)
        end
        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            s=s.." | Image="..obj.Image
        end
        table.insert(lines,s)
        for _,child in ipairs(obj:GetChildren()) do
            local t="   -> "..child.Name.." ["..child.ClassName.."]"
            if child:IsA("TextLabel") or child:IsA("TextButton") then
                t=t.." Text="..child.Text:sub(1,100)
            end
            table.insert(lines,t)
        end
    end
end

inspect.MouseButton1Click:Connect(function()
    local lines={"GROWSCAN LIST INSPECTION"}
    inspectList("WorldBlocks",lines)
    inspectList("FloatingItems",lines)
    out.Text=table.concat(lines,"\n")
end)

copy.MouseButton1Click:Connect(function()
    if setclipboard then pcall(setclipboard,out.Text) end
end)

minimize.MouseButton1Click:Connect(function()
    win.Visible=false
    mini.Visible=true
end)
mini.MouseButton1Click:Connect(function()
    mini.Visible=false
    win.Visible=true
end)
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)
