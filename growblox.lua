
-- GROWBLOX CHAT UI SCANNER
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local roots = {
    player:FindFirstChildOfClass("PlayerGui"),
    game:GetService("CoreGui")
}

local found = {}

for _, root in ipairs(roots) do
    if root then
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("TextBox") then
                table.insert(found, obj)
            end
        end
    end
end

print("===== GROWBLOX CHAT SCAN =====")
print("Total TextBox:", #found)

for i, obj in ipairs(found) do
    print(
        "[" .. i .. "]",
        "Path:", obj:GetFullName(),
        "| Name:", obj.Name,
        "| Placeholder:", obj.PlaceholderText,
        "| Visible:", obj.Visible,
        "| Size:", obj.AbsoluteSize
    )
end

print("===== SCAN SELESAI =====")
