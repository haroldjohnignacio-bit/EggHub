local UI = {}

function UI.Create(parent, defaults, manager, onChanged)

    local config = manager.Reset(defaults)

    local frame = Instance.new("Frame")
    frame.Name = "EggHubConfig"
    frame.Size = UDim2.new(1, 0, 0, 300)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    frame.BorderSizePixel = 0
    frame.Parent = parent

    Instance.new("UICorner", frame).CornerRadius =
        UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 35)
    title.BackgroundTransparency = 1
    title.Text = "EggHub Configuration"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.Parent = frame

    local input = Instance.new("TextBox")
    input.Position = UDim2.new(0.05, 0, 0, 45)
    input.Size = UDim2.new(0.9, 0, 0, 145)
    input.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    input.TextColor3 = Color3.fromRGB(230, 230, 230)
    input.PlaceholderText = "Paste JSON configuration"
    input.Text = ""
    input.TextSize = 12
    input.Font = Enum.Font.Code
    input.MultiLine = true
    input.TextWrapped = true
    input.ClearTextOnFocus = false
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.TextYAlignment = Enum.TextYAlignment.Top
    input.Parent = frame

    Instance.new("UICorner", input)

    local status = Instance.new("TextLabel")
    status.Position = UDim2.new(0.05, 0, 0, 245)
    status.Size = UDim2.new(0.9, 0, 0, 35)
    status.BackgroundTransparency = 1
    status.TextColor3 = Color3.fromRGB(150, 200, 150)
    status.TextSize = 12
    status.Text = "Configuration ready"
    status.TextWrapped = true
    status.Parent = frame

    local function createButton(name, position, callback)
        local button = Instance.new("TextButton")

        button.Size = UDim2.new(0.28, 0, 0, 35)
        button.Position = UDim2.new(position, 0, 0, 200)
        button.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.Font = Enum.Font.GothamBold
        button.TextSize = 13
        button.Text = name
        button.Parent = frame

        Instance.new("UICorner", button)

        button.Activated:Connect(callback)
    end

    local function apply()
        if onChanged then
            onChanged(manager.Reset(config))
        end
    end

    createButton("Import", 0.05, function()
        local imported, err = manager.Import(
            input.Text,
            defaults
        )

        if imported then
            config = imported
            apply()
            status.Text = "Configuration imported!"
        else
            status.Text = err or "Import failed"
        end
    end)

    createButton("Export", 0.36, function()
        input.Text = manager.Export(config)
        status.Text = "JSON exported. Copy the text."
    end)

    createButton("Reset", 0.67, function()
        config = manager.Reset(defaults)
        input.Text = manager.Export(config)
        apply()
        status.Text = "Default settings restored"
    end)

    return frame
end

return UI
