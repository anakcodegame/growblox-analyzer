
local function scanGame()
    local lines = {}
    local counts = {}
    local total = 0
    local matched = 0
    local errors = 0
    local LIMIT = 5000

    local keywords = {
        "block","tile","place","break","destroy","mine",
        "collect","drop","pickup","loot","inventory","item",
        "backpack","hotbar","slot","world","grid","remote",
        "plant","seed","harvest","farm","build","tool",
        "interact","action","prompt"
    }

    local function add(s)
        if #lines < LIMIT then
            lines[#lines+1] = tostring(s)
        end
    end

    local function relevant(name)
        name = string.lower(name)
        for _, word in ipairs(keywords) do
            if string.find(name, word, 1, true) then
                return true
            end
        end
        return false
    end

    add("=== GROWBLOX INSPECTION ===")
    add("Player: "..player.Name)
    add("")

    status.Text = "Getting client objects..."

    local ok, objects = pcall(function()
        return game:GetDescendants()
    end)

    if not ok then
        return "ERROR getting descendants: "..tostring(objects)
    end

    total = #objects
    add("Total accessible objects: "..total)
    add("")
    add("=== MATCHES ===")

    for i, obj in ipairs(objects) do
        local success = pcall(function()
            local class = obj.ClassName
            counts[class] = (counts[class] or 0) + 1

            local path = obj:GetFullName()

            if class == "RemoteEvent"
            or class == "RemoteFunction"
            or class == "UnreliableRemoteEvent"
            or class == "BindableEvent"
            or class == "BindableFunction"
            or class == "Tool"
            or class == "ProximityPrompt"
            or class == "ClickDetector"
            or class == "LocalScript"
            or class == "ModuleScript"
            or relevant(obj.Name) then

                matched = matched + 1
                if #lines < LIMIT then
                    add("["..class.."] "..path)
                end
            end
        end)

        if not success then
            errors = errors + 1
        end

        -- Yield regularly so the executor UI does not freeze.
        if i % 100 == 0 then
            status.Text = "Scanning "..i.." / "..total
            task.wait()
        end
    end

    add("")
    add("=== CLASS COUNTS ===")

    for class, amount in pairs(counts) do
        add(class..": "..amount)
    end

    add("")
    add("=== SUMMARY ===")
    add("Objects: "..total)
    add("Matches: "..matched)
    add("Errors: "..errors)
    add("Output limit: "..LIMIT.." lines")
    add("Server-only scripts are not visible to this client scan.")
    add("=== END ===")

    return table.concat(lines, "\n")
end
