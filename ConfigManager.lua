local HttpService = game:GetService("HttpService")

local ConfigManager = {}

local function DeepCopy(value)
    if type(value) ~= "table" then
        return value
    end

    local copy = {}

    for k, v in pairs(value) do
        copy[k] = DeepCopy(v)
    end

    return copy
end

local function Merge(defaults, imported)
    local result = DeepCopy(defaults)

    for key, value in pairs(imported) do
        local original = defaults[key]

        if original ~= nil and type(original) == type(value) then
            if type(value) == "table" then
                result[key] = Merge(original, value)
            else
                result[key] = value
            end
        end
    end

    return result
end

function ConfigManager.Export(config)
    return HttpService:JSONEncode(config)
end

function ConfigManager.Import(json, defaults)
    local success, data = pcall(function()
        return HttpService:JSONDecode(json)
    end)

    if not success or type(data) ~= "table" then
        return nil, "Invalid JSON configuration"
    end

    return Merge(defaults, data)
end

function ConfigManager.Reset(defaults)
    return DeepCopy(defaults)
end

return ConfigManager
