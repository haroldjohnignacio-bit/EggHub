local Movement = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

function Movement.WalkTo(target, offset)

    if not RunService:IsStudio() then
        return false, "Studio test only"
    end

    local player = Players.LocalPlayer
    local character = player.Character

    if not character then
        return false, "Character not found"
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root then
        return false, "Character not ready"
    end

    if not target or not target:IsA("BasePart") then
        return false, "Invalid target"
    end

    offset = offset or 5

    local direction = Vector3.new(
        root.Position.X - target.Position.X,
        0,
        root.Position.Z - target.Position.Z
    )

    if direction.Magnitude < 0.01 then
        direction = Vector3.new(1, 0, 0)
    end

    local destination = target.Position
        + direction.Unit * offset

    humanoid:MoveTo(destination)

    local reached = humanoid.MoveToFinished:Wait()

    if reached then
        return true, "Target reached"
    end

    return false, "Movement failed"
end

return Movement
