
-- GROWSCAN CONTROL INSPECTOR V3
-- Passive UI inspection + panel change monitor

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local guiParent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

pcall(function()
    local old = guiParent:FindFirstChild("GrowScanInspectorV3")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "GrowScanInspectorV3"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local function make(class,parent,props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end

local main=make("Frame",gui,{
    Size=UDim2.fromOffset(355,400),
    Position=UDim2.new(.5,-177,.5,-200),
    BackgroundColor3=Color3.fromRGB(25,27,34),
    BorderSizePixel=0
})
make("UICorner",main,{CornerRadius=UDim.new(0,9)})

local header=make("TextButton",main,{
    Size=UDim2.new(1,0,0,36),
    BackgroundColor3=Color3.fromRGB(43,49,62),
    Text="GROWSCAN CONTROL INSPECTOR V3",
    TextColor3=Color3.new(1,1,1),
    Font=Enum.Font.GothamBold,
    TextSize=11
})

local output=make("TextBox",main,{
    Position=UDim2.fromOffset(8,43),
    Size=UDim2.new(1,-16,1,-96),
    BackgroundColor3=Color3.fromRGB(13,15,20),
    TextColor3=Color3.fromRGB(225,230,240),
    Text="Tekan FULL SCAN.",
    Font=Enum.Font.Code,
    TextSize=10,
    TextXAlignment=Enum.TextXAlignment.Left,
    TextYAlignment=Enum.TextYAlignment.Top,
    TextWrapped=true,
    MultiLine=true,
    ClearTextOnFocus=false
})
make("UICorner",output,{CornerRadius=UDim.new(0,6)})
make("UIPadding",output,{
    PaddingLeft=UDim.new(0,6),
    PaddingTop=UDim.new(0,6)
})

local function btn(label,x,w,color)
    return make("TextButton",main,{
        Position=UDim2.new(0,x,1,-43),
        Size=UDim2.fromOffset(w,34),
        BackgroundColor3=color,
        Text=label,
        TextColor3=Color3.new(1,1,1),
        Font=Enum.Font.GothamBold,
        TextSize=10
    })
end

local scanBtn=btn("FULL SCAN",8,105,Color3.fromRGB(30,120,85))
local copyBtn=btn("COPY",119,65,Color3.fromRGB(50,90,145))
local minBtn=btn("MIN",190,55,Color3.fromRGB(85,85,100))
local closeBtn=btn("CLOSE",251,96,Color3.fromRGB(145,55,55))

local mini=make("TextButton",gui,{
    Size=UDim2.fromOffset(170,34),
    Position=UDim2.new(.5,-85,0,60),
    BackgroundColor3=Color3.fromRGB(43,49,62),
    Text="GROWSCAN V3 | OPEN",
    TextColor3=Color3.new(1,1,1),
    Font=Enum.Font.GothamBold,
    TextSize=10,
    Visible=false
})

local function drag(target,handle)
    local active,start,origin
    handle.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch
        or input.UserInputType==Enum.UserInputType.MouseButton1 then
            active=true
            start=input.Position
            origin=target.Position
            input.Changed:Connect(function()
                if input.UserInputState==Enum.UserInputState.End then
                    active=false
                end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if active and (input.UserInputType==Enum.UserInputType.Touch
        or input.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=input.Position-start
            target.Position=UDim2.new(
                origin.X.Scale,origin.X.Offset+d.X,
                origin.Y.Scale,origin.Y.Offset+d.Y
            )
        end
    end)
end

drag(main,header)
drag(mini,mini)

local function safe(obj,prop)
    local ok,v=pcall(function() return obj[prop] end)
    if ok then return tostring(v) end
    return "-"
end

local function describe(obj,lines,depth)
    local prefix=string.rep(" ",depth)
    local s=prefix..obj.Name.." ["..obj.ClassName.."]"

    if obj:IsA("GuiObject") then
        s=s.." Visible="..tostring(obj.Visible)
        s=s.." Active="..tostring(obj.Active)
        s=s.." Position="..safe(obj,"Position")
        s=s.." Size="..safe(obj,"Size")
    end

    if obj:IsA("TextButton") or obj:IsA("TextLabel")
    or obj:IsA("TextBox") then
        s=s.." Text='"..obj.Text:sub(1,100).."'"
    end

    if obj:IsA("ImageButton") or obj:IsA("ImageLabel") then
        s=s.." Image="..obj.Image
    end

    if obj:IsA("ScrollingFrame") then
        s=s.." CanvasSize="..safe(obj,"CanvasSize")
    end

    table.insert(lines,s)

    local ok,attributes=pcall(function()
        return obj:GetAttributes()
    end)

    if ok then
        for key,value in pairs(attributes) do
            table.insert(lines,prefix.."  Attribute "..key.." = "..tostring(value))
        end
    end
end

local function fullScan()
    scanBtn.Text="SCANNING..."
    local ok,result=pcall(function()
        local lines={"GROWSCAN CONTROL INSPECTOR V3"}
        table.insert(lines,"Time: "..os.date("%H:%M:%S"))

        local pg=player:FindFirstChild("PlayerGui")
        local menu=pg and pg:FindFirstChild("MenuGui")
        local gs=menu and menu:FindFirstChild("GrowScan")

        if not gs then
            table.insert(lines,"GrowScan tidak ditemukan.")
            return table.concat(lines,"\n")
        end

        table.insert(lines,"\n===== GROWSCAN TREE =====")
        describe(gs,lines,0)

        for _,obj in ipairs(gs:GetDescendants()) do
            if obj:IsA("GuiButton") or obj:IsA("TextBox")
            or obj:IsA("ScrollingFrame") then
                describe(obj,lines,1)
            end
        end

        for _,name in ipairs({"WorldBlocks","FloatingItems"}) do
            local section=gs:FindFirstChild("Area")
            section=section and section:FindFirstChild("Panel")
            section=section and section:FindFirstChild(name)
            local list=section and section:FindFirstChild("List")

            table.insert(lines,"\n===== "..name.." LIST =====")
            if list then
                local children=list:GetChildren()
                table.insert(lines,"Children: "..#children)
                for _,child in ipairs(children) do
                    describe(child,lines,1)
                end
            else
                table.insert(lines,"List tidak ditemukan.")
            end
        end

        return table.concat(lines,"\n")
    end)

    output.Text=ok and result or ("ERROR:\n"..tostring(result))
    scanBtn.Text="FULL SCAN"
end

scanBtn.Activated:Connect(fullScan)

copyBtn.Activated:Connect(function()
    if setclipboard then
        local ok=pcall(setclipboard,output.Text)
        copyBtn.Text=ok and "COPIED!" or "FAILED"
    else
        copyBtn.Text="NO CLIP"
    end
    task.delay(1.5,function()
        if copyBtn.Parent then copyBtn.Text="COPY" end
    end)
end)

minBtn.Activated:Connect(function()
    main.Visible=false
    mini.Visible=true
end)

mini.Activated:Connect(function()
    mini.Visible=false
    main.Visible=true
end)

closeBtn.Activated:Connect(function()
    gui:Destroy()
end)

-- Monitor perubahan daftar tanpa memicu aksi game
local connections={}
local function watchList(name)
    local pg=player:FindFirstChild("PlayerGui")
    local menu=pg and pg:FindFirstChild("MenuGui")
    local gs=menu and menu:FindFirstChild("GrowScan")
    local area=gs and gs:FindFirstChild("Area")
    local panel=area and area:FindFirstChild("Panel")
    local section=panel and panel:FindFirstChild(name)
    local list=section and section:FindFirstChild("List")

    if list then
        table.insert(connections,list.ChildAdded:Connect(function(obj)
            output.Text=output.Text.."\n[NEW "..name.."] "..obj.Name.." "..obj.ClassName
        end))
        table.insert(connections,list.ChildRemoved:Connect(function(obj)
            output.Text=output.Text.."\n[REMOVED "..name.."] "..obj.Name
        end))
    end
end

watchList("WorldBlocks")
watchList("FloatingItems")
fullScan()
