-- Install only in a dedicated QA experience. The owner opts in on the server.
local QA_PLACE_ID = 0
local studio = game:GetService("RunService"):IsStudio()
if not studio and (QA_PLACE_ID == 0 or game.PlaceId ~= QA_PLACE_ID) then return end

local players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local settings = require(storage:WaitForChild("MaxiSettings"))
local store
if game.GameId ~= 0 then
    store = game:GetService("DataStoreService"):GetDataStore("MaxiPreferences_v1")
end
local profiles, closing = {}, {}
local function save(profile)
    if not store or profile.busy or not next(profile.pending) then return end
    profile.busy = true
    local delta = profile.pending
    profile.pending = {}
    local ok, err = pcall(function()
        store:UpdateAsync(profile.key,function(old)
            local merged = settings.restore(profile.id,old)
            for k,v in pairs(delta) do merged[k] = v end
            return merged
        end)
    end)
    if not ok then
        warn("Maxi save failed",err)
        for k,v in pairs(delta) do
            if profile.pending[k] == nil then profile.pending[k] = v end
        end
    end
    profile.busy = false
end

local load = Instance.new("RemoteFunction")
load.Name = "MaxiLoad"
load.OnServerInvoke = function(player,id)
    if closing[player] or type(id) ~= "string" or not settings.schemas[id] then return end
    local list = profiles[player] or {}
    profiles[player] = list
    if list[id] then return list[id].state end
    local p = {id=id,key=("%s:%s:%s"):format(game.PlaceId,player.UserId,id),pending={}}
    list[id] = p
    if store then
        local ok, data = pcall(function() return store:GetAsync(p.key) end)
        if ok then
            p.state = settings.restore(id,data)
        else
            warn("Maxi load failed",data)
            if not studio then return end
            p.temporary = true
        end
    end
    p.state = p.state or settings.restore(id)
    return p.state
end
local change = Instance.new("RemoteEvent")
change.Name = "MaxiChanged"
change.OnServerEvent:Connect(function(player,id,key,value)
    local p = profiles[player] and profiles[player][id]
    if closing[player] or not p or not p.state or not settings.validate(id,key,value) then return end
    p.state[key] = value
    if store and not p.temporary then p.pending[key] = value end
end)
change.Parent = storage
load.Parent = storage

local function flush(player)
    local list = profiles[player]
    if not list then return end
    if closing[player] then
        repeat task.wait() until profiles[player] ~= list
        return
    end
    closing[player] = true
    for id,p in pairs(list) do
        if p.state then
            while p.busy do task.wait() end
            save(p)
            if next(p.pending) then task.wait(1) save(p) end
        end
    end
    profiles[player], closing[player] = nil, nil
end
players.PlayerRemoving:Connect(flush)
game:BindToClose(function()
    for player in pairs(profiles) do task.spawn(flush,player) end
    while next(profiles) do task.wait() end
end)
while task.wait(10) do
    for player,list in pairs(profiles) do
        if not closing[player] then
            for _,p in pairs(list) do task.spawn(save,p) end
        end
    end
end
