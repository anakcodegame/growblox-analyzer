
-- GROWSCAN MONITOR V2 | FULL CODE
-- Read-only UI inspection

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local guiParent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

pcall(function()
    local old = guiParent:FindFirstChild("GrowScanMonitorV2")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "GrowScanMonitorV2"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local function create(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local main = create("Frame",gui,{
    Size = UDim2.fromOffset(350,390),
    Position = UDim2.new(.5,-175,.5,-195),
    BackgroundColor3 = Color3.fromRGB(25,27,34),
    BorderSizePixel = 0
})
create("UICorner",main,{CornerRadius=UDim.new(0,9)})

local header = create("TextButton",main,{
    Size=UDim2.new(1,0,0,36),
    BackgroundColor3=Color3.fromRGB(43,49,62),
    Text="GROWSCAN MONITOR V2",
    TextColor3=Color3.new(1,1,1),
    Font=Enum.Font.GothamBold,
    TextSize=13
})

local output = create("TextBox",main,{
    Position=UDim2.fromOffset(8,43),
    Size=UDim2.new(1,-16,1,-96),
    BackgroundColor3=Color3.fromRGB(13,15,20),
    TextColor3=Color3.fromRGB(225,230,240),
    Text="Tekan FULL SCAN untuk membaca daftar.",
    Font=Enum.Font.Code,
    TextSize=11,
    TextXAlignment=Enum.TextXAlignment.Left,
    TextYAlignment=Enum.TextYAlignment.Top,
    TextWrapped=true,
    MultiLine=true,
    ClearTextOnFocus=false
})
create("UICorner",output,{CornerRadius=UDim.new(0,6)})
create("UIPadding",output,{
    PaddingLeft=UDim.new(0,6),
    PaddingRight=UDim.new(0,6),
    PaddingTop=UDim.new(0,6)
})

local function makeButton(label,x,w,color)
    return create("TextButton",main,{
        Position=UDim2.new(0,x,1,-43),
        Size=UDim2.fromOffset(w,34),
        BackgroundColor3=color,
        Text=label,
        TextColor3=Color3.new(1,1,1),
        Font=Enum.Font.GothamBold,
        TextSize=10
    })
end

local scanBtn=makeButton("FULL SCAN",8,105,Color3.fromRGB(30,120,85))
local copyBtn=makeButton("COPY",119,65,Color3.fromRGB(50,90,145))
local minBtn=makeButton("MIN",190,55,Color3.fromRGB(85,85,100))
local closeBtn=makeButton("CLOSE",251,91,Color3.fromRGB(145,55,55))

local mini=create("TextButton",gui,{
    Size=UDim2.fromOffset(170,34),
    Position=UDim2.new(.5,-85,0,60),
    BackgroundColor3=Color3.fromRGB(43,49,62),
    Text="GROWSCAN V2 | OPEN",
    TextColor3=Color3.new(1,1,1),
    Font=Enum.Font.GothamBold,
    TextSize=10,
    Visible=false
})
create("UICorner",mini,{CornerRadius=UDim.new(0,8)})

local function draggable(target,handle)
    local active=false
    local startPos,origin
    handle.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch
        or input.UserInputType==Enum.UserInputType.MouseButton1 then
            active=true
            startPos=input.Position
            origin=target.Position
            input.Changed:Connect(function()
                if input.UserInputState==Enum.UserInputState.End then
                    active=false
                end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if active and (
            input.UserInputType==Enum.UserInputType.Touch
            or input.UserInputType==Enum.UserInputType.MouseMovement
        ) then
            local delta=input.Position-startPos
            target.Position=UDim2.new(
                origin.X.Scale,origin.X.Offset+delta.X,
                origin.Y.Scale,origin.Y.Offset+delta.Y
            )
        end
    end)
end

draggable(main,header)
draggable(mini,mini)

local function safeProperty(obj,property)
    local ok,value=pcall(function()
        return obj[property]
    end)
    if ok then return tostring(value) end
    return "-"
end

local function inspectSection(panel,name,lines)
    table.insert(lines,"\n========== "..name.." ==========")

    local section=panel and panel:FindFirstChild(name)
    if not section then
        table.insert(lines,"Panel tidak ditemukan.")
        return
    end

    local list=section:FindFirstChild("List")
    if not list then
        table.insert(lines,"List tidak ditemukan.")
        return
    end

    local children=list:GetChildren()
    table.insert(lines,"Jumlah entri langsung: "..#children)
    table.insert(lines,"CanvasPosition: "..safeProperty(list,"CanvasPosition"))
    table.insert(lines,"CanvasSize: "..safeProperty(list,"CanvasSize"))

    if #children==0 then
        table.insert(lines,"LIST KOSONG pada saat scan.")
    end

    for i,obj in ipairs(children) do
        local visible="-"
        local order="-"

        if obj:IsA("GuiObject") then
            visible=tostring(obj.Visible)
            order=tostring(obj.LayoutOrder)
        end

        table.insert(lines,string.format(
            "\n[%d] %s | %s | Visible=%s | Order=%s",
            i,obj.Name,obj.ClassName,visible,order
        ))

        if obj:IsA("TextLabel") or obj:IsA("TextButton")
        or obj:IsA("TextBox") then
            table.insert(lines,"Text: "..obj.Text)
        end

        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            table.insert(lines,"Image: "..obj.Image)
        end

        for _,sub in ipairs(obj:GetDescendants()) do
            local detail="  - "..sub.Name.." ["..sub.ClassName.."]"
            if sub:IsA("TextLabel") or sub:IsA("TextButton")
            or sub:IsA("TextBox") then
                detail=detail.." Text="..sub.Text
            elseif sub:IsA("ImageLabel") or sub:IsA("ImageButton") then
                detail=detail.." Image="..sub.Image
            end
            table.insert(lines,detail)
        end
    end
end

local busy=false

local function fullScan()
    if busy then return end
    busy=true
    scanBtn.Text="SCANNING..."

    local ok,result=pcall(function()
        local lines={"GROWSCAN MONITOR V2 REPORT"}
        table.insert(lines,"Time: "..os.date("%H:%M:%S"))

        local pg=player:FindFirstChild("PlayerGui")
        local menu=pg and menu or nil
        if pg then menu=pg:FindFirstChild("MenuGui") end

        local gs=menu and menu:FindFirstChild("GrowScan")
        local area=gs and gs:FindFirstChild("Area")
        local panel=area and area:FindFirstChild("Panel")

        if not panel then
            table.insert(lines,"ERROR: GrowScan Panel tidak ditemukan.")
        else
            inspectSection(panel,"WorldBlocks",lines)
            inspectSection(panel,"FloatingItems",lines)
        end

        return table.concat(lines,"\n")
    end)

    if ok then
        output.Text=result
    else
        output.Text="SCAN ERROR:\n"..tostring(result)
    end

    scanBtn.Text="FULL SCAN"
    busy=false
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

fullScan()
