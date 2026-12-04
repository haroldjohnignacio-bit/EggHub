-- EggHub v0.3.0
-- Studio Gameplay Integration

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not RunService:IsStudio() then
    warn("[EggHub] Studio test only")
    return
end

local Movement = require(
    ReplicatedStorage:WaitForChild("Movement")
)

local EggDetector = require(
    ReplicatedStorage:WaitForChild("EggDetector")
)

local EggCollector = require(
    ReplicatedStorage:WaitForChild("EggCollector")
)

task.wait(3)

local success, message = EggCollector.Start(
    Movement,
    EggDetector,
    "Best Rarity"
)

if success then
    print("[EggHub] SUCCESS:", message)
else
    warn("[EggHub] FAILED:", message)
end
