-- ModuleScript in ReplicatedStorage. Register each window's schema here.
local Settings = {}
Settings.schemas = {
    BuildQA = { allies=false, enemies=true, buildings=true, distance=200,
        lockKOs=false, lockWOs=false, KOs=0, WOs=0 },
}

function Settings.validate(id, key, value)
    local schema = Settings.schemas[id]
    if not schema or type(key) ~= "string" then return false end
    local default = schema[key]
    if default == nil or type(default) ~= type(value) then return false end
    if type(default) == "boolean" then return true end
    if type(value) ~= "number" or value % 1 ~= 0 then return false end
    if id == "BuildQA" and key == "distance" then
        return value >= 20 and value <= 1000
    end
    return value >= 0 and value <= 999999
end

function Settings.restore(id, saved)
    local state = {}
    for key, default in pairs(assert(Settings.schemas[id])) do
        state[key] = default
        if type(saved) == "table" and Settings.validate(id, key, saved[key]) then
            state[key] = saved[key]
        end
    end
    return state
end

-- Pass the persistent Id to both the window and the storage adapter.
function Settings.window(ui, remote, id, options)
    local saved = remote:InvokeServer(id)
    if type(saved) ~= "table" then return nil end
    local state = Settings.restore(id, saved)
    options.Id = id
    local window = ui:CreateWindow(options)
    local function bind(tab, kind, key, config)
        assert(state[key] ~= nil, "Unknown setting "..key)
        local changed = config.Callback
        local control
        config.Value = state[key]
        config.Callback = function(value)
            if kind == "Input" then value = tonumber(value) end
            if not Settings.validate(id,key,value) then
                control:Set(state[key],false)
                return
            end
            if value == state[key] then return end
            state[key] = value
            remote.Parent.MaxiChanged:FireServer(id,key,value)
            if changed then changed(value) end
        end
        control = tab[kind](tab,config)
        return control
    end
    return window,state,bind
end
return Settings
