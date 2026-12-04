local EggDetector = {}

local RunService = game:GetService("RunService")

local RarityRank = {
    Common = 1,
    Uncommon = 2,
    Rare = 3,
    Epic = 4,
    Legendary = 5,
    Mythic = 6,
    Cosmic = 7,
    Secret = 8,
    Eternal = 9
}

function EggDetector.Scan(origin)

    if not RunService:IsStudio() then
        return {}
    end

    local folder = workspace:FindFirstChild("TestEggs")
    local results = {}

    if not folder then
        return results
    end

    for _, egg in ipairs(folder:GetChildren()) do
        if egg:IsA("BasePart") then

            local rarity = egg:GetAttribute("Rarity")
                or "Common"

            local weight = tonumber(
                egg:GetAttribute("Weight")
            ) or 0

            table.insert(results, {
                Object = egg,
                Name = egg.Name,
                Rarity = rarity,
                RarityRank = RarityRank[rarity] or 0,
                Weight = weight,
                Distance = (egg.Position - origin).Magnitude
            })
        end
    end

    return results
end

function EggDetector.Select(origin, priority)

    local eggs = EggDetector.Scan(origin)

    table.sort(eggs, function(a, b)

        if priority == "Highest KG" then
            return a.Weight > b.Weight

        elseif priority == "Nearest Egg" then
            return a.Distance < b.Distance

        else
            if a.RarityRank == b.RarityRank then
                return a.Weight > b.Weight
            end

            return a.RarityRank > b.RarityRank
        end
    end)

    return eggs[1]
end

return EggDetector
