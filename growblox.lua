-- GROWBLOX CHAT V7 INSPECTOR
local p = game:GetService("Players").LocalPlayer
local chat = p.PlayerGui:WaitForChild("ChatGui")
local hud = chat:WaitForChild("HUD")
local console = hud:WaitForChild("ConsoleClip")

local function scan(obj)
    print("\n--- " .. obj:GetFullName() .. " ---")

    for _, v in ipairs(obj:GetDescendants()) do
        if v:IsA("TextBox")
        or v:IsA("GuiButton")
        or v:IsA("LocalScript")
        or v:IsA("ModuleScript") then

            local txt = ""
            if v:IsA("TextBox") or v:IsA("GuiButton") then
                txt = v.Text
            end

            print(
                v.ClassName,
                v:GetFullName(),
                "Text:", txt,
                "Visible:", v.Visible
            )
        end
    end
end

scan(hud)