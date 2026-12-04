local EggCollector = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

function EggCollector.Start(Movement, EggDetector, priority)

    if not RunService:IsStudio() then
        return false, "Studio test only"
    end

    local player = Players.LocalPlayer
    local character = player.Character

    if not character then
        return false, "Character not ready"
    end

    local root = character:FindFirstChild("HumanoidRootPart")

    if not root then
        return false, "Root part not found"
    end

    local base = workspace:FindFirstChildWhichIsA("SpawnLocation")

    if not base then
        return false, "Base not found"
    end

    local target = EggDetector.Select(
        root.Position,
        priority or "Best Rarity"
    )

    if not target then
        return false, "No eggs found"
    end

    local egg = target.Object

    print("[EggHub] Target:", target.Name)

    local reached, message = Movement.WalkTo(egg, 5)

    if not reached then
        return false, message
    end

    print("[EggHub] Waiting for manual pickup")

    local weld = egg:WaitForChild("WeldConstraint", 30)

    if not weld or weld.Part0 ~= root then
        return false, "Pickup not confirmed"
    end

    print("[EggHub] Returning to base")

    local returned, reason = Movement.WalkTo(base, 4)

    if not returned then
        return false, reason
    end

    return true, "Ready for manual delivery"
end

return EggCollector
