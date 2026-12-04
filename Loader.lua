-- EggHub v0.2.0
-- Diagnostics and Configuration System

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Load modules
local BASE =
    "https://raw.githubusercontent.com/haroldjohnignacio-bit/EggHub/main/"

local function loadModule(name)
    return loadstring(game:HttpGet(BASE .. name))()
end

local Defaults = loadModule("Config.lua")
local Manager = loadModule("ConfigManager.lua")
local UI = loadModule("UI.lua")

local Config = Manager.Reset(Defaults)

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
Menu.Size = UDim2.fromOffset(290, 240)
Menu.Position = UDim2.fromScale(0.5, 0.5)
Menu.AnchorPoint = Vector2.new(0.5, 0.5)
Menu.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Menu.Visible = false
Menu.Parent = GUI

round(Menu, 14)

local function label(parent, text, x, y, w, h, size)
    local L = Instance.new("TextLabel")
    L.Text = text
    L.Position = UDim2.fromOffset(x, y)
    L.Size = UDim2.fromOffset(w, h)
    L.BackgroundTransparency = 1
    L.TextColor3 = Color3.fromRGB(235, 235, 245)
    L.TextSize = size
    L.Font = Enum.Font.GothamMedium
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.Parent = parent

    return L
end

label(Menu, "EGGHUB", 15, 10, 200, 30, 23)
label(Menu, "v0.2.0", 15, 40, 250, 20, 12)

-- Close button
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

-- Diagnostics panel
local Diagnostics = Instance.new("Frame")
Diagnostics.Size = UDim2.new(1, 0, 0, 135)
Diagnostics.Position = UDim2.fromOffset(0, 105)
Diagnostics.BackgroundTransparency = 1
Diagnostics.Parent = Menu

local Status = label(
    Diagnostics,
    "Status: Loaded",
    15, 5, 260, 25, 15
)

Status.TextColor3 = Color3.fromRGB(100, 220, 150)

local Speed = label(
    Diagnostics,
    "WalkSpeed: --",
    15, 35, 260, 25, 15
)

local Jump = label(
    Diagnostics,
    "JumpPower: --",
    15, 65, 260, 25, 15
)

label(
    Diagnostics,
    "Live player statistics",
    15, 100, 260, 20, 12
)

-- Apply configuration
local function applyConfig(newConfig)
    Config = Manager.Reset(newConfig)

    Menu.BackgroundTransparency = math.clamp(
        Config["Background Transparency"],
        0,
        1
    )
end

-- Configuration panel
local ConfigPanel = UI.Create(
    Menu,
    Defaults,
    Manager,
    applyConfig
)

ConfigPanel.Position = UDim2.fromOffset(0, 105)
ConfigPanel.Visible = false

applyConfig(Config)

-- Tab buttons
local function tabButton(text, x)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(125, 32)
    button.Position = UDim2.fromOffset(x, 65)
    button.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextSize = 13
    button.Font = Enum.Font.GothamBold
    button.Parent = Menu

    round(button, 8)

    return button
end

local DiagnosticTab = tabButton("Diagnostics", 15)
local ConfigTab = tabButton("Config", 150)

local function selectTab(name)
    local isConfig = name == "Config"

    Diagnostics.Visible = not isConfig
    ConfigPanel.Visible = isConfig

    Menu.Size = UDim2.fromOffset(
        290,
        isConfig and 415 or 240
    )

    local selected = Color3.fromRGB(115, 85, 220)
    local normal = Color3.fromRGB(55, 55, 75)

    DiagnosticTab.BackgroundColor3 =
        isConfig and normal or selected

    ConfigTab.BackgroundColor3 =
        isConfig and selected or normal
end

DiagnosticTab.Activated:Connect(function()
    selectTab("Diagnostics")
end)

ConfigTab.Activated:Connect(function()
    selectTab("Config")
end)

selectTab("Diagnostics")

-- Floating icon dragging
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

-- Keyboard shortcut
local keyConnection = UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode.Name == Config["Keybind Open/Close UI"] then
        Menu.Visible = not Menu.Visible
    end
end)

-- Cleanup
GUI.Destroying:Connect(function()
    moveConnection:Disconnect()
    endConnection:Disconnect()
    keyConnection:Disconnect()
end)

-- Live statistics
task.spawn(function()
    while GUI.Parent do

        local scanner = Config["Stat Scanner"]

        if scanner["Enabled"] then

            Status.Text = "Status: Loaded"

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

        else
            Status.Text = "Status: Scanner disabled"
            Speed.Text = "WalkSpeed: --"
            Jump.Text = "JumpPower: --"
        end

        task.wait(math.clamp(
            scanner["Refresh Interval"],
            0.25,
            60
        ))
    end
end)

print("[EggHub] v0.2.0 loaded successfully")
