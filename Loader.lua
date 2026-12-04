
-- EggHub v0.1.0
-- Floating GUI and live statistics

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Remove previous GUI
local old = PlayerGui:FindFirstChild("EggHub")
if old then
    old:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "EggHub"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 100
GUI.Parent = PlayerGui

local function round(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = object
end

-- Floating icon
local Icon = Instance.new("TextButton")
Icon.Size = UDim2.fromOffset(55, 55)
Icon.Position = UDim2.new(0, 20, 0.4, 0)
Icon.BackgroundColor3 = Color3.fromRGB(115, 85, 220)
Icon.Text = "🥚"
Icon.TextSize = 30
Icon.TextColor3 = Color3.new(1, 1, 1)
Icon.Parent = GUI
round(Icon, 28)

-- Main menu
local Menu = Instance.new("Frame")
Menu.Size = UDim2.fromOffset(290, 200)
Menu.Position = UDim2.fromScale(0.5, 0.5)
Menu.AnchorPoint = Vector2.new(0.5, 0.5)
Menu.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Menu.Visible = false
Menu.Parent = GUI
round(Menu, 14)

local function label(text, x, y, w, h, size)
    local L = Instance.new("TextLabel")
    L.Text = text
    L.Position = UDim2.fromOffset(x, y)
    L.Size = UDim2.fromOffset(w, h)
    L.BackgroundTransparency = 1
    L.TextColor3 = Color3.fromRGB(235, 235, 245)
    L.TextSize = size
    L.Font = Enum.Font.GothamMedium
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.Parent = Menu
    return L
end

label("EGGHUB", 15, 10, 200, 30, 23)
label("v0.1.0 | Diagnostics", 15, 42, 250, 20, 12)

local Status = label("Status: Loaded", 15, 80, 260, 25, 15)
Status.TextColor3 = Color3.fromRGB(100, 220, 150)

local Speed = label("WalkSpeed: --", 15, 110, 260, 25, 15)
local Jump = label("JumpPower: --", 15, 140, 260, 25, 15)

label("Live player statistics", 15, 172, 260, 20, 12)

-- Minimize button
local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(32, 32)
Close.Position = UDim2.new(1, -42, 0, 10)
Close.Text = "X"
Close.TextSize = 15
Close.TextColor3 = Color3.new(1, 1, 1)
Close.BackgroundColor3 = Color3.fromRGB(65, 65, 80)
Close.Parent = Menu
round(Close, 8)

Close.Activated:Connect(function()
    Menu.Visible = false
end)

-- Touch and mouse dragging
local activeInput
local startPoint
local startPosition
local moved = false

Icon.InputBegan:Connect(function(input)
    if activeInput then return end

    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        activeInput = input
        startPoint = input.Position
        startPosition = Icon.Position
        moved = false
    end
end)

local moveConnection = UIS.InputChanged:Connect(function(input)
    if not activeInput then return end

    local touch = input == activeInput
    local mouse = activeInput.UserInputType
        == Enum.UserInputType.MouseButton1
        and input.UserInputType
        == Enum.UserInputType.MouseMovement

    if touch or mouse then
        local delta = input.Position - startPoint

        if delta.Magnitude > 8 then
            moved = true
        end

        if moved then
            Icon.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end
end)

local endConnection = UIS.InputEnded:Connect(function(input)
    if input == activeInput then
        activeInput = nil

        if not moved then
            Menu.Visible = not Menu.Visible
        end
    end
end)

GUI.Destroying:Connect(function()
    moveConnection:Disconnect()
    endConnection:Disconnect()
end)

-- Live statistics
task.spawn(function()
    while GUI.Parent do
        local character = Player.Character
        local humanoid = character
            and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            Speed.Text = "WalkSpeed: " .. humanoid.WalkSpeed
            Jump.Text = "JumpPower: " .. humanoid.JumpPower
        else
            Speed.Text = "WalkSpeed: --"
            Jump.Text = "JumpPower: --"
        end

        task.wait(0.5)
    end
end)

print("[EggHub] GUI loaded successfully")
