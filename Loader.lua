
-- EggHub v0.0.1
-- Initial movement functionality test

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

local OriginalSpeed = Humanoid.WalkSpeed
local TargetSpeed = OriginalSpeed * 2

print("[EggHub] Loaded successfully")
print("[EggHub] Game ID:", game.PlaceId)
print("[EggHub] Original speed:", OriginalSpeed)

Humanoid.WalkSpeed = TargetSpeed

task.wait(2)

print("[EggHub] Current speed:", Humanoid.WalkSpeed)

if Humanoid.WalkSpeed == TargetSpeed then
    print("[EggHub] Speed modification retained")
else
    warn("[EggHub] Speed modification overridden")
end
